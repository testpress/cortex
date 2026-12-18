import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

export 'package:in_app_purchase/in_app_purchase.dart'
    show
        ProductDetails,
        PurchaseDetails,
        PurchaseStatus,
        PurchaseParam,
        IAPError,
        ProductDetailsResponse,
        PurchaseVerificationData;

/// Abstraction over [InAppPurchase] so StoreKit calls can be faked in tests.
abstract class AppleIapClient {
  Future<bool> isAvailable();

  Stream<List<PurchaseDetails>> get purchaseStream;

  Future<ProductDetailsResponse> queryProductDetails(Set<String> identifiers);

  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam});

  Future<void> completePurchase(PurchaseDetails purchase);

  Future<void> restorePurchases({String? applicationUserName});
}

/// Default [AppleIapClient] backed by [InAppPurchase.instance].
class StoreKitIapClient implements AppleIapClient {
  StoreKitIapClient([InAppPurchase? instance])
    : _instance = instance ?? InAppPurchase.instance;

  final InAppPurchase _instance;

  @override
  Future<bool> isAvailable() => _instance.isAvailable();

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => _instance.purchaseStream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> identifiers) {
    return _instance.queryProductDetails(identifiers);
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) {
    return _instance.buyNonConsumable(purchaseParam: purchaseParam);
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) {
    return _instance.completePurchase(purchase);
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) {
    return _instance.restorePurchases(applicationUserName: applicationUserName);
  }
}

/// Localization keys for user-facing Apple IAP status and error messages.
enum AppleIapMessageCode {
  unavailableOnDevice,
  loadProductsFailed,
  notConfigured,
  productUnavailable,
  startFailed,
  purchaseFailed,
  completeFailed,
  pendingApproval,
  cancelled,
  success,
  verifyFailed,
  alreadyPurchasedAnotherAccount,
}

/// Result of querying StoreKit for localized product details.
class AppleIapQueryResult {
  final bool isAvailable;
  final Map<String, ProductDetails> productsById;
  final List<String> notFoundIds;
  final String? errorMessage;
  final AppleIapMessageCode? errorCode;

  const AppleIapQueryResult({
    required this.isAvailable,
    this.productsById = const {},
    this.notFoundIds = const [],
    this.errorMessage,
    this.errorCode,
  });
}

/// Service wrapping Apple StoreKit In-App Purchase operations.
class AppleIapService {
  /// Whether Apple In-App Purchases are supported on the current platform.
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  AppleIapService({AppleIapClient? client})
    : _client = client ?? StoreKitIapClient();

  final AppleIapClient _client;

  Future<bool> isAvailable() => _client.isAvailable();

  Stream<List<PurchaseDetails>> get purchaseStream => _client.purchaseStream;

  /// Queries StoreKit for the given [productIds] and returns them keyed by ID.
  Future<AppleIapQueryResult> queryProducts(Set<String> productIds) async {
    final cleanedIds = productIds.where((id) => id.trim().isNotEmpty).toSet();
    if (cleanedIds.isEmpty) {
      return const AppleIapQueryResult(isAvailable: true);
    }

    final available = await _client.isAvailable();
    if (!available) {
      return const AppleIapQueryResult(
        isAvailable: false,
        errorCode: AppleIapMessageCode.unavailableOnDevice,
      );
    }

    final response = await _client.queryProductDetails(cleanedIds);
    final productsById = <String, ProductDetails>{
      for (final item in response.productDetails) item.id: item,
    };

    return AppleIapQueryResult(
      isAvailable: true,
      productsById: productsById,
      notFoundIds: response.notFoundIDs,
      errorMessage: response.error?.message,
    );
  }

  /// Launches the native StoreKit sheet for a non-consumable or
  /// non-renewing subscription product.
  Future<bool> buyProduct({
    required ProductDetails productDetails,
    String? applicationUserName,
  }) {
    final param = PurchaseParam(
      productDetails: productDetails,
      applicationUserName: applicationUserName,
    );
    return _client.buyNonConsumable(purchaseParam: param);
  }

  Future<void> completePurchase(PurchaseDetails purchase) {
    return _client.completePurchase(purchase);
  }

  Future<void> restorePurchases({String? applicationUserName}) {
    return _client.restorePurchases(applicationUserName: applicationUserName);
  }
}

final appleIapServiceProvider = Provider<AppleIapService>((ref) {
  return AppleIapService();
});

/// Capability gate provider for Apple In-App Purchase support.
final appleIapSupportedProvider = Provider<bool>((ref) {
  return AppleIapService.isSupported;
});
