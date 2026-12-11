import 'dart:async';
import 'dart:developer' as dev;

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/store_repository.dart';
import 'store_providers.dart';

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
  final bool isStoreAvailable;
  final bool isQueryingProducts;
  final Map<String, ProductDetails> localizedProductsById;
  final OrderDto? completedOrder;

  const AppleIapPurchaseState({
    this.status = AppleIapPurchaseStatus.idle,
    this.message,
    this.isStoreAvailable = true,
    this.isQueryingProducts = false,
    this.localizedProductsById = const {},
    this.completedOrder,
  });

  AppleIapPurchaseState copyWith({
    AppleIapPurchaseStatus? status,
    String? message,
    bool clearMessage = false,
    bool? isStoreAvailable,
    bool? isQueryingProducts,
    Map<String, ProductDetails>? localizedProductsById,
    OrderDto? completedOrder,
    bool clearCompletedOrder = false,
  }) {
    return AppleIapPurchaseState(
      status: status ?? this.status,
      message: clearMessage ? null : (message ?? this.message),
      isStoreAvailable: isStoreAvailable ?? this.isStoreAvailable,
      isQueryingProducts: isQueryingProducts ?? this.isQueryingProducts,
      localizedProductsById:
          localizedProductsById ?? this.localizedProductsById,
      completedOrder:
          clearCompletedOrder ? null : (completedOrder ?? this.completedOrder),
    );
  }
}

class AppleIapPurchaseController extends StateNotifier<AppleIapPurchaseState> {
  AppleIapPurchaseController({
    required AppleIapService iapService,
    required StoreRepository storeRepository,
  })  : _iapService = iapService,
        _storeRepository = storeRepository,
        super(const AppleIapPurchaseState());

  final AppleIapService _iapService;
  final StoreRepository _storeRepository;

  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  int? _activeOrderId;
  String? _activeAppleProductId;

  Future<void> loadProducts(Set<String> appleProductIds) async {
    _ensureListening();
    final cleanedIds =
        appleProductIds.where((id) => id.trim().isNotEmpty).toSet();
    if (cleanedIds.isEmpty) return;

    state = state.copyWith(isQueryingProducts: true, clearMessage: true);
    try {
      final result = await _iapService.queryProducts(cleanedIds);
      if (!mounted) return;
      state = state.copyWith(
        isQueryingProducts: false,
        isStoreAvailable: result.isAvailable,
        localizedProductsById: {
          ...state.localizedProductsById,
          ...result.productsById,
        },
        message: result.errorMessage,
      );
    } catch (e, st) {
      dev.log(
        'Failed to load StoreKit products',
        name: 'AppleIAP',
        error: e,
        stackTrace: st,
      );
      if (!mounted) return;
      state = state.copyWith(
        isQueryingProducts: false,
        isStoreAvailable: false,
        message: 'Unable to load App Store products. Please try again.',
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
        message: 'Apple In-App Purchase is not configured for this product.',
      );
      return;
    }

    final productDetails = state.localizedProductsById[appleProductId];
    if (!state.isStoreAvailable || productDetails == null) {
      state = state.copyWith(
        status: AppleIapPurchaseStatus.error,
        message: 'This product is currently unavailable on the App Store.',
      );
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
      if (!mounted) return;

      _activeOrderId = initiation.order.id;
      _activeAppleProductId = appleProductId;

      try {
        final started = await _iapService.buyProduct(
          productDetails: productDetails,
          applicationUserName: initiation.appAccountToken,
        );
        if (!started && mounted) {
          state = state.copyWith(
            status: AppleIapPurchaseStatus.error,
            message: 'Unable to start Apple In-App Purchase.',
          );
        }
      } on PlatformException catch (e) {
        if (e.code == 'storekit_duplicate_product_object') {
          await _iapService.restorePurchases(
            applicationUserName: initiation.appAccountToken,
          );
          return;
        }
        rethrow;
      }
    } catch (e, st) {
      dev.log(
        'Apple IAP purchase failed',
        name: 'AppleIAP',
        error: e,
        stackTrace: st,
      );
      if (!mounted) return;
      state = state.copyWith(
        status: AppleIapPurchaseStatus.error,
        message: _friendlyErrorMessage(
          e,
          fallback:
              'Unable to complete Apple In-App Purchase. Please try again.',
        ),
      );
    }
  }

  void resetStatus() {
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
      if (_activeAppleProductId != null &&
          purchase.productID != _activeAppleProductId) {
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          if (mounted) {
            state = state.copyWith(
              status: AppleIapPurchaseStatus.pending,
              message: 'Purchase is pending approval.',
            );
          }
          break;

        case PurchaseStatus.canceled:
          if (purchase.pendingCompletePurchase) {
            await _iapService.completePurchase(purchase);
          }
          if (mounted) {
            state = state.copyWith(
              status: AppleIapPurchaseStatus.cancelled,
              message: 'Purchase was cancelled.',
            );
          }
          break;

        case PurchaseStatus.error:
          if (purchase.pendingCompletePurchase) {
            await _iapService.completePurchase(purchase);
          }
          if (mounted) {
            state = state.copyWith(
              status: AppleIapPurchaseStatus.error,
              message:
                  purchase.error?.message ?? 'Apple In-App Purchase failed.',
            );
          }
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyAndComplete(purchase);
          break;
      }
    }
  }

  Future<void> _verifyAndComplete(PurchaseDetails purchase) async {
    final orderId = _activeOrderId;
    if (orderId == null) {
      if (mounted) {
        state = state.copyWith(
          status: AppleIapPurchaseStatus.error,
          message: 'No active order found for verification.',
        );
      }
      return;
    }

    if (mounted) {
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
      if (!mounted) return;
      state = state.copyWith(
        status: AppleIapPurchaseStatus.success,
        completedOrder: completedOrder,
        message: 'Purchase completed successfully.',
      );
    } catch (e, st) {
      dev.log(
        'Apple IAP verification failed',
        name: 'AppleIAP',
        error: e,
        stackTrace: st,
      );
      if (!mounted) return;
      state = state.copyWith(
        status: AppleIapPurchaseStatus.error,
        message: _friendlyErrorMessage(
          e,
          fallback: 'Could not verify your purchase. Please try again.',
        ),
      );
    }
  }

  String _friendlyErrorMessage(Object error, {required String fallback}) {
    if (error is ApiException && error.message.trim().isNotEmpty) {
      return error.message;
    }
    return fallback;
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }
}

final appleIapPurchaseControllerProvider = StateNotifierProvider.autoDispose
    .family<AppleIapPurchaseController, AppleIapPurchaseState, String>(
  (ref, productSlug) {
    return AppleIapPurchaseController(
      iapService: ref.watch(appleIapServiceProvider),
      storeRepository: ref.watch(storeRepositoryProvider),
    );
  },
);

/// Caches localized StoreKit [ProductDetails] across Store and Dashboard lists.
class AppleIapCatalogNotifier
    extends StateNotifier<Map<String, ProductDetails>> {
  AppleIapCatalogNotifier(this._iapService) : super(const {});

  final AppleIapService _iapService;
  final Set<String> _queriedIds = {};
  bool _isQuerying = false;

  Future<void> loadForProducts(Iterable<ProductDto> products) async {
    final ids = <String>{
      for (final product in products) ...product.collectAppleProductIds(),
    }..removeWhere((id) => state.containsKey(id) || _queriedIds.contains(id));

    if (ids.isEmpty || _isQuerying) return;

    _isQuerying = true;
    _queriedIds.addAll(ids);
    try {
      final result = await _iapService.queryProducts(ids);
      if (!mounted || result.productsById.isEmpty) return;
      state = {...state, ...result.productsById};
    } catch (_) {
      _queriedIds.removeAll(ids);
    } finally {
      _isQuerying = false;
    }
  }
}

final appleIapCatalogProvider =
    StateNotifierProvider<AppleIapCatalogNotifier, Map<String, ProductDetails>>(
  (ref) => AppleIapCatalogNotifier(ref.watch(appleIapServiceProvider)),
);
