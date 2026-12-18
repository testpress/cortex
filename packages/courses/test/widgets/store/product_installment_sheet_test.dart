import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/widgets/store/product_installment_sheet.dart';
import 'package:courses/providers/store_providers.dart';
import 'package:courses/providers/course_list_provider.dart';
import 'package:courses/repositories/store_repository.dart';
import 'package:courses/repositories/course_repository.dart';

const _dueTimestamp = '2026-12-05T14:07:38.953008Z';
const _invalidDueDate = '2027-01-04Tinvalid';

class MockSentryService extends SentryService {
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

class FakeStoreRepository extends StoreRepository {
  FakeStoreRepository({
    required super.source,
    this.userInstallmentPlans = const [],
  }) : super(sentryService: MockSentryService());

  final List<UserInstallmentPlanDto> userInstallmentPlans;
  bool clearAllCalled = false;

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
  }) async {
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
  });
}
