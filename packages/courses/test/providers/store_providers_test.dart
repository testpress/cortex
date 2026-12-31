import 'package:core/data/data.dart';
import 'package:courses/providers/store_providers.dart';
import 'package:courses/repositories/store_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TrackingDataSource extends MockDataSource {
  int createOrderCalls = 0;
  int applyCouponCalls = 0;
  int quoteDiscountCalls = 0;
  int? lastQuotedPlanDetailId;

  @override
  Future<OrderDto> createOrder(
    String productSlug, {
    int? priceId,
    int? planDetailId,
    int? installmentPlanId,
    String? paymentMethod,
    Map<String, Object?>? customFields,
    Map<String, CustomFormUpload>? customFieldFiles,
  }) async {
    createOrderCalls++;
    return super.createOrder(
      productSlug,
      priceId: priceId,
      planDetailId: planDetailId,
      installmentPlanId: installmentPlanId,
      paymentMethod: paymentMethod,
      customFields: customFields,
      customFieldFiles: customFieldFiles,
    );
  }

  @override
  Future<OrderDto> applyCoupon(int orderId, String? couponCode) async {
    applyCouponCalls++;
    return super.applyCoupon(orderId, couponCode);
  }

  @override
  Future<DiscountQuoteDto> quoteDiscount({
    required String productSlug,
    required String code,
    int? planDetailId,
  }) async {
    quoteDiscountCalls++;
    lastQuotedPlanDetailId = planDetailId;
    return super.quoteDiscount(
      productSlug: productSlug,
      code: code,
      planDetailId: planDetailId,
    );
  }
}

class _FakeSentryService extends SentryService {
  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {}
}

void main() {
  group('ProductDiscountNotifier guest quote', () {
    late _TrackingDataSource dataSource;
    late StoreRepository repository;

    setUp(() {
      dataSource = _TrackingDataSource();
      repository = StoreRepository(
        source: dataSource,
        sentryService: _FakeSentryService(),
      );
    });

    ProviderContainer createContainer({required bool isAuthenticated}) {
      final container = ProviderContainer(
        overrides: [
          isAuthenticatedProvider.overrideWithValue(isAuthenticated),
          storeRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('uses quoteDiscount without creating order when unauthenticated',
        () async {
      final container = createContainer(isAuthenticated: false);
      final provider = productDiscountNotifierProvider('course-c');
      final notifier = container.read(provider.notifier);

      notifier.setSelectedPlanDetailId(101);
      await notifier.applyCoupon('TEST50');

      expect(dataSource.quoteDiscountCalls, 1);
      expect(dataSource.lastQuotedPlanDetailId, 101);
      expect(dataSource.createOrderCalls, 0);
      expect(dataSource.applyCouponCalls, 0);

      final order = container.read(provider).valueOrNull;
      expect(order, isNotNull);
      expect(order!.isQuote, isTrue);
      expect(order.id, 0);
      expect(order.status, OrderDto.quoteStatus);
      expect(order.total, '150.00');
      expect(order.subtotal, '300.00');
      expect(order.orderItems.single.price, '150.00');
      expect(order.orderItems.single.priceBeforeDiscounts, '300.00');
      expect(notifier.orderId, isNull);
      expect(notifier.appliedCouponCode, 'TEST50');
    });

    test('sets AsyncError on invalid guest coupon code', () async {
      final container = createContainer(isAuthenticated: false);
      final provider = productDiscountNotifierProvider('course-c');
      final notifier = container.read(provider.notifier);

      await notifier.applyCoupon('INVALID');

      expect(dataSource.quoteDiscountCalls, 1);
      expect(dataSource.createOrderCalls, 0);
      expect(container.read(provider).hasError, isTrue);
    });

    test('removeCoupon clears guest quote without network calls', () async {
      final container = createContainer(isAuthenticated: false);
      final provider = productDiscountNotifierProvider('course-c');
      final notifier = container.read(provider.notifier);

      await notifier.applyCoupon('TEST50');
      expect(container.read(provider).valueOrNull, isNotNull);

      await notifier.removeCoupon();
      expect(container.read(provider).valueOrNull, isNull);
      expect(notifier.appliedCouponCode, isNull);
      expect(dataSource.applyCouponCalls, 0);
    });

    test('uses createOrder + applyCoupon when authenticated', () async {
      final container = createContainer(isAuthenticated: true);
      final provider = productDiscountNotifierProvider('course-c');
      final notifier = container.read(provider.notifier);

      await notifier.applyCoupon('TEST50');

      expect(dataSource.quoteDiscountCalls, 0);
      expect(dataSource.createOrderCalls, 1);
      expect(dataSource.applyCouponCalls, 1);
      expect(notifier.orderId, isNotNull);
      expect(container.read(provider).valueOrNull?.isQuote, isFalse);
      expect(container.read(provider).valueOrNull?.id, isPositive);
    });
  });
}
