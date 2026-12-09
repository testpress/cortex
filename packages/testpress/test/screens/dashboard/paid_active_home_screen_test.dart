import 'dart:async';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:courses/courses.dart';
import 'package:testpress/screens/dashboard/paid_active_home_screen.dart';

void main() {
  Widget wrap(Widget child, {List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: overrides,
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return Localizations(
                locale: locale,
                delegates: LocalizationProvider.delegates,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: child,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  group('PaidActiveHomeScreen Layout', () {
    testWidgets(
      'renders successfully without empty gaps when banners and schedules are empty',
      (tester) async {
        final overrides = [
          dashboardBootstrapProvider.overrideWith((ref) => null),
          heroBannersProvider.overrideWith(
            (ref) => Stream.value(<DashboardBannerDto>[]),
          ),
          todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
          pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
          upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
        ];

        await tester.pumpWidget(
          wrap(const PaidActiveHomeScreen(), overrides: overrides),
        );
        await tester.pump(); // Render first frame
        await tester.pump(
          const Duration(milliseconds: 100),
        ); // Advance animations slightly

        // Verify the home screen rendered
        expect(find.byType(PaidActiveHomeScreen), findsOneWidget);

        // TopCarousel should not be rendering the Carousel widget since it's empty
        expect(find.byType(HeroBannerCarousel), findsNothing);
      },
    );

    testWidgets('renders successfully with banners present', (tester) async {
      final overrides = [
        dashboardBootstrapProvider.overrideWith((ref) => null),
        heroBannersProvider.overrideWith(
          (ref) => Stream.value([
            const DashboardBannerDto(
              id: '1',
              imageUrl: 'https://test.com/banner.png',
              title: 'Test Banner',
              link: '#',
            ),
          ]),
        ),
        todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
        pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
        upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
      ];

      await tester.pumpWidget(
        wrap(const PaidActiveHomeScreen(), overrides: overrides),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // TopCarousel should render the Carousel widget since it has banners
      expect(find.byType(HeroBannerCarousel), findsOneWidget);
    });

    testWidgets('shows skeleton during initial bootstrap load', (tester) async {
      final overrides = [
        dashboardBootstrapProvider.overrideWith(
          (ref) => Completer<void>().future,
        ),
        heroBannersProvider.overrideWith(
          (ref) => Stream.value(<DashboardBannerDto>[]),
        ),
        todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
        pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
        upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
      ];

      await tester.pumpWidget(
        wrap(const PaidActiveHomeScreen(), overrides: overrides),
      );
      await tester.pump();

      // On initial fetch (!hasValue), TopCarousel shows HeroBannerCarousel skeleton
      expect(find.byType(HeroBannerCarousel), findsOneWidget);
    });

    testWidgets(
      'does not show banner skeleton when bootstrap has completed and banners are empty',
      (tester) async {
        final overrides = [
          // Completed bootstrap (hasValue == true)
          dashboardBootstrapProvider.overrideWith((ref) => null),
          heroBannersProvider.overrideWith(
            (ref) => Stream.value(<DashboardBannerDto>[]),
          ),
          todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
          pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
          upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
        ];

        await tester.pumpWidget(
          wrap(const PaidActiveHomeScreen(), overrides: overrides),
        );
        await tester.pump();

        // Empty banners after bootstrap completion should cleanly hide carousel
        expect(find.byType(HeroBannerCarousel), findsNothing);
      },
    );

    testWidgets(
      'does not show banner skeleton on app reopen when lessons are cached even if bootstrap is running',
      (tester) async {
        final overrides = [
          // Uncompleted bootstrap (running in background on reopen)
          dashboardBootstrapProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
          heroBannersProvider.overrideWith(
            (ref) => Stream.value(<DashboardBannerDto>[]),
          ),
          resumeLearningFeedProvider.overrideWith(
            (ref) => Stream.value([
              const DashboardContentDto(
                id: '1',
                title: 'Current Electricity',
                contentType: DashboardContentType.video,
              ),
            ]),
          ),
          todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
          pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
          upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
        ];

        await tester.pumpWidget(
          wrap(const PaidActiveHomeScreen(), overrides: overrides),
        );
        await tester.pump();

        // TopCarousel should not show HeroBannerCarousel skeleton because cache is already present
        expect(find.byType(HeroBannerCarousel), findsNothing);
      },
    );

    testWidgets(
      'does not show top learners skeleton on app reopen when lessons are cached even if bootstrap is running',
      (tester) async {
        final overrides = [
          instituteSettingsProvider.overrideWith(
            (ref) =>
                InstituteSettings.fromJson(const {'leaderboard_enabled': true}),
          ),
          dashboardBootstrapProvider.overrideWith(
            (ref) => Completer<void>().future,
          ),
          heroBannersProvider.overrideWith(
            (ref) => Stream.value(<DashboardBannerDto>[]),
          ),
          learnersProvider(
            timeline: LeaderboardTimeline.allTime,
            limit: 10,
          ).overrideWith((ref) => Stream.value(<LearnerDto>[])),
          resumeLearningFeedProvider.overrideWith(
            (ref) => Stream.value([
              const DashboardContentDto(
                id: '1',
                title: 'Current Electricity',
                contentType: DashboardContentType.video,
              ),
            ]),
          ),
          todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
          pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
          upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
        ];

        await tester.pumpWidget(
          wrap(const PaidActiveHomeScreen(), overrides: overrides),
        );
        await tester.pump();

        // TopLearnersSection should not show skeleton because dashboard has cached data
        expect(find.byType(TopLearnersSection), findsNothing);
      },
    );

    testWidgets(
      'collapses skeletons and does not stay stuck when bootstrap fails on cold start',
      (tester) async {
        final overrides = [
          // Failed bootstrap (AsyncError)
          dashboardBootstrapProvider.overrideWith(
            (ref) => Future<void>.error(Exception('Network failure')),
          ),
          heroBannersProvider.overrideWith(
            (ref) => Stream.value(<DashboardBannerDto>[]),
          ),
          todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
          pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
          upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
        ];

        await tester.pumpWidget(
          wrap(const PaidActiveHomeScreen(), overrides: overrides),
        );
        await tester.pump();

        // On error completion (isLoading == false), skeleton collapses to SizedBox.shrink()
        expect(find.byType(HeroBannerCarousel), findsNothing);
      },
    );

    testWidgets(
      'pull-to-refresh triggers refresh of dashboardLiveClassProvider',
      (tester) async {
        var liveClassCallCount = 0;
        final overrides = [
          dashboardBootstrapProvider.overrideWith((ref) => null),
          heroBannersProvider.overrideWith(
            (ref) => Stream.value(<DashboardBannerDto>[]),
          ),
          todayClassesProvider.overrideWith((ref) => <LiveClassDto>[]),
          pendingAssignmentsProvider.overrideWith((ref) => <AssignmentDto>[]),
          upcomingTestsProvider.overrideWith((ref) => <ScheduledTest>[]),
          dashboardLiveClassProvider.overrideWith((ref) async {
            liveClassCallCount++;
            return null;
          }),
        ];

        await tester.pumpWidget(
          wrap(const PaidActiveHomeScreen(), overrides: overrides),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final initialCount = liveClassCallCount;

        // Trigger refresh via the SingleChildScrollView inside AppRefreshIndicator
        await tester.fling(
          find.byType(SingleChildScrollView),
          const Offset(0.0, 300.0),
          1000.0,
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(liveClassCallCount, greaterThan(initialCount));
      },
    );
  });

  testWidgets('keeps the live card visible when a Home refresh fails', (
    tester,
  ) async {
    var refreshFails = false;
    const liveClass = LiveClassDto(
      id: '1',
      title: 'Physics revision',
      status: LiveClassStatus.upcoming,
    );

    await tester.pumpWidget(
      wrap(
        const PaidActiveHomeScreen(),
        overrides: [
          dashboardBootstrapProvider.overrideWith((ref) async {
            if (refreshFails) throw StateError('Dashboard unavailable');
          }),
          dashboardLiveClassProvider.overrideWith((ref) async {
            if (refreshFails) throw StateError('Live class unavailable');
            return liveClass;
          }),
          heroBannersProvider.overrideWith((ref) => Stream.value([])),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(liveClass.title), findsOneWidget);

    refreshFails = true;
    await tester
        .widget<AppRefreshIndicator>(find.byType(AppRefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect(find.text(liveClass.title), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('refreshes dashboard data when Home becomes visible again', (
    tester,
  ) async {
    const refreshInterval = Duration(seconds: 3);
    final pendingRefresh = Completer<void>();
    var dashboardCalls = 0;
    var liveClassCalls = 0;
    late StatefulNavigationShell navigationShell;
    final router = GoRouter(
      initialLocation: '/dashboard/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => navigationShell = shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/dashboard',
                  builder: (_, _) => const Text('Dashboard parent'),
                  routes: [
                    GoRoute(
                      path: 'home',
                      builder: (_, _) => const PaidActiveHomeScreen(),
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(path: '/study', builder: (_, _) => const Text('Study')),
              ],
            ),
          ],
        ),
        GoRoute(path: '/class', builder: (_, _) => const Text('Class')),
      ],
    );
    addTearDown(router.dispose);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    void backgroundAndResume() {
      const transitions = [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ];
      transitions.forEach(tester.binding.handleAppLifecycleStateChanged);
    }

    await tester.pumpWidget(
      wrap(
        Router.withConfig(config: router),
        overrides: [
          homeAutomaticRefreshIntervalProvider.overrideWithValue(
            refreshInterval,
          ),
          dashboardBootstrapProvider.overrideWith((ref) async {
            if (++dashboardCalls == 2) await pendingRefresh.future;
          }),
          dashboardLiveClassProvider.overrideWith((ref) async {
            if (++liveClassCalls == 2) await pendingRefresh.future;
            return null;
          }),
          heroBannersProvider.overrideWith((ref) => Stream.value([])),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (1, 1));

    navigationShell.goBranch(1);
    await tester.pumpAndSettle();
    backgroundAndResume();
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (1, 1));

    navigationShell.goBranch(0);
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (2, 2));
    expect(find.byType(HeroBannerCarousel), findsNothing);

    await tester.pump(refreshInterval);
    backgroundAndResume();
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (2, 2));
    pendingRefresh.complete();
    await tester.pumpAndSettle();

    navigationShell.goBranch(1);
    await tester.pumpAndSettle();
    navigationShell.goBranch(0);
    await tester.pumpAndSettle();
    backgroundAndResume();
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (2, 2));

    await tester.pump(refreshInterval);
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (3, 3));

    backgroundAndResume();
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (3, 3));
    await tester
        .widget<AppRefreshIndicator>(find.byType(AppRefreshIndicator))
        .onRefresh();
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (4, 4));

    await tester.pump(refreshInterval);
    navigationShell.goBranch(0);
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/class'));
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (4, 4));

    router.pop();
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (5, 5));

    backgroundAndResume();
    await tester.pumpAndSettle();
    navigationShell.goBranch(1);
    await tester.pumpAndSettle();
    await tester.pump(refreshInterval);
    expect((dashboardCalls, liveClassCalls), (5, 5));

    navigationShell.goBranch(0);
    await tester.pumpAndSettle();
    expect((dashboardCalls, liveClassCalls), (6, 6));

    // Unmount Home to dispose its visibility listeners and refresh timer.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
