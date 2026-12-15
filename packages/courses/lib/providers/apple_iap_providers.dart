import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../repositories/store_repository.dart';
import 'store_providers.dart';

part 'apple_iap_providers.g.dart';

/// Centralized iOS platform gate for Apple In-App Purchase behavior (ADR 0009).
@riverpod
bool isAppleIapPlatform(IsAppleIapPlatformRef ref) =>
    ref.watch(appleIapSupportedProvider);

enum AppleIapPurchaseStatus {
  idle,
  loading,
  pending,
  verifying,
  success,
  cancelled,
  error,
}

class AppleIapPurchaseState {
  final AppleIapPurchaseStatus status;
  final String? message;
  final AppleIapMessageCode? messageCode;
  final bool isStoreAvailable;
  final bool isQueryingProducts;
  final Map<String, ProductDetails> localizedProductsById;
  final OrderDto? completedOrder;

  const AppleIapPurchaseState({
    this.status = AppleIapPurchaseStatus.idle,
    this.message,
    this.messageCode,
    this.isStoreAvailable = true,
    this.isQueryingProducts = false,
    this.localizedProductsById = const {},
    this.completedOrder,
  });

  AppleIapPurchaseState copyWith({
    AppleIapPurchaseStatus? status,
    String? message,
    AppleIapMessageCode? messageCode,
    bool clearMessage = false,
    bool? isStoreAvailable,
    bool? isQueryingProducts,
    Map<String, ProductDetails>? localizedProductsById,
    OrderDto? completedOrder,
    bool clearCompletedOrder = false,
  }) {
    return AppleIapPurchaseState(
      status: status ?? this.status,
      message: clearMessage ? message : (message ?? this.message),
      messageCode:
          clearMessage ? messageCode : (messageCode ?? this.messageCode),
      isStoreAvailable: isStoreAvailable ?? this.isStoreAvailable,
      isQueryingProducts: isQueryingProducts ?? this.isQueryingProducts,
      localizedProductsById:
          localizedProductsById ?? this.localizedProductsById,
      completedOrder:
          clearCompletedOrder ? null : (completedOrder ?? this.completedOrder),
    );
  }
}

@riverpod
class AppleIapPurchaseController extends _$AppleIapPurchaseController {
  late AppleIapService _iapService;
  late StoreRepository _storeRepository;
  AppleIapRecoveryController? _recoveryController;

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  Timer? _duplicateRestoreTimer;
  @visibleForTesting
  Duration duplicateRestoreTimeout = const Duration(seconds: 5);
  int? _activeOrderId;
  String? _activeAppleProductId;
  String? _activeAppAccountToken;
  PurchaseDetails? _pendingVerificationPurchase;
  int? _pendingVerificationOrderId;
  bool _hasRequestedProducts = false;
  bool _isDisposed = false;

  @override
  AppleIapPurchaseState build(String productSlug) {
    _iapService = ref.watch(appleIapServiceProvider);
    _storeRepository = ref.watch(storeRepositoryProvider);
    _recoveryController =
        ref.watch(appleIapRecoveryControllerProvider.notifier);
    _isDisposed = false;
    ref.onDispose(() {
      _isDisposed = true;
      _clearActivePurchase();
      _purchaseSubscription?.cancel();
      _purchaseSubscription = null;
    });
    return const AppleIapPurchaseState();
  }

  /// Triggers a one-time StoreKit product query for [product] if configured.
  void ensureProductsLoaded(ProductDto product) {
    if (_hasRequestedProducts) return;
    final ids = product.collectAppleProductIds();
    if (ids.isEmpty) return;
    _hasRequestedProducts = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isDisposed) return;
      loadProducts(ids);
    });
  }

  Future<void> loadProducts(Set<String> appleProductIds) async {
    _ensureListening();
    final cleanedIds =
        appleProductIds.where((id) => id.trim().isNotEmpty).toSet();
    if (cleanedIds.isEmpty) return;

    state = state.copyWith(isQueryingProducts: true, clearMessage: true);
    try {
      final result = await _iapService.queryProducts(cleanedIds);
      if (_isDisposed) return;
      state = state.copyWith(
        isQueryingProducts: false,
        isStoreAvailable: result.isAvailable,
        localizedProductsById: {
          ...state.localizedProductsById,
          ...result.productsById,
        },
        message: result.errorMessage,
        messageCode: result.errorCode,
      );
    } catch (e, st) {
      dev.log(
        'Failed to load StoreKit products',
        name: 'AppleIAP',
        error: e,
        stackTrace: st,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        isQueryingProducts: false,
        isStoreAvailable: false,
        messageCode: AppleIapMessageCode.loadProductsFailed,
      );
    }
  }

  Future<void> purchase({
    required String productSlug,
    required String? appleProductId,
    int? priceId,
    int? planDetailId,
  }) async {
    if (appleProductId == null || appleProductId.trim().isEmpty) {
      state = state.copyWith(
        status: AppleIapPurchaseStatus.error,
        clearMessage: true,
        messageCode: AppleIapMessageCode.notConfigured,
      );
      return;
    }

    final productDetails = state.localizedProductsById[appleProductId];
    if (!state.isStoreAvailable || productDetails == null) {
      state = state.copyWith(
        status: AppleIapPurchaseStatus.error,
        clearMessage: true,
        messageCode: AppleIapMessageCode.productUnavailable,
      );
      return;
    }

    if (_pendingVerificationPurchase != null &&
        _pendingVerificationPurchase!.productID == appleProductId &&
        _pendingVerificationOrderId != null) {
      await retryVerification();
      return;
    }

    _ensureListening();
    state = state.copyWith(
      status: AppleIapPurchaseStatus.loading,
      clearMessage: true,
      clearCompletedOrder: true,
    );

    try {
      final initiation = await _storeRepository.initiateAppleIapOrder(
        productSlug,
        priceId: priceId,
        planDetailId: planDetailId,
      );
      if (_isDisposed) return;

      _activeOrderId = initiation.order.id;
      _activeAppleProductId = appleProductId;
      _activeAppAccountToken = initiation.appAccountToken;
      _recoveryController?.markInteractivePurchaseActive(appleProductId);

      try {
        final started = await _iapService.buyProduct(
          productDetails: productDetails,
          applicationUserName: initiation.appAccountToken,
        );
        if (!started && !_isDisposed) {
          _clearActivePurchase();
          state = state.copyWith(
            status: AppleIapPurchaseStatus.error,
            clearMessage: true,
            messageCode: AppleIapMessageCode.startFailed,
          );
        }
      } on PlatformException catch (e) {
        if (e.code == 'storekit_duplicate_product_object') {
          await _iapService.restorePurchases(
            applicationUserName: initiation.appAccountToken,
          );
          // Keep _activeOrderId intact so a late restored update after timeout still verifies.
          _scheduleLoadingTimeout(appleProductId);
          return;
        }
        rethrow;
      }
    } catch (e, st) {
      _clearActivePurchase();
      dev.log(
        'Apple IAP purchase failed',
        name: 'AppleIAP',
        error: e,
        stackTrace: st,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        status: AppleIapPurchaseStatus.error,
        message: _dynamicApiErrorMessage(e),
        messageCode: AppleIapMessageCode.completeFailed,
      );
    }
  }

  /// Retries backend verification for the last unverified StoreKit transaction.
  Future<void> retryVerification() async {
    final purchase = _pendingVerificationPurchase;
    final orderId = _pendingVerificationOrderId;
    if (purchase == null || orderId == null) return;
    await _verifyAndComplete(purchase, orderId: orderId);
  }

  void resetStatus() {
    _clearActivePurchase();
    _pendingVerificationPurchase = null;
    _pendingVerificationOrderId = null;
    state = state.copyWith(
      status: AppleIapPurchaseStatus.idle,
      clearMessage: true,
      clearCompletedOrder: true,
    );
  }

  void _ensureListening() {
    _purchaseSubscription ??=
        _iapService.purchaseStream.listen(_onPurchaseUpdates);
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      final activeOrderId = _activeOrderId;
      if (activeOrderId == null ||
          _activeAppleProductId == null ||
          purchase.productID != _activeAppleProductId) {
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          if (!_isDisposed) {
            state = state.copyWith(
              status: AppleIapPurchaseStatus.pending,
              clearMessage: true,
              messageCode: AppleIapMessageCode.pendingApproval,
            );
          }
          break;

        case PurchaseStatus.canceled:
          if (purchase.pendingCompletePurchase) {
            await _iapService.completePurchase(purchase);
          }
          _clearActivePurchase();
          if (!_isDisposed) {
            state = state.copyWith(
              status: AppleIapPurchaseStatus.cancelled,
              clearMessage: true,
              messageCode: AppleIapMessageCode.cancelled,
            );
          }
          break;

        case PurchaseStatus.error:
          if (purchase.pendingCompletePurchase) {
            await _iapService.completePurchase(purchase);
          }
          _clearActivePurchase();
          if (!_isDisposed) {
            state = state.copyWith(
              status: AppleIapPurchaseStatus.error,
              message: purchase.error?.message,
              messageCode: AppleIapMessageCode.purchaseFailed,
            );
          }
          break;

        case PurchaseStatus.purchased:
          if (!_matchesActiveAccountToken(purchase, requireToken: false)) {
            _scheduleLoadingTimeout(
              _activeAppleProductId!,
              messageCode: AppleIapMessageCode.alreadyPurchasedAnotherAccount,
            );
            continue;
          }
          await _verifyAndComplete(purchase, orderId: activeOrderId);
          break;

        case PurchaseStatus.restored:
          if (!_matchesActiveAccountToken(purchase)) {
            continue;
          }
          await _verifyAndComplete(purchase, orderId: activeOrderId);
          break;
      }
    }
  }

  /// Complete only after backend verification so StoreKit keeps failed transactions for retry.
  Future<void> _verifyAndComplete(
    PurchaseDetails purchase, {
    required int orderId,
  }) async {
    if (!_isDisposed) {
      state = state.copyWith(
        status: AppleIapPurchaseStatus.verifying,
        clearMessage: true,
      );
    }

    try {
      final completedOrder = await _storeRepository.verifyAppleIapTransaction(
        orderId: orderId,
        appleProductId: purchase.productID,
        transactionData: purchase.verificationData.serverVerificationData,
        transactionId: purchase.purchaseID,
      );
      if (purchase.pendingCompletePurchase) {
        await _iapService.completePurchase(purchase);
      }
      _pendingVerificationPurchase = null;
      _pendingVerificationOrderId = null;
      _clearActivePurchase();
      if (_isDisposed) return;
      state = state.copyWith(
        status: AppleIapPurchaseStatus.success,
        completedOrder: completedOrder,
        clearMessage: true,
        messageCode: AppleIapMessageCode.success,
      );
    } catch (e, st) {
      _pendingVerificationPurchase = purchase;
      _pendingVerificationOrderId = orderId;
      _clearActivePurchase();
      dev.log(
        'Apple IAP verification failed',
        name: 'AppleIAP',
        error: e,
        stackTrace: st,
      );
      if (_isDisposed) return;
      state = state.copyWith(
        status: AppleIapPurchaseStatus.error,
        message: _dynamicApiErrorMessage(e),
        messageCode: AppleIapMessageCode.verifyFailed,
      );
    }
  }

  void _scheduleLoadingTimeout(
    String appleProductId, {
    AppleIapMessageCode messageCode = AppleIapMessageCode.completeFailed,
  }) {
    _duplicateRestoreTimer?.cancel();
    _duplicateRestoreTimer = Timer(duplicateRestoreTimeout, () {
      if (!_isDisposed && state.status == AppleIapPurchaseStatus.loading) {
        _recoveryController?.clearInteractivePurchaseActive(appleProductId);
        state = state.copyWith(
          status: AppleIapPurchaseStatus.error,
          clearMessage: true,
          messageCode: messageCode,
        );
      }
    });
  }

  void _clearActivePurchase() {
    _duplicateRestoreTimer?.cancel();
    _duplicateRestoreTimer = null;
    if (_activeAppleProductId != null) {
      _recoveryController?.clearInteractivePurchaseActive(
        _activeAppleProductId!,
      );
    }
    _activeOrderId = null;
    _activeAppleProductId = null;
    _activeAppAccountToken = null;
  }

  bool _matchesActiveAccountToken(
    PurchaseDetails purchase, {
    bool requireToken = true,
  }) {
    final expectedToken = _activeAppAccountToken?.trim();
    if (expectedToken == null || expectedToken.isEmpty) {
      return !requireToken;
    }
    final transactionToken = _extractAppAccountToken(
      purchase.verificationData.serverVerificationData,
    );
    if (transactionToken == null || transactionToken.isEmpty) {
      return !requireToken;
    }
    return transactionToken.toLowerCase() == expectedToken.toLowerCase();
  }

  String? _extractAppAccountToken(String serverVerificationData) {
    final parts = serverVerificationData.split('.');
    if (parts.length != 3) return null;
    try {
      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(decoded);
      if (payload is Map<String, dynamic>) {
        final token = payload['appAccountToken'];
        if (token is String && token.trim().isNotEmpty) {
          return token.trim();
        }
      }
    } catch (e, st) {
      dev.log(
        'Failed to decode Apple IAP JWS appAccountToken',
        name: 'AppleIAP',
        error: e,
        stackTrace: st,
      );
      return null;
    }
    return null;
  }

  String? _dynamicApiErrorMessage(Object error) {
    if (error is ApiException && error.message.trim().isNotEmpty) {
      return error.message;
    }
    return null;
  }
}

/// Caches localized StoreKit [ProductDetails] across Store and Dashboard lists.
@Riverpod(keepAlive: true)
class AppleIapCatalog extends _$AppleIapCatalog {
  final Set<String> _queriedIds = {};
  final Set<String> _attemptedIds = {};
  final Set<String> _pendingIds = {};
  bool _isQuerying = false;

  @override
  Map<String, ProductDetails> build() => const {};

  bool isPendingFor(String? appleProductId) =>
      appleProductId != null &&
      !state.containsKey(appleProductId) &&
      (_isQuerying ||
          _pendingIds.contains(appleProductId) ||
          !_attemptedIds.contains(appleProductId));

  Future<void> loadForProducts(Iterable<ProductDto> products) async {
    final ids = <String>{
      for (final product in products) ...product.collectAppleProductIds(),
    }..removeWhere(
        (id) =>
            state.containsKey(id) ||
            _queriedIds.contains(id) ||
            _pendingIds.contains(id),
      );

    if (ids.isEmpty) return;
    _pendingIds.addAll(ids);
    if (_isQuerying) return;

    _isQuerying = true;
    var updated = false;
    try {
      while (_pendingIds.isNotEmpty) {
        final batch = Set<String>.from(_pendingIds);
        _pendingIds.clear();
        _queriedIds.addAll(batch);
        try {
          final result =
              await ref.read(appleIapServiceProvider).queryProducts(batch);
          _attemptedIds.addAll(batch);
          if (result.productsById.isNotEmpty) {
            state = {...state, ...result.productsById};
            updated = true;
          }
        } catch (e) {
          _attemptedIds.addAll(batch);
          _queriedIds.removeAll(batch);
        }
      }
    } finally {
      _isQuerying = false;
      if (!updated) {
        state = {...state};
      }
    }
  }
}

/// Resolves whether Apple IAP is active for [product] on iOS.
bool isProductAppleIapActive({
  required bool isIos,
  required ProductDto product,
  bool instituteAppleIapEnabled = false,
  bool? appleIapEnabledOverride,
}) {
  if (!isIos) return false;
  return appleIapEnabledOverride ??
      (product.appleIapEnabled || instituteAppleIapEnabled);
}

/// Resolves localized Apple IAP status/error messages for [AppleIapPurchaseState].
String? resolveAppleIapMessage(
  AppLocalizations l10n,
  AppleIapPurchaseState state,
) {
  final raw = state.message?.trim();
  if (raw != null && raw.isNotEmpty) {
    return raw;
  }
  return switch (state.messageCode) {
    AppleIapMessageCode.unavailableOnDevice => l10n.appleIapUnavailableOnDevice,
    AppleIapMessageCode.loadProductsFailed => l10n.appleIapLoadProductsFailed,
    AppleIapMessageCode.notConfigured => l10n.appleIapNotConfigured,
    AppleIapMessageCode.productUnavailable => l10n.appleIapProductUnavailable,
    AppleIapMessageCode.startFailed => l10n.appleIapStartFailed,
    AppleIapMessageCode.purchaseFailed => l10n.appleIapPurchaseFailed,
    AppleIapMessageCode.completeFailed => l10n.appleIapCompleteFailed,
    AppleIapMessageCode.pendingApproval => l10n.appleIapPendingApproval,
    AppleIapMessageCode.cancelled => l10n.appleIapCancelled,
    AppleIapMessageCode.success => l10n.appleIapSuccess,
    AppleIapMessageCode.verifyFailed => l10n.appleIapVerifyFailed,
    AppleIapMessageCode.alreadyPurchasedAnotherAccount =>
      l10n.appleIapAlreadyPurchasedAnotherAccount,
    null => null,
  };
}

/// Resolved Apple IAP pricing & identifier state for a [ProductDto] selection.
class AppleIapProductSummary {
  const AppleIapProductSummary({
    required this.activeAppleProductId,
    required this.activePriceId,
    required this.effectiveApplePrice,
    required this.showPriceSkeleton,
  });

  final String? activeAppleProductId;
  final int? activePriceId;
  final String? effectiveApplePrice;
  final bool showPriceSkeleton;

  factory AppleIapProductSummary.resolve({
    required ProductDto product,
    required PlanDetailDto? selectedPlanDetail,
    required List<PriceDto> matchingPrices,
    required bool isAppleIapActive,
    required AppleIapPurchaseState iapState,
  }) {
    final activeAppleProductId = selectedPlanDetail?.appleProductId ??
        (matchingPrices.length == 1
            ? matchingPrices.first.appleProductId
            : null) ??
        product.appleProductId;
    final activePriceId = selectedPlanDetail == null
        ? (matchingPrices.length == 1
            ? matchingPrices.first.id
            : product.prices
                .where((p) => p.appleProductId != null)
                .firstOrNull
                ?.id)
        : null;
    final localizedStoreKitProduct = activeAppleProductId != null
        ? iapState.localizedProductsById[activeAppleProductId]
        : null;
    final activeAppleFormattedPrice = selectedPlanDetail?.appleFormattedPrice ??
        (matchingPrices.length == 1
            ? matchingPrices.first.appleFormattedPrice
            : null) ??
        product.appleFormattedPrice;
    final effectiveApplePrice =
        localizedStoreKitProduct?.price ?? activeAppleFormattedPrice;
    final isApplePriceLoading = isAppleIapActive && iapState.isQueryingProducts;
    final showPriceSkeleton = isApplePriceLoading &&
        !product.isFree &&
        effectiveApplePrice == null &&
        activeAppleProductId != null;

    return AppleIapProductSummary(
      activeAppleProductId: activeAppleProductId,
      activePriceId: activePriceId,
      effectiveApplePrice: effectiveApplePrice,
      showPriceSkeleton: showPriceSkeleton,
    );
  }
}
