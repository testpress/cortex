import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:courses/repositories/store_repository.dart';
import 'package:courses/repositories/course_repository.dart';
import 'package:courses/widgets/store/product_expandable_course_card.dart';

class MockSentryService extends SentryService {
  @override
  Future<void> captureException(dynamic exception,
      {Map<String, dynamic>? contexts,
      AppErrorLevel? level,
      dynamic stackTrace,
      Map<String, String>? tags,
      bool bypassFilter = false}) async {}
}

class FakeStoreRepository extends StoreRepository {
  FakeStoreRepository({required super.source, required this.product})
      : super(sentryService: MockSentryService());

  final ProductDto product;
  bool clearAllCalled = false;
  int fetchProductsCalls = 0;

  @override
  void clearAll() {
    clearAllCalled = true;
    super.clearAll();
  }

  @override
  Future<ProductDto> fetchProductDetail(String slug) async {
    return product;
  }

  @override
  Future<PaginatedResponseDto<ProductDto>> fetchProducts({
    String? search,
    String? category,
    int? page,
    bool appleIap = false,
  }) async {
    fetchProductsCalls++;
    return PaginatedResponseDto(
      count: 0,
      next: null,
      previous: null,
      results: [],
    );
  }

  int? lastPlanDetailId;
  int createAndConfirmOrderCalls = 0;
  int createOrderCalls = 0;
  int applyCouponCalls = 0;
  int confirmOrderCalls = 0;
  String? lastAppliedCouponCode;
  final List<String> callOrder = [];
  bool shouldThrowOnApplyCoupon = false;

  @override
  Future<OrderDto> createAndConfirmOrder(
    String productSlug, {
    int? planDetailId,
    int? installmentPlanId,
  }) async {
    createAndConfirmOrderCalls++;
    callOrder.add('createAndConfirmOrder');
    lastPlanDetailId = planDetailId;
    return const OrderDto(
      id: 101,
      status: 'Completed',
      total: '300.00',
      subtotal: '300.00',
    );
  }

  int verifyAppleIapCalls = 0;
  String? lastSignedTransactionInfo;
  String? lastPaymentMethod;
  int? lastPriceId;

  @override
  Future<OrderDto> createOrder(
    String slug, {
    int? priceId,
    int? planDetailId,
    int? installmentPlanId,
    String? paymentMethod,
  }) async {
    createOrderCalls++;
    lastPriceId = priceId;
    lastPaymentMethod = paymentMethod;
    callOrder.add('createOrder');
    return OrderDto(
      id: 1,
      status: paymentMethod == 'apple_iap' ? 'Confirmed' : 'Draft',
      total: '300.00',
      subtotal: '300.00',
      appAccountToken: paymentMethod == 'apple_iap'
          ? '550e8400-e29b-41d4-a716-446655440000'
          : null,
    );
  }

  @override
  Future<OrderDto> verifyAppleIapTransaction({
    required int orderId,
    required String appleProductId,
    required String transactionData,
    String? transactionId,
  }) async {
    verifyAppleIapCalls++;
    lastSignedTransactionInfo = transactionData;
    return OrderDto(
      id: orderId,
      status: 'Completed',
      total: '300.00',
      subtotal: '300.00',
    );
  }

  int removeCouponCalls = 0;

  @override
  Future<OrderDto> applyCoupon(int orderId, String couponCode) async {
    applyCouponCalls++;
    callOrder.add('applyCoupon');
    if (shouldThrowOnApplyCoupon) {
      throw const ApiException(
        'Coupon not valid for this user',
        statusCode: 400,
        data: {'detail': 'Coupon not valid for this user'},
      );
    }
    lastAppliedCouponCode = couponCode;
    return const OrderDto(
      id: 1,
      status: 'Draft',
      total: '200.00',
      subtotal: '300.00',
    );
  }

  @override
  Future<OrderDto> confirmOrder(
    int orderId, [
    Map<String, dynamic> data = const {},
  ]) async {
    confirmOrderCalls++;
    callOrder.add('confirmOrder');
    return const OrderDto(
      id: 1,
      status: 'Completed',
      total: '150.00',
      subtotal: '300.00',
    );
  }

  @override
  Future<DiscountQuoteDto> quoteDiscount({
    required String productSlug,
    required String code,
    int? planDetailId,
  }) async {
    return const DiscountQuoteDto(
      originalPrice: '999.00',
      discountAmount: '499.50',
      discountedPrice: '499.50',
      processingFee: '0.00',
      total: '499.50',
    );
  }

  @override
  Future<OrderDto> removeCoupon(int orderId) async {
    removeCouponCalls++;
    return const OrderDto(
      id: 1,
      status: 'Draft',
      total: '300.00',
      subtotal: '300.00',
    );
  }
}

class FakeCourseRepository extends CourseRepository {
  FakeCourseRepository()
      : super(AppDatabase(NativeDatabase.memory()), const MockDataSource(),
            MockSentryService());

  int refreshCoursesCalls = 0;

  @override
  Future<PaginatedResponseDto<CourseDto>> refreshCourses({
    int page = 1,
    dynamic tags,
  }) async {
    refreshCoursesCalls++;
    return PaginatedResponseDto(
      count: 0,
      next: null,
      previous: null,
      results: [],
    );
  }
}

class _FakeAuthenticatedAuth extends Auth {
  @override
  bool build() => true;
}

class _FakeGuestAuth extends Auth {
  @override
  bool build() => false;
}

void main() {
  late UrlLauncherPlatform originalUrlLauncher;
  late _MockUrlLauncherPlatform mockUrlLauncher;

  setUp(() {
    WebViewPlatform.instance = _FakeWebViewPlatform();
    originalUrlLauncher = UrlLauncherPlatform.instance;
    mockUrlLauncher = _MockUrlLauncherPlatform();
    UrlLauncherPlatform.instance = mockUrlLauncher;
  });

  tearDown(() {
    UrlLauncherPlatform.instance = originalUrlLauncher;
  });

  Widget wrapRouter(
    Widget child, {
    List<Override> overrides = const [],
    bool isAuthenticated = true,
  }) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => child,
        ),
        GoRoute(
          path: '/study',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => Text(
            'LOGIN:${state.uri.queryParameters['redirect'] ?? ''}',
          ),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        authProvider.overrideWith(
          isAuthenticated ? _FakeAuthenticatedAuth.new : _FakeGuestAuth.new,
        ),
        courseListProvider.overrideWith(
          () => _FakeEnrolledCourseList(const []),
        ),
        ...overrides,
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return WidgetsApp.router(
                color: const Color(0xFF000000),
                routerConfig: router,
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
              );
            },
          ),
        ),
      ),
    );
  }

  final testProduct = ProductDto(
    id: 524,
    title: 'Test Course Product',
    slug: 'test-course-product',
    price: '300.00',
    courses: const [372],
  );

  group('ProductDetailScreen Payment & Store Refresh', () {
    testWidgets(
        'clears store repository cache and refreshes study courses on successful purchase',
        (tester) async {
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: testProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: testProduct),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Test Course Product'), findsWidgets);
      expect(fakeRepo.clearAllCalled, isFalse);
      expect(fakeCourseRepo.refreshCoursesCalls, 0);

      // Find and tap Buy Now button
      final buyNowFinder = find.byType(AppButton);
      expect(buyNowFinder, findsOneWidget);

      await tester.tap(buyNowFinder);
      await tester.pumpAndSettle();

      // Find Start Learning on PaymentProcessingScreen and tap it
      final startLearningButton = find.text('Start Learning');
      expect(startLearningButton, findsOneWidget);

      await tester.tap(startLearningButton);
      await tester.pumpAndSettle();

      // Verify payment processing screen completed and triggered both store cache clear and study course sync
      expect(fakeRepo.clearAllCalled, isTrue);
      expect(fakeCourseRepo.refreshCoursesCalls, 1);
    });

    testWidgets(
        'launches external paymentLink on Android without creating an order',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        const whatsappUrl =
            'https://wa.me/918982068851?text=Hello%20I%20want%20to%20buy';
        const linkProduct = ProductDto(
          id: 530,
          title: 'UPSC Foundation',
          slug: 'upsc-foundation',
          price: '9999.00',
          courses: [372],
          paymentLink: whatsappUrl,
        );
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          product: linkProduct,
        );
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            const ProductDetailScreen(product: linkProduct),
            overrides: [
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton));
        await tester.pumpAndSettle();

        expect(mockUrlLauncher.launchedUrls, [whatsappUrl]);
        expect(fakeRepo.createAndConfirmOrderCalls, 0);
        expect(find.text('Start Learning'), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets(
        'skips external paymentLink on iOS and proceeds with native checkout',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        const linkProduct = ProductDto(
          id: 531,
          title: 'UPSC Foundation iOS',
          slug: 'upsc-foundation-ios',
          price: '9999.00',
          courses: [372],
          paymentLink: 'https://wa.me/918982068851',
        );
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          product: linkProduct,
        );
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            const ProductDetailScreen(product: linkProduct),
            overrides: [
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton));
        await tester.pumpAndSettle();

        expect(mockUrlLauncher.launchedUrls, isEmpty);
        expect(fakeRepo.createAndConfirmOrderCalls, 1);
        expect(find.text('Start Learning'), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets(
        'falls back to native checkout when external paymentLink fails to launch',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        mockUrlLauncher.launchUrlResult = false;
        const linkProduct = ProductDto(
          id: 532,
          title: 'UPSC Fallback',
          slug: 'upsc-fallback',
          price: '4999.00',
          courses: [372],
          paymentLink: 'https://wa.me/918982068851',
        );
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          product: linkProduct,
        );
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            const ProductDetailScreen(product: linkProduct),
            overrides: [
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton));
        await tester.pumpAndSettle();

        expect(mockUrlLauncher.launchedUrls, ['https://wa.me/918982068851']);
        expect(fakeRepo.createAndConfirmOrderCalls, 1);
        expect(find.text('Start Learning'), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets(
        'trims whitespace-padded paymentLink and prevents duplicate launches on double tap',
        (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        final completer = Completer<bool>();
        mockUrlLauncher.pendingLaunch = completer;
        const linkProduct = ProductDto(
          id: 533,
          title: 'UPSC Whitespace & Double Tap',
          slug: 'upsc-double-tap',
          price: '4999.00',
          courses: [372],
          paymentLink: '  https://wa.me/918982068851?text=Hi  ',
        );
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          product: linkProduct,
        );
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            const ProductDetailScreen(product: linkProduct),
            overrides: [
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton));
        await tester.pump();
        await tester.tap(find.byType(AppButton));
        await tester.pump();

        completer.complete(true);
        await tester.pumpAndSettle();

        expect(
          mockUrlLauncher.launchedUrls,
          ['https://wa.me/918982068851?text=Hi'],
        );
        expect(fakeRepo.createAndConfirmOrderCalls, 0);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets(
        'renders Free label and omits strikethrough for zero-priced product',
        (tester) async {
      final freeProduct = ProductDto(
        id: 525,
        title: 'Free Introductory Course',
        slug: 'free-intro-course',
        price: '0.00',
        strikeThroughPrice: '1000.00',
        courses: const [373],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: freeProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: freeProduct),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Free Introductory Course'), findsWidgets);
      expect(find.text('FREE'), findsOneWidget);
      expect(find.text('₹0.00'), findsNothing);
      expect(find.text('₹1000.00'), findsNothing);
    });

    testWidgets('renders circle-x icon to remove coupon instead of text',
        (tester) async {
      final couponProduct = ProductDto(
        id: 524,
        title: 'Test Course Product',
        slug: 'test-course-product',
        price: '300.00',
        courses: const [372],
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: couponProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: couponProduct),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      // Open discount sheet
      await tester.tap(find.text('Have a discount code?'));
      await tester.pumpAndSettle();

      // Enter coupon and apply
      await tester.enterText(find.byType(EditableText), 'SAVE100');
      await tester.pumpAndSettle();
      await tester.tap(find.text('APPLY'));
      await tester.pumpAndSettle();

      // Tap Done
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Applied coupon card should show code, savings, and circle-x icon, NOT 'Remove' text
      expect(find.text('SAVE100'), findsOneWidget);
      expect(find.text('You saved ₹100.00'), findsOneWidget);
      expect(find.byIcon(LucideIcons.xCircle), findsOneWidget);
      expect(find.text('Remove'), findsNothing);

      // Tap circle-x icon to remove coupon
      await tester.tap(find.byIcon(LucideIcons.xCircle));
      await tester.pumpAndSettle();

      // Should be removed and called backend removeCoupon
      expect(fakeRepo.removeCouponCalls, 1);
      expect(find.byIcon(LucideIcons.xCircle), findsNothing);
      expect(find.text('Have a discount code?'), findsOneWidget);
    });

    testWidgets(
        'plan-based product shows inline Choose a plan, duration pills, plan cards, and Proceed to Buy',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final subProduct = ProductDto(
        id: 526,
        title: 'Subscription Test Course',
        slug: 'sub-test-course',
        price: '599.00',
        courses: const [372],
        benefits: const [
          ProductBenefitDto(id: 1, name: 'Recorded lectures', order: 1),
          ProductBenefitDto(id: 2, name: 'Mentorship calls', order: 2),
        ],
        plans: const [
          SubscriptionPlanDto(
            id: 201,
            productId: 526,
            name: 'Basic Access',
            benefitIds: [1],
            planDetails: [
              PlanDetailDto(
                id: 301,
                durationInDays: 90,
                price: '2999.00',
              ),
              PlanDetailDto(
                id: 302,
                durationInDays: 180,
                price: '4999.00',
              ),
            ],
          ),
          SubscriptionPlanDto(
            id: 202,
            productId: 526,
            name: 'Premium Elite',
            benefitIds: [1, 2],
            planDetails: [
              PlanDetailDto(
                id: 303,
                durationInDays: 90,
                price: '5999.00',
              ),
              PlanDetailDto(
                id: 304,
                durationInDays: 180,
                price: '8999.00',
              ),
            ],
          ),
        ],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: subProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: subProduct),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      // Verify inline "Choose a plan" and duration selector pills
      expect(find.text('Choose a plan'), findsOneWidget);
      expect(find.text('90 days'), findsWidgets);
      expect(find.text('180 days'), findsOneWidget);

      // Verify plan cards rendered inline
      expect(find.text('Basic Access'), findsWidgets);
      expect(find.text('Premium Elite'), findsWidgets);

      // Verify "Proceed to Buy" is displayed (since plan is pre-selected) and installments hidden
      expect(find.text('Proceed to Buy'), findsOneWidget);
      expect(find.text('Pay in installments'), findsNothing);

      // Verify Compare plans section
      expect(find.text('Compare plans'), findsOneWidget);
      expect(find.text('Recorded lectures'), findsOneWidget);
      expect(find.text('Mentorship calls'), findsOneWidget);

      // Tap on 180 days duration pill -> updates selection to duration 180
      await tester.tap(find.text('180 days'));
      await tester.pumpAndSettle();

      // Tap on Premium Elite tab in Compare plans -> two-way sync updates active plan to 202
      await tester.ensureVisible(find.text('Premium Elite').last);
      await tester.tap(find.text('Premium Elite').last);
      await tester.pumpAndSettle();

      // Tap Proceed to Buy -> creates order with selected planDetailId 304 (Premium Elite 180 days)
      await tester.tap(find.text('Proceed to Buy'));
      await tester.pumpAndSettle();

      expect(fakeRepo.lastPlanDetailId, 304);
    });

    testWidgets(
        'curriculum scopes to base course and excludes subscription-only courses',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      const baseCourse = ProductCourseDto(
        id: 1200,
        title: 'Base Video Course',
        slug: 'base-video-course',
        chaptersCount: 10,
      );
      const planCourse = ProductCourseDto(
        id: 1861,
        title: 'Plan Tier Course',
        slug: 'plan-tier-course',
        chaptersCount: 2,
      );
      final product = ProductDto(
        id: 526,
        title: 'Multi-Course Product',
        slug: 'multi-course-product',
        price: '599.00',
        descriptionHtml: '<p>Description</p>',
        courses: const [1200, 1861],
        coursesDetails: const [baseCourse, planCourse],
        plans: const [
          SubscriptionPlanDto(
            id: 201,
            productId: 526,
            name: 'Tier Plan',
            courseIds: [1861],
            planDetails: [
              PlanDetailDto(
                id: 301,
                durationInDays: 30,
                price: '599.00',
              ),
            ],
          ),
        ],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: product),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to Curriculum tab and tap it
      await tester.scrollUntilVisible(
        find.text('Curriculum'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Curriculum'));
      await tester.pumpAndSettle();

      // Base course should be rendered in expandable course card, but plan course excluded
      expect(
        find.descendant(
          of: find.byType(ProductExpandableCourseCard),
          matching: find.text('Base Video Course'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(ProductExpandableCourseCard),
          matching: find.text('Plan Tier Course'),
        ),
        findsNothing,
      );
    });

    testWidgets(
        'renders faculty row and section, and opens faculty profile screen',
        (tester) async {
      WebViewPlatform.instance = _FakeWebViewPlatform();

      final facultyProduct = ProductDto(
        id: 999,
        title: 'UPSC Complete Course',
        slug: 'upsc-complete',
        price: '4999.00',
        courses: const [],
        faculty: const [
          ProductFacultyDto(
            id: 1,
            name: 'Dr. Ananya Rao',
            initials: 'AR',
            subjects: ['Polity', 'Governance'],
            shortDescription: 'Former civil servant teaching polity.',
            yearsOfExperience: 14,
            highlights: ['Author of Polity Simple'],
            qualifications: ['PhD JNU'],
            bio: 'Six years in civil service.',
            teaches: [
              FacultyTeachingDto(
                id: 101,
                course: 'Prelims GS',
                subject: 'Polity',
                videoUrl: 'https://example.com/prelims.mp4',
              ),
            ],
          ),
          ProductFacultyDto(
            id: 2,
            name: 'Rahul Mehta',
            initials: 'RM',
            subjects: ['History'],
          ),
        ],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: facultyProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: facultyProduct),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Verify faculty summary row
      expect(find.byType(ProductFacultySummary), findsOneWidget);
      expect(find.text('Taught by Dr. Ananya Rao and 1 more'), findsOneWidget);

      // Tap summary row to scroll to Meet your faculty section
      await tester.tap(find.byType(ProductFacultySummary));
      await tester.pumpAndSettle();

      // Verify Meet your faculty section
      expect(find.byType(ProductFacultySection), findsOneWidget);
      expect(find.text('Meet your faculty'), findsOneWidget);

      // Scroll to Meet your faculty card and tap it
      await tester.ensureVisible(find.text('Meet your faculty'));
      await tester.tap(find.text('Dr. Ananya Rao').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Verify Faculty profile screen opens
      expect(find.byType(FacultyProfileScreen), findsOneWidget);
      expect(find.text('Faculty profile'), findsOneWidget);
      expect(find.text('Author of Polity Simple'), findsOneWidget);

      // Tap back button on the screen
      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();

      // Screen should be closed
      expect(find.byType(FacultyProfileScreen), findsNothing);
    });

    testWidgets('tapping faculty summary row scrolls to faculty section',
        (tester) async {
      final facultyProduct = ProductDto(
        id: 701,
        title: 'Long Course with Faculty',
        slug: 'long-course-with-faculty',
        price: '500.00',
        courses: const [100],
        descriptionHtml: '<p>${'Long description content.<br/>' * 40}</p>',
        faculty: const [
          ProductFacultyDto(
            id: 1,
            name: 'Dr. Ananya Rao',
            initials: 'AR',
            subjects: ['Polity'],
            shortDescription: 'Author of Polity Simple',
          ),
        ],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: facultyProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: facultyProduct),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final scrollableFinder = find.byType(Scrollable).first;
      final scrollableState = tester.state<ScrollableState>(scrollableFinder);
      expect(scrollableState.position.pixels, 0.0);

      await tester.tap(find.byType(ProductFacultySummary));
      await tester.pumpAndSettle();

      expect(scrollableState.position.pixels, greaterThan(0.0));
    });

    testWidgets('renders "What you get" section when product has benefits',
        (tester) async {
      final productWithBenefits = ProductDto(
        id: 999,
        title: 'Masterclass with Perks',
        slug: 'masterclass-perks',
        price: '2999.00',
        courses: const [],
        benefits: const [
          ProductBenefitDto(id: 1, name: 'Live Doubt Clearing'),
          ProductBenefitDto(id: 2, name: '1-on-1 Faculty Mentorship'),
        ],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: productWithBenefits,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: productWithBenefits),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('What you get'), findsOneWidget);
      expect(find.text('Live Doubt Clearing'), findsOneWidget);
      expect(find.text('1-on-1 Faculty Mentorship'), findsOneWidget);
      expect(find.byIcon(LucideIcons.sparkles), findsOneWidget);
      expect(find.byIcon(LucideIcons.checkCircle2), findsNWidgets(2));
    });

    testWidgets('omits "What you get" section when product has no benefits',
        (tester) async {
      final productWithoutBenefits = ProductDto(
        id: 998,
        title: 'Simple Course',
        slug: 'simple-course',
        price: '999.00',
        courses: const [],
        benefits: const [],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: productWithoutBenefits,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(product: productWithoutBenefits),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('What you get'), findsNothing);
      expect(find.byIcon(LucideIcons.sparkles), findsNothing);
    });

    testWidgets('redirects guest to /login when tapping Buy Now', (
      tester,
    ) async {
      const sampleProduct = ProductDto(
        id: 1,
        title: 'Sample Course',
        slug: 'sample-course',
        descriptionHtml: '',
        shortDescription: '',
        price: '999.00',
        courses: [],
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: sampleProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          const ProductDetailScreen(product: sampleProduct),
          isAuthenticated: false,
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buy Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        find.text('LOGIN:/store/product/sample-course'),
        findsOneWidget,
      );
    });

    testWidgets(
        're-applies guest coupon via createOrder + applyCoupon when purchasing after login',
        (tester) async {
      const sampleProduct = ProductDto(
        id: 1,
        title: 'Sample Course',
        slug: 'sample-course',
        descriptionHtml: '',
        shortDescription: '',
        price: '999.00',
        courses: [],
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: sampleProduct,
      );
      final fakeCourseRepo = FakeCourseRepository();
      final authStateProvider = StateProvider<bool>((ref) => false);

      await tester.pumpWidget(
        wrapRouter(
          const ProductDetailScreen(product: sampleProduct),
          overrides: [
            isAuthenticatedProvider
                .overrideWith((ref) => ref.watch(authStateProvider)),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProductDetailScreen)),
      );
      await container
          .read(productDiscountNotifierProvider(sampleProduct.slug).notifier)
          .applyCoupon('TEST50');
      await tester.pumpAndSettle();

      // Simulate login while the screen/provider stays alive.
      container.read(authStateProvider.notifier).state = true;
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buy Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(fakeRepo.createAndConfirmOrderCalls, 0);
      expect(fakeRepo.createOrderCalls, 1);
      expect(fakeRepo.applyCouponCalls, 1);
      expect(fakeRepo.confirmOrderCalls, 1);
      expect(
          fakeRepo.callOrder, ['createOrder', 'applyCoupon', 'confirmOrder']);
      expect(fakeRepo.lastAppliedCouponCode, 'TEST50');
    });

    testWidgets(
        'surfaces error and clears guest quote when applyCoupon throws after login',
        (tester) async {
      const sampleProduct = ProductDto(
        id: 1,
        title: 'Sample Course',
        slug: 'sample-course',
        descriptionHtml: '',
        shortDescription: '',
        price: '999.00',
        courses: [],
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: sampleProduct,
      )..shouldThrowOnApplyCoupon = true;
      final fakeCourseRepo = FakeCourseRepository();
      final authStateProvider = StateProvider<bool>((ref) => false);

      await tester.pumpWidget(
        wrapRouter(
          const ProductDetailScreen(product: sampleProduct),
          overrides: [
            isAuthenticatedProvider
                .overrideWith((ref) => ref.watch(authStateProvider)),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(ProductDetailScreen)),
      );
      await container
          .read(productDiscountNotifierProvider(sampleProduct.slug).notifier)
          .applyCoupon('TEST50');
      await tester.pumpAndSettle();

      // Simulate login while the screen/provider stays alive.
      container.read(authStateProvider.notifier).state = true;
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buy Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(fakeRepo.createOrderCalls, 1);
      expect(fakeRepo.applyCouponCalls, 1);
      expect(fakeRepo.confirmOrderCalls, 0);
      expect(fakeRepo.createAndConfirmOrderCalls, 0);
      expect(
        container
            .read(productDiscountNotifierProvider(sampleProduct.slug))
            .valueOrNull,
        isNull,
      );
      expect(
        container
            .read(productDiscountNotifierProvider(sampleProduct.slug).notifier)
            .appliedCouponCode,
        isNull,
      );
    });
  });

  group('Apple IAP Purchase Flow', () {
    testWidgets(
        'displays localized StoreKit price and hides coupons/installments on iOS when appleIapEnabled is true',
        (tester) async {
      final iapClient = _FakeAppleIapClient()
        ..nextQueryResponse = ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'com.test.ias100',
              title: 'IAS Mock Test',
              description: 'Mock test',
              price: r'$1.99',
              rawPrice: 1.99,
              currencyCode: 'USD',
            ),
          ],
          notFoundIDs: const [],
        );
      addTearDown(iapClient.dispose);

      final product = ProductDto(
        id: 701,
        title: 'IAS Mock Test',
        slug: 'ias-mock-test',
        price: '100.00',
        courses: const [],
        appleProductId: 'com.test.ias100',
        appleIapEnabled: true,
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
            appleIapServiceProvider.overrideWithValue(
              AppleIapService(client: iapClient),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(r'$1.99'), findsOneWidget);
      expect(find.text('₹100.00'), findsNothing);
      expect(find.text('Have a discount code?'), findsNothing);
      expect(find.text('Pay in installments'), findsNothing);
      expect(find.text('Buy Now'), findsOneWidget);
    });

    testWidgets(
        'shows Start Learning instead of Buy Now when student already has access',
        (tester) async {
      final iapClient = _FakeAppleIapClient();
      addTearDown(iapClient.dispose);

      final product = ProductDto(
        id: 702,
        title: 'Enrolled Course Product',
        slug: 'enrolled-course-product',
        price: '100.00',
        courses: const [42],
        appleProductId: 'com.test.enrolled',
        appleIapEnabled: true,
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            appleIapServiceProvider.overrideWithValue(
              AppleIapService(client: iapClient),
            ),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
            courseListProvider.overrideWith(
              () => _FakeEnrolledCourseList([
                CourseDto(
                  id: '42',
                  title: 'Course 42',
                  colorIndex: 0,
                  chapterCount: 1,
                  totalContents: 1,
                ),
              ]),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start Learning'), findsOneWidget);
      expect(find.text('Buy Now'), findsNothing);
      expect(find.text('₹100.00'), findsNothing);
    });

    testWidgets(
        'blocks external gateway fallback when Apple IAP product is unavailable on iOS',
        (tester) async {
      final iapClient = _FakeAppleIapClient()..available = false;
      addTearDown(iapClient.dispose);

      final product = ProductDto(
        id: 703,
        title: 'Unavailable IAP Product',
        slug: 'unavailable-iap',
        price: '100.00',
        courses: const [],
        appleProductId: 'com.test.missing',
        appleIapEnabled: true,
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
            isAuthenticatedProvider.overrideWithValue(true),
            appleIapServiceProvider.overrideWithValue(
              AppleIapService(client: iapClient),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buy Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(fakeRepo.createOrderCalls, 0);
      expect(fakeRepo.createAndConfirmOrderCalls, 0);
      expect(
        find.text('This product is currently unavailable on the App Store.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets(
        'completes StoreKit purchase, verifies transaction, and handles cancelled/error states',
        (tester) async {
      final iapClient = _FakeAppleIapClient()
        ..nextQueryResponse = ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'com.test.buy1',
              title: 'Buyable Course',
              description: 'Desc',
              price: '₹499.00',
              rawPrice: 499.0,
              currencyCode: 'INR',
            ),
          ],
          notFoundIDs: const [],
        );
      addTearDown(iapClient.dispose);

      final product = ProductDto(
        id: 704,
        title: 'Buyable Course',
        slug: 'buyable-course',
        price: '499.00',
        courses: const [],
        appleProductId: 'com.test.buy1',
        appleIapEnabled: true,
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
            isAuthenticatedProvider.overrideWithValue(true),
            appleIapServiceProvider.overrideWithValue(
              AppleIapService(client: iapClient),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buy Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(fakeRepo.createOrderCalls, 1);
      expect(fakeRepo.lastPaymentMethod, 'apple_iap');
      expect(
        iapClient.lastPurchaseParam?.applicationUserName,
        '550e8400-e29b-41d4-a716-446655440000',
      );

      // Emit cancelled first
      iapClient.controller.add([
        PurchaseDetails(
          productID: 'com.test.buy1',
          verificationData: PurchaseVerificationData(
            localVerificationData: '',
            serverVerificationData: '',
            source: 'app_store',
          ),
          transactionDate: '1700000000',
          status: PurchaseStatus.canceled,
        ),
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Purchase was cancelled.'), findsOneWidget);
      expect(fakeRepo.verifyAppleIapCalls, 0);
      await tester.pump(const Duration(seconds: 3));

      // Emit purchased after initiating a new purchase -> verifies and completes
      await tester.tap(find.text('Buy Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final jwsToken =
          'eyJhbGciOiJFUzI1NiJ9.eyJhcHBBY2NvdW50VG9rZW4iOiI1NTBlODQwMC1lMjliLTQxZDQtYTcxNi00NDY2NTU0NDAwMDAifQ.sig';
      iapClient.controller.add([
        PurchaseDetails(
          purchaseID: 'txn-999',
          productID: 'com.test.buy1',
          verificationData: PurchaseVerificationData(
            localVerificationData: 'local',
            serverVerificationData: jwsToken,
            source: 'app_store',
          ),
          transactionDate: '1700000001',
          status: PurchaseStatus.purchased,
        )..pendingCompletePurchase = true,
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(fakeRepo.verifyAppleIapCalls, 1);
      expect(fakeRepo.lastSignedTransactionInfo, jwsToken);
      expect(iapClient.lastCompletedPurchase?.purchaseID, 'txn-999');
      expect(find.text('Purchase completed successfully.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets('preserves existing checkout UI on Android', (tester) async {
      final product = ProductDto(
        id: 705,
        title: 'Android Product',
        slug: 'android-product',
        price: '100.00',
        courses: const [],
        appleProductId: 'com.test.android',
        appleIapEnabled: true,
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: false,
          ),
          overrides: [
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹100.00'), findsOneWidget);
      expect(find.text('Have a discount code?'), findsOneWidget);
      expect(find.text('Pay in installments'), findsOneWidget);
    });

    testWidgets(
        'falls back to backend apple_iap formatted price instead of web price when StoreKit has not loaded product',
        (tester) async {
      final iapClient = _FakeAppleIapClient()
        ..nextQueryResponse = ProductDetailsResponse(
          productDetails: const [],
          notFoundIDs: const ['in.testpress.staging.demo.price_12'],
        );

      const product = ProductDto(
        id: 3,
        title: 'Test',
        slug: 'test',
        price: '1000.00',
        strikeThroughPrice: '5000.00',
        courses: [101],
        appleIapEnabled: true,
        prices: [
          PriceDto(
            id: 12,
            name: '',
            price: '1000.00',
            appleProductId: 'in.testpress.staging.demo.price_12',
            appleFormattedPrice: '₹2000.0',
          ),
        ],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({'apple_iap_enabled': true}),
            ),
            appleIapServiceProvider
                .overrideWithValue(AppleIapService(client: iapClient)),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹2000.0'), findsOneWidget);
      expect(find.text('₹1000.00'), findsNothing);
      expect(find.text('₹5000.00'), findsNothing);
    });

    testWidgets(
        'shows price Skeletonizer while StoreKit query is in flight on iOS then replaces it with localized price',
        (tester) async {
      final queryCompleter = Completer<ProductDetailsResponse>();
      final iapClient = _FakeAppleIapClient()
        ..onQueryProductDetails = (_) => queryCompleter.future;
      addTearDown(iapClient.dispose);

      const product = ProductDto(
        id: 710,
        title: 'Skeleton Price Course',
        slug: 'skeleton-price-course',
        price: '100.00',
        courses: [101],
        appleProductId: 'com.test.skeleton',
        appleIapEnabled: true,
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({'apple_iap_enabled': true}),
            ),
            appleIapServiceProvider
                .overrideWithValue(AppleIapService(client: iapClient)),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final enabledSkeletonizer = find.byWidgetPredicate(
        (w) => w is Skeletonizer && w.enabled,
      );
      expect(enabledSkeletonizer, findsOneWidget);

      queryCompleter.complete(
        ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'com.test.skeleton',
              title: 'Skeleton Price Course',
              description: 'Desc',
              price: r'$1.99',
              rawPrice: 1.99,
              currencyCode: 'USD',
            ),
          ],
          notFoundIDs: const [],
        ),
      );
      await tester.pumpAndSettle();

      expect(enabledSkeletonizer, findsNothing);
      expect(find.text(r'$1.99'), findsOneWidget);
      expect(find.text('₹100.00'), findsNothing);
    });

    testWidgets(
        'hides plans and plan details without apple_iap on iOS while keeping them on Android',
        (tester) async {
      final iapClient = _FakeAppleIapClient()
        ..nextQueryResponse = ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'com.test.plan_30',
              title: 'IAP Plan 30d',
              description: 'Desc',
              price: r'$2.99',
              rawPrice: 2.99,
              currencyCode: 'USD',
            ),
          ],
          notFoundIDs: const [],
        );
      addTearDown(iapClient.dispose);

      const product = ProductDto(
        id: 711,
        title: 'Mixed Plan Product',
        slug: 'mixed-plan-product',
        price: '300.00',
        courses: [101],
        appleIapEnabled: true,
        plans: [
          SubscriptionPlanDto(
            id: 1,
            productId: 711,
            name: 'Web Only Plan',
            planDetailIds: [101],
            planDetails: [
              PlanDetailDto(
                id: 101,
                durationInDays: 90,
                price: '500.00',
                appleProductId: null,
              ),
            ],
          ),
          SubscriptionPlanDto(
            id: 2,
            productId: 711,
            name: 'IAP Plan',
            planDetailIds: [102, 103],
            planDetails: [
              PlanDetailDto(
                id: 102,
                durationInDays: 180,
                price: '900.00',
                appleProductId: null,
              ),
              PlanDetailDto(
                id: 103,
                durationInDays: 30,
                price: '300.00',
                appleProductId: 'com.test.plan_30',
              ),
            ],
          ),
        ],
      );

      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({'apple_iap_enabled': true}),
            ),
            appleIapServiceProvider
                .overrideWithValue(AppleIapService(client: iapClient)),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Web Only Plan'), findsNothing);
      expect(find.text('IAP Plan'), findsWidgets);
      expect(find.text('90 days'), findsNothing);
      expect(find.text('180 days'), findsNothing);
      expect(find.text('30 days'), findsNothing);
      expect(find.text(r'$2.99'), findsWidgets);

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: false,
          ),
          overrides: [
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({'apple_iap_enabled': false}),
            ),
            appleIapServiceProvider
                .overrideWithValue(AppleIapService(client: iapClient)),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Web Only Plan'), findsWidgets);
      expect(find.text('IAP Plan'), findsWidgets);
      expect(find.text('90 days'), findsWidgets);
      expect(find.text('180 days'), findsWidgets);
      expect(find.text('30 days'), findsWidgets);
    });

    testWidgets(
        'shows Start Learning immediately after Apple IAP verification succeeds before courseList refreshes',
        (tester) async {
      final iapClient = _FakeAppleIapClient()
        ..nextQueryResponse = ProductDetailsResponse(
          productDetails: [
            ProductDetails(
              id: 'com.test.buy_instant',
              title: 'Instant Access Course',
              description: 'Desc',
              price: r'$4.99',
              rawPrice: 4.99,
              currencyCode: 'USD',
            ),
          ],
          notFoundIDs: const [],
        );
      addTearDown(iapClient.dispose);

      const product = ProductDto(
        id: 712,
        title: 'Instant Access Course',
        slug: 'instant-access-course',
        price: '499.00',
        courses: [101],
        appleProductId: 'com.test.buy_instant',
        appleIapEnabled: true,
      );
      final fakeRepo = FakeStoreRepository(
        source: const MockDataSource(),
        product: product,
      );
      final fakeCourseRepo = FakeCourseRepository();

      await tester.pumpWidget(
        wrapRouter(
          ProductDetailScreen(
            product: product,
            isIosOverride: true,
          ),
          overrides: [
            instituteSettingsProvider.overrideWith(
              (ref) => InstituteSettings.fromJson({'apple_iap_enabled': true}),
            ),
            storeRepositoryProvider.overrideWithValue(fakeRepo),
            courseRepositoryProvider
                .overrideWith((ref) async => fakeCourseRepo),
            dataSourceProvider.overrideWithValue(const MockDataSource()),
            isAuthenticatedProvider.overrideWithValue(true),
            courseListProvider.overrideWith(
              () => _FakeEnrolledCourseList(const []),
            ),
            appleIapServiceProvider
                .overrideWithValue(AppleIapService(client: iapClient)),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Buy Now'), findsOneWidget);
      expect(find.text('Start Learning'), findsNothing);

      await tester.tap(find.text('Buy Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      iapClient.controller.add([
        PurchaseDetails(
          purchaseID: 'txn-instant',
          productID: 'com.test.buy_instant',
          verificationData: PurchaseVerificationData(
            localVerificationData: 'local',
            serverVerificationData:
                'eyJhbGciOiJFUzI1NiJ9.eyJhcHBBY2NvdW50VG9rZW4iOiI1NTBlODQwMC1lMjliLTQxZDQtYTcxNi00NDY2NTU0NDAwMDAifQ.sig',
            source: 'app_store',
          ),
          transactionDate: '1700000002',
          status: PurchaseStatus.purchased,
        )..pendingCompletePurchase = true,
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Start Learning'), findsOneWidget);
      expect(find.text('Buy Now'), findsNothing);
      await tester.pump(const Duration(seconds: 3));
    });

    testWidgets(
      'hides price section when user already has valid access',
      (tester) async {
        const product = ProductDto(
          id: 713,
          title: 'Owned Course',
          slug: 'owned-course',
          price: '499.00',
          courses: [101],
          appleProductId: 'com.test.owned',
          appleIapEnabled: true,
        );
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          product: product,
        );
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            const ProductDetailScreen(
              product: product,
              isIosOverride: true,
            ),
            overrides: [
              instituteSettingsProvider.overrideWith(
                (ref) =>
                    InstituteSettings.fromJson({'apple_iap_enabled': true}),
              ),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
              isAuthenticatedProvider.overrideWithValue(true),
              courseListProvider.overrideWith(
                () => _FakeEnrolledCourseList(const [
                  CourseDto(
                    id: '101',
                    title: 'Enrolled Course',
                    colorIndex: 0,
                    chapterCount: 5,
                    totalContents: 20,
                  ),
                ]),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Start Learning'), findsOneWidget);
        expect(find.textContaining('499'), findsNothing);
      },
    );
  });
}

class _FakeEnrolledCourseList extends CourseList {
  _FakeEnrolledCourseList(this._courses);
  final List<CourseDto> _courses;

  @override
  Stream<List<CourseDto>> build() => Stream.value(_courses);
}

class _FakeAppleIapClient implements AppleIapClient {
  bool available = true;
  final StreamController<List<PurchaseDetails>> controller =
      StreamController<List<PurchaseDetails>>.broadcast();
  ProductDetailsResponse? nextQueryResponse;
  Future<ProductDetailsResponse> Function(Set<String>)? onQueryProductDetails;
  PurchaseParam? lastPurchaseParam;
  PurchaseDetails? lastCompletedPurchase;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => controller.stream;

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    if (onQueryProductDetails != null) {
      return onQueryProductDetails!(identifiers);
    }
    return nextQueryResponse ??
        ProductDetailsResponse(productDetails: const [], notFoundIDs: const []);
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    lastPurchaseParam = purchaseParam;
    return true;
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

class _FakePlatformWebViewController extends PlatformWebViewController {
  _FakePlatformWebViewController(super.params) : super.implementation();

  JavaScriptChannelParams? _channelParams;

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {}

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> addJavaScriptChannel(
    JavaScriptChannelParams javaScriptChannelParams,
  ) async {
    _channelParams = javaScriptChannelParams;
  }

  @override
  Future<void> setUserAgent(String? userAgent) async {}

  @override
  Future<String?> getUserAgent() async => 'MockUserAgent';

  @override
  Future<void> setOnConsoleMessage(
    void Function(JavaScriptConsoleMessage consoleMessage) onConsoleMessage,
  ) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {}

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    if (_channelParams != null && _channelParams!.name == 'VideoChannel') {
      Future.microtask(() {
        _channelParams!.onMessageReceived(
          const JavaScriptMessage(message: 'ready'),
        );
      });
    }
  }

  @override
  Future<void> runJavaScript(String javaScript) async {}
}

class _FakePlatformWebViewWidget extends PlatformWebViewWidget {
  _FakePlatformWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _FakePlatformNavigationDelegate extends PlatformNavigationDelegate {
  _FakePlatformNavigationDelegate(super.params) : super.implementation();

  @override
  Future<void> setOnProgress(void Function(int progress) onProgress) async {}

  @override
  Future<void> setOnPageStarted(
    void Function(String url) onPageStarted,
  ) async {}

  @override
  Future<void> setOnPageFinished(
    void Function(String url) onPageFinished,
  ) async {}

  @override
  Future<void> setOnWebResourceError(
    void Function(WebResourceError error) onWebResourceError,
  ) async {}

  @override
  Future<void> setOnNavigationRequest(
    FutureOr<NavigationDecision> Function(NavigationRequest request)
        onNavigationRequest,
  ) async {}

  @override
  Future<void> setOnUrlChange(
    void Function(UrlChange change) onUrlChange,
  ) async {}

  @override
  Future<void> setOnHttpAuthRequest(
    void Function(HttpAuthRequest request) onHttpAuthRequest,
  ) async {}

  @override
  Future<void> setOnHttpError(
    void Function(HttpResponseError error) onHttpError,
  ) async {}
}

class _FakeWebViewPlatform extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return _FakePlatformWebViewController(params);
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) {
    return _FakePlatformNavigationDelegate(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return _FakePlatformWebViewWidget(params);
  }
}

class _MockUrlLauncherPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform {
  bool launchUrlResult = true;
  Completer<bool>? pendingLaunch;
  final List<String> launchedUrls = [];

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchedUrls.add(url);
    if (pendingLaunch != null) {
      return pendingLaunch!.future;
    }
    return launchUrlResult;
  }
}
