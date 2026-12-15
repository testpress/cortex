import 'dart:async';
import 'dart:convert';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/providers/store_providers.dart';
import 'package:courses/repositories/store_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAppleIapClient implements AppleIapClient {
  final StreamController<List<PurchaseDetails>> controller =
      StreamController<List<PurchaseDetails>>.broadcast();

  bool available = true;
  bool throwDuplicateOnBuy = false;
  Map<String, ProductDetails> productsById = {};
  Completer<void>? queryBlocker;
  int availabilityChecks = 0;
  int queryCalls = 0;
  PurchaseDetails? lastCompletedPurchase;
  int completeCalls = 0;
  int restoreCalls = 0;

  @override
  Future<bool> isAvailable() async {
    availabilityChecks += 1;
    return available;
  }

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    queryCalls += 1;
    if (queryBlocker != null && !queryBlocker!.isCompleted) {
      await queryBlocker!.future;
    }
    return ProductDetailsResponse(
      productDetails: [
        for (final id in identifiers)
          if (productsById.containsKey(id)) productsById[id]!,
      ],
      notFoundIDs: const [],
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    if (throwDuplicateOnBuy) {
      throw PlatformException(code: 'storekit_duplicate_product_object');
    }
    return true;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    completeCalls += 1;
    lastCompletedPurchase = purchase;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    restoreCalls += 1;
  }
}

class _FakeStoreRepository extends StoreRepository {
  _FakeStoreRepository()
      : super(
          source: const MockDataSource(),
          sentryService: SentryService(),
        );

  int initiateCalls = 0;
  int verifyCalls = 0;
  int? lastVerifiedOrderId;
  bool shouldFailVerify = false;
  int nextOrderId = 401;
  String appAccountToken = '550e8400-e29b-41d4-a716-446655440000';

  @override
  Future<AppleIapOrderInitiation> initiateAppleIapOrder(
    String productSlug, {
    int? priceId,
    int? planDetailId,
  }) async {
    initiateCalls += 1;
    return AppleIapOrderInitiation(
      order: OrderDto(
        id: nextOrderId,
        orderId: 'ORD-$nextOrderId',
        total: '999.00',
        subtotal: '999.00',
        status: 'pending',
        appAccountToken: appAccountToken,
      ),
      appAccountToken: appAccountToken,
    );
  }

  @override
  Future<OrderDto> verifyAppleIapTransaction({
    required int orderId,
    required String appleProductId,
    required String transactionData,
    String? transactionId,
  }) async {
    verifyCalls += 1;
    lastVerifiedOrderId = orderId;
    if (shouldFailVerify) {
      throw const ApiException('Verification temporarily unavailable');
    }
    return OrderDto(
      id: orderId,
      orderId: 'ORD-$orderId',
      total: '999.00',
      subtotal: '999.00',
      status: 'completed',
    );
  }
}

String _buildJwsWithToken(String? appAccountToken) {
  final header = base64Url.encode(utf8.encode(jsonEncode({'alg': 'ES256'})));
  final payloadMap = <String, dynamic>{
    'transactionId': 'txn-jws-1',
    if (appAccountToken != null) 'appAccountToken': appAccountToken,
  };
  final payload = base64Url.encode(utf8.encode(jsonEncode(payloadMap)));
  return '$header.$payload.signature';
}

ProductDetails _productDetails(String id) {
  return ProductDetails(
    id: id,
    title: 'Test Course',
    description: 'Course description',
    price: '₹999',
    rawPrice: 999,
    currencyCode: 'INR',
  );
}

void main() {
  group('AppleIapPurchaseController', () {
    late _FakeAppleIapClient client;
    late _FakeStoreRepository repo;
    late ProviderContainer container;
    late ProviderSubscription<AppleIapPurchaseState> sub;
    late AppleIapPurchaseController controller;

    setUp(() async {
      client = _FakeAppleIapClient()
        ..productsById = {
          'com.test.course': _productDetails('com.test.course')
        };
      repo = _FakeStoreRepository();
      container = ProviderContainer(
        overrides: [
          appleIapServiceProvider.overrideWithValue(
            AppleIapService(client: client),
          ),
          storeRepositoryProvider.overrideWithValue(repo),
        ],
      );
      sub = container.listen(
        appleIapPurchaseControllerProvider('test-course'),
        (_, __) {},
      );
      controller = container.read(
        appleIapPurchaseControllerProvider('test-course').notifier,
      );
      await controller.loadProducts({'com.test.course'});
    });

    tearDown(() async {
      sub.close();
      container.dispose();
      await client.controller.close();
    });

    AppleIapPurchaseState currentState() =>
        container.read(appleIapPurchaseControllerProvider('test-course'));

    test('ignores stale stream updates when no order is active', () async {
      client.controller.add([
        PurchaseDetails(
          purchaseID: 'stale-txn',
          productID: 'com.test.course',
          verificationData: PurchaseVerificationData(
            localVerificationData: 'local',
            serverVerificationData: _buildJwsWithToken(repo.appAccountToken),
            source: 'app_store',
          ),
          transactionDate: '1700000000',
          status: PurchaseStatus.purchased,
        )..pendingCompletePurchase = true,
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(currentState().status, AppleIapPurchaseStatus.idle);
      expect(repo.verifyCalls, 0);
      expect(client.completeCalls, 0);
    });

    test(
      'ignores restored transaction when appAccountToken does not match active order',
      () async {
        client.throwDuplicateOnBuy = true;
        await controller.purchase(
          productSlug: 'test-course',
          appleProductId: 'com.test.course',
          priceId: 1,
        );
        expect(client.restoreCalls, 1);

        // Mismatched token is ignored
        client.controller.add([
          PurchaseDetails(
            purchaseID: 'other-account-txn',
            productID: 'com.test.course',
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: _buildJwsWithToken(
                '11111111-1111-1111-1111-111111111111',
              ),
              source: 'app_store',
            ),
            transactionDate: '1700000001',
            status: PurchaseStatus.restored,
          )..pendingCompletePurchase = true,
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(repo.verifyCalls, 0);
        expect(client.completeCalls, 0);

        // Matching token verifies against the active order
        client.controller.add([
          PurchaseDetails(
            purchaseID: 'matching-txn',
            productID: 'com.test.course',
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: _buildJwsWithToken(
                repo.appAccountToken.toUpperCase(),
              ),
              source: 'app_store',
            ),
            transactionDate: '1700000002',
            status: PurchaseStatus.restored,
          )..pendingCompletePurchase = true,
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.verifyCalls, 1);
        expect(repo.lastVerifiedOrderId, 401);
        expect(client.completeCalls, 1);
        expect(currentState().status, AppleIapPurchaseStatus.success);
      },
    );

    test(
      'resets loading to error on duplicate-restore timeout and still verifies late restored update',
      () async {
        controller.duplicateRestoreTimeout = const Duration(milliseconds: 50);
        client.throwDuplicateOnBuy = true;
        await controller.purchase(
          productSlug: 'test-course',
          appleProductId: 'com.test.course',
          priceId: 1,
        );
        expect(currentState().status, AppleIapPurchaseStatus.loading);

        await Future<void>.delayed(const Duration(milliseconds: 80));

        expect(currentState().status, AppleIapPurchaseStatus.error);
        expect(
          currentState().messageCode,
          AppleIapMessageCode.completeFailed,
        );

        // Late restored update after timeout still verifies against active order
        client.controller.add([
          PurchaseDetails(
            purchaseID: 'late-restored-txn',
            productID: 'com.test.course',
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: _buildJwsWithToken(repo.appAccountToken),
              source: 'app_store',
            ),
            transactionDate: '1700000004',
            status: PurchaseStatus.restored,
          )..pendingCompletePurchase = true,
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.verifyCalls, 1);
        expect(repo.lastVerifiedOrderId, 401);
        expect(client.completeCalls, 1);
        expect(currentState().status, AppleIapPurchaseStatus.success);
      },
    );

    test(
      'ignores purchased transaction when appAccountToken does not match active order',
      () async {
        await controller.purchase(
          productSlug: 'test-course',
          appleProductId: 'com.test.course',
          priceId: 1,
        );

        client.controller.add([
          PurchaseDetails(
            purchaseID: 'other-order-txn',
            productID: 'com.test.course',
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: _buildJwsWithToken(
                '11111111-1111-1111-1111-111111111111',
              ),
              source: 'app_store',
            ),
            transactionDate: '1700000001',
            status: PurchaseStatus.purchased,
          )..pendingCompletePurchase = true,
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.verifyCalls, 0);
        expect(client.completeCalls, 0);
        expect(currentState().status, AppleIapPurchaseStatus.loading);
      },
    );

    test(
      'resets loading to error after timeout when only mismatched purchased update arrives',
      () async {
        controller.duplicateRestoreTimeout = const Duration(milliseconds: 20);
        await controller.purchase(
          productSlug: 'test-course',
          appleProductId: 'com.test.course',
          priceId: 1,
        );

        client.controller.add([
          PurchaseDetails(
            purchaseID: 'other-order-txn',
            productID: 'com.test.course',
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: _buildJwsWithToken(
                '11111111-1111-1111-1111-111111111111',
              ),
              source: 'app_store',
            ),
            transactionDate: '1700000001',
            status: PurchaseStatus.purchased,
          )..pendingCompletePurchase = true,
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(repo.verifyCalls, 0);
        expect(client.completeCalls, 0);
        expect(currentState().status, AppleIapPurchaseStatus.error);
        expect(
          currentState().messageCode,
          AppleIapMessageCode.alreadyPurchasedAnotherAccount,
        );
      },
    );

    test(
      'verifies purchased transaction when payload is non-JWS receipt',
      () async {
        await controller.purchase(
          productSlug: 'test-course',
          appleProductId: 'com.test.course',
          priceId: 1,
        );

        client.controller.add([
          PurchaseDetails(
            purchaseID: 'sk1-txn-1',
            productID: 'com.test.course',
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: 'base64-storekit1-receipt',
              source: 'app_store',
            ),
            transactionDate: '1700000001',
            status: PurchaseStatus.purchased,
          )..pendingCompletePurchase = true,
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.verifyCalls, 1);
        expect(repo.lastVerifiedOrderId, 401);
        expect(client.completeCalls, 1);
        expect(currentState().status, AppleIapPurchaseStatus.success);
      },
    );

    test(
      'preserves unfinished transaction on verification failure and retries via retryVerification()',
      () async {
        repo.shouldFailVerify = true;
        await controller.purchase(
          productSlug: 'test-course',
          appleProductId: 'com.test.course',
          priceId: 1,
        );

        client.controller.add([
          PurchaseDetails(
            purchaseID: 'txn-retry-1',
            productID: 'com.test.course',
            verificationData: PurchaseVerificationData(
              localVerificationData: 'local',
              serverVerificationData: _buildJwsWithToken(repo.appAccountToken),
              source: 'app_store',
            ),
            transactionDate: '1700000003',
            status: PurchaseStatus.purchased,
          )..pendingCompletePurchase = true,
        ]);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.verifyCalls, 1);
        expect(client.completeCalls, 0);
        expect(currentState().status, AppleIapPurchaseStatus.error);

        // Retry succeeds without creating a second order
        repo.shouldFailVerify = false;
        await controller.retryVerification();

        expect(repo.initiateCalls, 1);
        expect(repo.verifyCalls, 2);
        expect(repo.lastVerifiedOrderId, 401);
        expect(client.completeCalls, 1);
        expect(currentState().status, AppleIapPurchaseStatus.success);
      },
    );
  });

  group('AppleIapCatalog', () {
    test('queues concurrent loadForProducts calls instead of dropping IDs',
        () async {
      final blocker = Completer<void>();
      final client = _FakeAppleIapClient()
        ..queryBlocker = blocker
        ..productsById = {
          'com.test.one': _productDetails('com.test.one'),
          'com.test.two': _productDetails('com.test.two'),
        };
      final container = ProviderContainer(
        overrides: [
          appleIapServiceProvider.overrideWithValue(
            AppleIapService(client: client),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await client.controller.close();
      });

      final catalog = container.read(appleIapCatalogProvider.notifier);
      final p1 = ProductDto(
        id: 1,
        title: 'One',
        slug: 'one',
        price: '100',
        courses: const [],
        appleProductId: 'com.test.one',
      );
      final p2 = ProductDto(
        id: 2,
        title: 'Two',
        slug: 'two',
        price: '200',
        courses: const [],
        appleProductId: 'com.test.two',
      );

      final f1 = catalog.loadForProducts([p1]);
      final f2 = catalog.loadForProducts([p2]);
      blocker.complete();
      await Future.wait([f1, f2]);

      final cached = container.read(appleIapCatalogProvider);
      expect(cached.keys, containsAll(['com.test.one', 'com.test.two']));
      expect(client.queryCalls, 2);
    });

    test(
        'stops retrying when store returns unavailable/error response to avoid rebuild loops',
        () async {
      final client = _FakeAppleIapClient()
        ..available = false
        ..productsById = {
          'com.test.one': _productDetails('com.test.one'),
        };
      final container = ProviderContainer(
        overrides: [
          appleIapServiceProvider.overrideWithValue(
            AppleIapService(client: client),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await client.controller.close();
      });

      final catalog = container.read(appleIapCatalogProvider.notifier);
      final p1 = ProductDto(
        id: 1,
        title: 'One',
        slug: 'one',
        price: '100',
        courses: const [],
        appleProductId: 'com.test.one',
      );

      await catalog.loadForProducts([p1]);
      expect(container.read(appleIapCatalogProvider), isEmpty);
      expect(catalog.isPendingFor('com.test.one'), isFalse);

      await catalog.loadForProducts([p1]);
      expect(client.availabilityChecks, 1);
      expect(client.queryCalls, 0);
    });
  });
}
