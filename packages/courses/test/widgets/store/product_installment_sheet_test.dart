import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';
import 'package:courses/widgets/store/product_installment_sheet.dart';
import 'package:courses/providers/store_providers.dart';
import 'package:courses/providers/course_list_provider.dart';
import 'package:courses/repositories/store_repository.dart';
import 'package:courses/repositories/course_repository.dart';

const _dueTimestamp = '2026-12-05T14:07:38.953008Z';
const _invalidDueDate = '2027-01-04Tinvalid';

class MockSentryService extends SentryService {
  final List<dynamic> capturedExceptions = [];

  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {
    capturedExceptions.add(exception);
  }
}

class FakeStoreRepository extends StoreRepository {
  FakeStoreRepository({
    required super.source,
    this.userInstallmentPlans = const [],
  }) : super(sentryService: MockSentryService());

  final List<UserInstallmentPlanDto> userInstallmentPlans;
  bool clearAllCalled = false;
  int createAndConfirmOrderCalls = 0;

  @override
  void clearAll() {
    clearAllCalled = true;
    super.clearAll();
  }

  @override
  Future<InstallmentPlansResponseDto> getInstallmentPlans(String slug) async {
    return InstallmentPlansResponseDto(
      installmentPlans: const [
        InstallmentPlanDto(
          id: 1,
          price: '300.00',
          numberOfInstallments: 2,
          period: 30,
          displayName: '2-Month Plan',
          installments: [
            InstallmentDto(
              id: 10,
              order: 1,
              price: '150.00',
              isPaid: false,
              isCurrentInstallment: true,
              dueDate: _dueTimestamp,
            ),
            InstallmentDto(
              id: 11,
              order: 2,
              price: '150.00',
              isPaid: true,
              isCurrentInstallment: false,
              dueDate: _invalidDueDate,
              paidOn: '2027-01-04',
            ),
          ],
        ),
      ],
      userInstallmentPlans: userInstallmentPlans,
    );
  }

  @override
  Future<OrderDto> createAndConfirmOrder(
    String productSlug, {
    int? planDetailId,
    int? installmentPlanId,
    Map<String, Object?>? customFields,
    Map<String, CustomFormUpload>? customFieldFiles,
  }) async {
    createAndConfirmOrderCalls++;
    return const OrderDto(
      id: 101,
      status: 'Completed',
      total: '150.00',
      subtotal: '150.00',
    );
  }
}

class FakeCourseRepository extends CourseRepository {
  FakeCourseRepository()
      : super(
          AppDatabase(NativeDatabase.memory()),
          const MockDataSource(),
          MockSentryService(),
        );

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

void main() {
  Widget wrapRouter(Widget child, {List<Override> overrides = const []}) {
    final router = GoRouter(
      initialLocation: '/store/product/test-course-product',
      routes: [
        GoRoute(
          path: '/store/product/:slug',
          builder: (context, state) => child,
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => Text(
            'LOGIN:${state.uri.queryParameters['redirect'] ?? ''}',
          ),
        ),
        GoRoute(
          path: '/study',
          builder: (context, state) => const SizedBox(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const SizedBox(),
        ),
      ],
    );

    return ProviderScope(
      overrides: overrides,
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

  late _MockUrlLauncherPlatform mockUrlLauncher;
  late UrlLauncherPlatform originalUrlLauncher;

  setUp(() {
    originalUrlLauncher = UrlLauncherPlatform.instance;
    mockUrlLauncher = _MockUrlLauncherPlatform();
    UrlLauncherPlatform.instance = mockUrlLauncher;
  });

  tearDown(() {
    UrlLauncherPlatform.instance = originalUrlLauncher;
  });

  final testProduct = ProductDto(
    id: 524,
    title: 'Test Course Product',
    slug: 'test-course-product',
    price: '300.00',
    courses: const [372],
  );

  group('ProductInstallmentSheet Payment & Store Refresh', () {
    testWidgets('formats due and paid dates without exposing API timestamps', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapRouter(
          ProductInstallmentSheet(product: testProduct, onClose: () {}),
          overrides: [
            storeRepositoryProvider.overrideWithValue(
              FakeStoreRepository(source: const MockDataSource()),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('2-Month Plan'));
      await tester.pumpAndSettle();

      final dueDate = DateTime.parse(_dueTimestamp).toLocal();
      expect(find.text(DateFormatter.formatFullDate(dueDate)), findsOneWidget);
      expect(find.text('Paid on 04 Jan 2027'), findsOneWidget);
      expect(find.text(_dueTimestamp), findsNothing);
      expect(find.text(_invalidDueDate), findsNothing);
    });

    testWidgets(
      'clears store repository cache and refreshes study courses on successful installment payment',
      (tester) async {
        final fakeRepo = FakeStoreRepository(source: const MockDataSource());
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: testProduct,
              onClose: () {},
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('2-Month Plan'), findsOneWidget);
        expect(fakeRepo.clearAllCalled, isFalse);
        expect(fakeCourseRepo.refreshCoursesCalls, 0);

        // Tap on the plan to view plan details
        await tester.tap(find.text('2-Month Plan'));
        await tester.pumpAndSettle();

        // Find and tap Pay Amount Now button
        final payNowButton = find.byType(AppButton);
        expect(payNowButton, findsOneWidget);

        await tester.tap(payNowButton);
        await tester.pumpAndSettle();

        // Find Start Learning on PaymentProcessingScreen and tap it
        final startLearningButton = find.text('Start Learning');
        expect(startLearningButton, findsOneWidget);

        await tester.tap(startLearningButton);
        await tester.pumpAndSettle();

        // Verify payment processing completed and triggered both store cache clear and study course sync
        expect(fakeRepo.clearAllCalled, isTrue);
        expect(fakeCourseRepo.refreshCoursesCalls, 1);
      },
    );

    testWidgets(
      'guest tapping Pay closes sheet and redirects to /login',
      (tester) async {
        var closed = false;
        final fakeRepo = FakeStoreRepository(source: const MockDataSource());

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: testProduct,
              onClose: () => closed = true,
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(false),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );

        await tester.pumpAndSettle();

        await tester.tap(find.text('2-Month Plan'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();

        expect(closed, isTrue);
        expect(
          find.text('LOGIN:/store/product/test-course-product'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'ignores PENDING (status "1", 0 paid) userInstallmentPlans and shows plan list',
      (tester) async {
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          userInstallmentPlans: const [
            UserInstallmentPlanDto(
              id: 9,
              installmentPlanId: 1,
              paidInstallmentCount: 0,
              nextDueAmount: '150.00',
              status: '1',
            ),
          ],
        );

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: testProduct,
              onClose: () {},
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('2-Month Plan'), findsOneWidget);
        expect(find.text('Ongoing Installment'), findsNothing);
      },
    );

    testWidgets(
      'shows Ongoing Installment when userInstallmentPlans has PARTIALLY_PAID plan',
      (tester) async {
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          userInstallmentPlans: const [
            UserInstallmentPlanDto(
              id: 9,
              installmentPlanId: 1,
              paidInstallmentCount: 1,
              nextDueAmount: '150.00',
              status: '4',
            ),
          ],
        );

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: testProduct,
              onClose: () {},
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Ongoing Installment'), findsOneWidget);
        expect(
          find.text('Pay Next Installment (#2) • ₹150.00'),
          findsOneWidget,
        );
        expect(find.text('2-Month Plan'), findsNothing);
      },
    );

    testWidgets(
      'launches external paymentLink on Android for installment plan without creating order',
      (tester) async {
        const whatsappUrl =
            'https://wa.me/918982068851?text=Hello%20I%20want%20to%20buy';
        const linkProduct = ProductDto(
          id: 525,
          title: 'Delhi IAS Installment Course',
          slug: 'delhi-ias-installment',
          price: '1000.00',
          courses: [372],
          paymentLink: whatsappUrl,
        );
        var closed = false;
        final fakeRepo = FakeStoreRepository(source: const MockDataSource());

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: linkProduct,
              onClose: () => closed = true,
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              externalPaymentLinkSupportedProvider.overrideWithValue(true),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('2-Month Plan'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();

        expect(mockUrlLauncher.launchedUrls, [whatsappUrl]);
        expect(fakeRepo.createAndConfirmOrderCalls, 0);
        expect(closed, isTrue);
        expect(find.text('Start Learning'), findsNothing);
      },
    );

    testWidgets(
      'launches external paymentLink on Android for ongoing installment without creating order',
      (tester) async {
        const whatsappUrl = 'https://wa.me/918982068851';
        const linkProduct = ProductDto(
          id: 526,
          title: 'Delhi IAS Ongoing Installment',
          slug: 'delhi-ias-ongoing',
          price: '1000.00',
          courses: [372],
          paymentLink: whatsappUrl,
        );
        var closed = false;
        final fakeRepo = FakeStoreRepository(
          source: const MockDataSource(),
          userInstallmentPlans: const [
            UserInstallmentPlanDto(
              id: 9,
              installmentPlanId: 1,
              paidInstallmentCount: 1,
              nextDueAmount: '500.00',
              status: '4',
            ),
          ],
        );

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: linkProduct,
              onClose: () => closed = true,
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              externalPaymentLinkSupportedProvider.overrideWithValue(true),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton));
        await tester.pumpAndSettle();

        expect(mockUrlLauncher.launchedUrls, [whatsappUrl]);
        expect(fakeRepo.createAndConfirmOrderCalls, 0);
        expect(closed, isTrue);
      },
    );

    testWidgets(
      'skips external paymentLink on iOS and proceeds with installment checkout',
      (tester) async {
        const linkProduct = ProductDto(
          id: 527,
          title: 'Delhi IAS iOS Installment',
          slug: 'delhi-ias-ios',
          price: '300.00',
          courses: [372],
          paymentLink: 'https://wa.me/918982068851',
        );
        final fakeRepo = FakeStoreRepository(source: const MockDataSource());
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(product: linkProduct, onClose: () {}),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              externalPaymentLinkSupportedProvider.overrideWithValue(false),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('2-Month Plan'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();

        expect(mockUrlLauncher.launchedUrls, isEmpty);
        expect(fakeRepo.createAndConfirmOrderCalls, 1);
        expect(find.text('Start Learning'), findsOneWidget);
      },
    );

    testWidgets(
      'falls back to installment checkout when external paymentLink fails to launch',
      (tester) async {
        mockUrlLauncher.launchUrlResult = false;
        const linkProduct = ProductDto(
          id: 528,
          title: 'Delhi IAS Fallback Installment',
          slug: 'delhi-ias-fallback',
          price: '300.00',
          courses: [372],
          paymentLink: 'https://wa.me/918982068851',
        );
        var closed = false;
        final fakeRepo = FakeStoreRepository(source: const MockDataSource());
        final fakeCourseRepo = FakeCourseRepository();

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: linkProduct,
              onClose: () => closed = true,
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              externalPaymentLinkSupportedProvider.overrideWithValue(true),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              courseRepositoryProvider
                  .overrideWith((ref) async => fakeCourseRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('2-Month Plan'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton).last);
        await tester.pumpAndSettle();

        expect(mockUrlLauncher.launchedUrls, ['https://wa.me/918982068851']);
        expect(closed, isFalse);
        expect(fakeRepo.createAndConfirmOrderCalls, 1);
        expect(find.text('Start Learning'), findsOneWidget);
      },
    );

    testWidgets(
      'captures launch error to Sentry safely if sheet disposes mid-flight',
      (tester) async {
        final completer = Completer<bool>();
        mockUrlLauncher.pendingLaunch = completer;
        const linkProduct = ProductDto(
          id: 529,
          title: 'Delhi IAS Disposed During Launch',
          slug: 'delhi-ias-disposed',
          price: '300.00',
          courses: [372],
          paymentLink: 'https://wa.me/918982068851',
        );
        var closed = false;
        final fakeRepo = FakeStoreRepository(source: const MockDataSource());
        final mockSentry = MockSentryService();

        await tester.pumpWidget(
          wrapRouter(
            ProductInstallmentSheet(
              product: linkProduct,
              onClose: () => closed = true,
            ),
            overrides: [
              isAuthenticatedProvider.overrideWithValue(true),
              externalPaymentLinkSupportedProvider.overrideWithValue(true),
              sentryServiceProvider.overrideWithValue(mockSentry),
              storeRepositoryProvider.overrideWithValue(fakeRepo),
              dataSourceProvider.overrideWithValue(const MockDataSource()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('2-Month Plan'));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(AppButton).last);
        await tester.pump();

        // Dispose the sheet while launchUrl is still in flight.
        await tester.pumpWidget(const SizedBox());
        completer.completeError(Exception('intent failed'));
        await tester.pumpAndSettle();

        expect(mockSentry.capturedExceptions, hasLength(1));
        expect(fakeRepo.createAndConfirmOrderCalls, 0);
        expect(closed, isFalse);
        expect(tester.takeException(), isNull);
      },
    );
  });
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
