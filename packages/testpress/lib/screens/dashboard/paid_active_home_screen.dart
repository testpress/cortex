import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart' as dto;
import 'package:courses/courses.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'widgets/dashboard_header_widget.dart';
import 'widgets/greeting_section_widget.dart';
import 'widgets/top_carousel_section_widget.dart';
import 'widgets/dashboard_live_section_card.dart';
import 'widgets/today_schedule_section_widget.dart';
import 'widgets/lesson_cards_section_wrapper.dart';
import 'widgets/announcements_section_widget.dart';
import 'widgets/top_learners_section_widget.dart';
import 'widgets/quick_access_section_widget.dart';
import 'widgets/quick_links_section_widget.dart';
// import 'widgets/study_momentum_section_widget.dart';

class PaidActiveHomeScreen extends ConsumerWidget {
  const PaidActiveHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);

    return SkeletonizerConfig(
      data: SkeletonizerConfigData(
        effect: ShimmerEffect(
          baseColor: design.colors.skeleton,
          highlightColor: design.colors.onSkeleton,
          duration: MotionPreferences.duration(
            context,
            const Duration(milliseconds: 800),
          ),
        ),
        ignoreContainers: false,
      ),
      child: ColoredBox(
        color: design.colors.canvas,
        child: const _HomeLayout(),
      ),
    );
  }
}

class _HomeLayout extends ConsumerStatefulWidget {
  const _HomeLayout();

  @override
  ConsumerState<_HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends ConsumerState<_HomeLayout> {
  GoRouter? _router;
  late final AppLifecycleListener _lifecycleListener;
  bool _wasVisible = false;

  // Checking the top route also detects returns from screens pushed over Home.
  bool get _isVisible {
    final route = _router?.routerDelegate.currentConfiguration.lastOrNull;
    return route?.route.name == AppRouteNames.home &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onStateChange: (_) => _onVisibilityChanged(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.maybeOf(context);
    if (identical(router, _router)) return;

    _router?.routerDelegate.removeListener(_onVisibilityChanged);
    _router = router;
    // The providers already fetch when Home first builds.
    _wasVisible = _isVisible;
    _router?.routerDelegate.addListener(_onVisibilityChanged);
  }

  void _onVisibilityChanged() {
    final isVisible = _isVisible;
    final becameVisible = isVisible && !_wasVisible;
    _wasVisible = isVisible;
    if (becameVisible) {
      scheduleMicrotask(() {
        if (mounted && _isVisible) unawaited(_refresh());
      });
    }
  }

  Future<void> _refresh() async {
    if (!ref.read(dashboardLiveClassProvider).isLoading) {
      unawaited(
        ref.refresh(dashboardLiveClassProvider.future).catchError((
          Object error,
        ) {
          debugPrint('Failed to refresh the Home live class: $error');
          return null;
        }),
      );
    }

    final dashboard = ref.read(dashboardBootstrapProvider).isLoading
        ? ref.read(dashboardBootstrapProvider.future)
        : ref.refresh(dashboardBootstrapProvider.future);
    await dashboard.catchError((Object error) {
      debugPrint('Failed to refresh the Home dashboard: $error');
    });
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_onVisibilityChanged);
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        return Column(
          children: [
            DashboardHeaderWidget(isLandscape: isLandscape),
            Expanded(
              child: AppRefreshIndicator(
                semanticsLabel: L10n.of(context).pullToRefresh,
                onRefresh: _refresh,
                child: AppScroll(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.only(
                    top: design.spacing.md,
                    bottom:
                        design.spacing.md +
                        MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    const GreetingSectionWidget(),
                    const TopCarouselSectionWidget(),
                    const DashboardLiveSectionCard(),
                    if (dto.AppConfig.showTodaySchedule)
                      const TodayScheduleSectionWidget(),
                    const LessonCardsSectionWrapper(),
                    if (dto.AppConfig.showPopularCoursesSection)
                      _DashboardProductsSection(
                        title: L10n.of(context).dashboardPopularCoursesTitle,
                        productsProvider: popularProductsProvider,
                      ),
                    if (dto.AppConfig.showRecentlyAddedSection)
                      _DashboardProductsSection(
                        title: L10n.of(context).dashboardRecentlyAddedTitle,
                        productsProvider: recentlyAddedProductsProvider,
                      ),
                    const AnnouncementsSectionWidget(),
                    //  Backend doesn't have the support for this and can be enabled once the backend provides the support
                    // const StudyMomentumSectionWidget(),
                    const TopLearnersSectionWidget(),
                    if (dto.AppConfig.showQuickAccess)
                      const QuickAccessSectionWidget(),
                    if (dto.AppConfig.showQuickLinks)
                      const QuickLinksSectionWidget(),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DashboardProductsSection extends ConsumerWidget {
  const _DashboardProductsSection({
    required this.title,
    required this.productsProvider,
  });

  final String title;
  final AutoDisposeStreamProvider<List<dto.ProductDto>> productsProvider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final isInitialLoading = ref.watch(isDashboardInitialLoadingProvider);
    final products = productsAsync.valueOrNull ?? const <dto.ProductDto>[];

    if (products.isEmpty && !isInitialLoading) {
      return const SizedBox.shrink();
    }

    final design = Design.of(context);
    final l10n = L10n.of(context);
    final storeEnabled =
        ref.watch(dto.instituteSettingsProvider)?.storeEnabled ?? false;

    final isSkeleton = products.isEmpty && isInitialLoading;
    final displayItems = products.isNotEmpty
        ? products
        : List.generate(
            3,
            (i) => dto.ProductDto(
              id: i,
              title: 'Loading Course Title',
              slug: '',
              descriptionHtml: '',
              shortDescription: '',
              price: '999.00',
              courses: const [],
            ),
          );

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = math.max(
          0.0,
          (constraints.maxWidth * 0.45) - design.spacing.md,
        );
        return Padding(
          padding: EdgeInsets.only(bottom: design.spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: design.spacing.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppSemantics.header(
                      label: title,
                      child: AppText.title(title),
                    ),
                    if (storeEnabled && !isSkeleton)
                      AppSemantics.button(
                        label: l10n.viewAllAction,
                        onTap: () => context.go('/store'),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => context.go('/store'),
                          child: AppText.labelSmall(
                            l10n.viewAllAction,
                            color: design.colors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: design.spacing.sm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < displayItems.length; i++) ...[
                      if (i > 0) SizedBox(width: design.spacing.md),
                      SizedBox(
                        width: cardWidth,
                        child: ExcludeSemantics(
                          excluding: isSkeleton,
                          child: ProductCard(
                            product: displayItems[i],
                            isSkeleton: isSkeleton,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
