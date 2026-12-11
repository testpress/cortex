import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAppleIapClient implements AppleIapClient {
  bool available = true;
  final StreamController<List<PurchaseDetails>> controller =
      StreamController<List<PurchaseDetails>>.broadcast();
  ProductDetailsResponse? nextQueryResponse;
  Set<String>? lastQueriedIds;
  PurchaseParam? lastPurchaseParam;
  bool nextBuyResult = true;
  PurchaseDetails? lastCompletedPurchase;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    lastQueriedIds = identifiers;
    return nextQueryResponse ??
        ProductDetailsResponse(productDetails: const [], notFoundIDs: const []);
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    lastPurchaseParam = purchaseParam;
    return nextBuyResult;
  }

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async {
    lastCompletedPurchase = purchase;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {}

  void dispose() {
    controller.close();
  }
}

void main() {
  group('AppleIapService', () {
    late _FakeAppleIapClient client;
    late AppleIapService service;

    setUp(() {
      client = _FakeAppleIapClient();
      service = AppleIapService(client: client);
    });

    tearDown(() {
      client.dispose();
    });

    test('returns unavailable result when StoreKit is unavailable', () async {
      client.available = false;

      final result = await service.queryProducts({'com.test.course1'});

      expect(result.isAvailable, isFalse);
      expect(result.productsById, isEmpty);
      expect(client.lastQueriedIds, isNull);
    });

    test(
      'queries StoreKit and returns localized products keyed by id',
      () async {
        final product = ProductDetails(
          id: 'com.test.course1',
          title: 'Course 1',
          description: 'Desc',
          price: '₹999.00',
          rawPrice: 999.0,
          currencyCode: 'INR',
        );
        client.nextQueryResponse = ProductDetailsResponse(
          productDetails: [product],
          notFoundIDs: const ['com.test.missing'],
        );

        final result = await service.queryProducts({
          'com.test.course1',
          'com.test.missing',
          ' ',
        });

        expect(result.isAvailable, isTrue);
        expect(client.lastQueriedIds, {'com.test.course1', 'com.test.missing'});
        expect(result.productsById['com.test.course1']?.price, '₹999.00');
        expect(result.notFoundIds, ['com.test.missing']);
      },
    );

    test('passes applicationUserName to buyNonConsumable', () async {
      final product = ProductDetails(
        id: 'com.test.course1',
        title: 'Course 1',
        description: 'Desc',
        price: '₹999.00',
        rawPrice: 999.0,
        currencyCode: 'INR',
      );

      final started = await service.buyProduct(
        productDetails: product,
        applicationUserName: 'student-token-123',
      );

      expect(started, isTrue);
      expect(client.lastPurchaseParam?.productDetails.id, 'com.test.course1');
      expect(
        client.lastPurchaseParam?.applicationUserName,
        'student-token-123',
      );
    });

    test('delegates completePurchase to client', () async {
      final purchase = PurchaseDetails(
        productID: 'com.test.course1',
        verificationData: PurchaseVerificationData(
          localVerificationData: 'local',
          serverVerificationData: 'server-jws',
          source: 'app_store',
        ),
        transactionDate: '1700000000',
        status: PurchaseStatus.purchased,
      );

      await service.completePurchase(purchase);

      expect(client.lastCompletedPurchase, same(purchase));
    });
  });

  group('Apple IAP DTO parsing', () {
    test('parses apple_product_id and apple_iap_enabled safely', () {
      final product = ProductDto.fromJson({
        'id': 1,
        'title': 'Course',
        'slug': 'course',
        'price': '100.00',
        'courses': [10],
        'apple_product_id': 'com.test.course',
        'apple_iap_enabled': true,
        'prices': [
          {
            'id': 2,
            'name': 'Default',
            'price': '100.00',
            'apple_product_id': 'com.test.price',
          },
        ],
        'plan_details': [
          {
            'id': 3,
            'duration_in_days': 90,
            'price': '299.00',
            'apple_product_id': 'com.test.plan90',
          },
        ],
        'plans': [
          {
            'id': 4,
            'product_id': 1,
            'name': 'Basic',
            'plan_detail_ids': [3],
          },
        ],
      });

      expect(product.appleProductId, 'com.test.course');
      expect(product.appleIapEnabled, isTrue);
      expect(product.prices.first.appleProductId, 'com.test.price');
      expect(
        product.plans.first.planDetails.first.appleProductId,
        'com.test.plan90',
      );
    });

    test(
      'parses nested apple_iap metadata block and OrderDto app_account_token',
      () {
        final product = ProductDto.fromJson({
          'id': 10,
          'title': 'Nested IAP',
          'slug': 'nested-iap',
          'price': '199.00',
          'courses': [1],
          'apple_iap_enabled': true,
          'apple_iap': {
            'apple_product_id': 'com.test.nested.product',
            'formatted_price': '₹499.0',
          },
          'prices': [
            {
              'id': 20,
              'name': 'Default',
              'price': '199.00',
              'apple_iap': {
                'apple_product_id': 'com.test.nested.price',
                'formatted_price': '₹2000.0',
              },
            },
          ],
          'plan_details': [
            {
              'id': 30,
              'duration_in_days': 30,
              'price': '99.00',
              'apple_iap': {
                'apple_product_id': 'com.test.nested.plan30',
                'selling_price': '399.0',
                'currency': 'INR',
              },
            },
          ],
          'plans': [
            {
              'id': 40,
              'product_id': 10,
              'name': 'Monthly',
              'plan_detail_ids': [30],
            },
          ],
        });

        final order = OrderDto.fromJson({
          'id': 501,
          'status': 'Confirmed',
          'total': '199.00',
          'subtotal': '199.00',
          'apple_iap': {
            'apple_product_id': 'com.test.nested.product',
            'app_account_token': '550e8400-e29b-41d4-a716-446655440000',
          },
        });

        expect(product.appleProductId, 'com.test.nested.product');
        expect(product.appleFormattedPrice, '₹499.0');
        expect(product.prices.first.appleProductId, 'com.test.nested.price');
        expect(product.prices.first.appleFormattedPrice, '₹2000.0');
        expect(
          product.plans.first.planDetails.first.appleProductId,
          'com.test.nested.plan30',
        );
        expect(
          product.plans.first.planDetails.first.appleFormattedPrice,
          '₹399.0',
        );
        expect(order.appAccountToken, '550e8400-e29b-41d4-a716-446655440000');
      },
    );

    test('preserves Apple IAP fields across toJson/fromJson round-trips', () {
      final originalPrice = PriceDto.fromJson({
        'id': 20,
        'name': 'Default',
        'price': '199.00',
        'apple_iap': {
          'apple_product_id': 'com.test.roundtrip.price',
          'formatted_price': '₹200.0',
        },
      });
      final restoredPrice = PriceDto.fromJson(originalPrice.toJson());
      expect(restoredPrice.appleProductId, 'com.test.roundtrip.price');
      expect(restoredPrice.appleFormattedPrice, '₹200.0');

      final originalPlanDetail = PlanDetailDto.fromJson({
        'id': 30,
        'duration_in_days': 30,
        'price': '99.00',
        'apple_iap': {
          'apple_product_id': 'com.test.roundtrip.plan30',
          'formatted_price': '₹399.0',
        },
      });
      final restoredPlanDetail = PlanDetailDto.fromJson(
        originalPlanDetail.toJson(),
      );
      expect(restoredPlanDetail.appleProductId, 'com.test.roundtrip.plan30');
      expect(restoredPlanDetail.appleFormattedPrice, '₹399.0');

      final originalProduct = ProductDto.fromJson({
        'id': 10,
        'title': 'Roundtrip Course',
        'slug': 'roundtrip-course',
        'price': '199.00',
        'apple_iap_enabled': true,
        'apple_iap': {
          'apple_product_id': 'com.test.roundtrip.product',
          'formatted_price': '₹499.0',
        },
        'prices': [originalPrice.toJson()],
      });
      final restoredProduct = ProductDto.fromJson(originalProduct.toJson());
      expect(restoredProduct.appleIapEnabled, isTrue);
      expect(restoredProduct.appleProductId, 'com.test.roundtrip.product');
      expect(restoredProduct.appleFormattedPrice, '₹499.0');
      expect(
        restoredProduct.prices.first.appleProductId,
        'com.test.roundtrip.price',
      );

      final originalOrder = OrderDto.fromJson({
        'id': 501,
        'status': 'Confirmed',
        'total': '199.00',
        'subtotal': '199.00',
        'apple_iap': {
          'app_account_token': '550e8400-e29b-41d4-a716-446655440000',
        },
      });
      final restoredOrder = OrderDto.fromJson(originalOrder.toJson());
      expect(
        restoredOrder.appAccountToken,
        '550e8400-e29b-41d4-a716-446655440000',
      );
    });
  });
}
