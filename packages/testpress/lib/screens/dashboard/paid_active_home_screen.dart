import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart' as dto;
import 'package:courses/courses.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../navigation/app_route_visibility.dart';
import '../../navigation/bootstrap_provider.dart';
import '../../widgets/christmas_decorations.dart';
import '../../widgets/festive_ambient_overlay.dart';
import '../../widgets/festive_occasion_meta.dart';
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

final homeAutomaticRefreshIntervalProvider = Provider<Duration>(
  (ref) => const Duration(seconds: 2),
);

class PaidActiveHomeScreen extends ConsumerWidget {
  const PaidActiveHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final occasion = ref.watch(activeFestiveOccasionProvider);
    final isChristmas = occasion == 'christmas';
    final isAuthenticated =
        ref.watch(bootstrapProvider) == BootstrapState.authenticated;
    final appearance = occasion != null && isAuthenticated
        ? appRouteAppearance(context, ref)
        : null;
    final showFestiveAmbient = appearance != null && occasion != null;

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
        child: Stack(
          children: [
            _HomeLayout(christmasAppearance: isChristmas ? appearance : null),
            if (showFestiveAmbient)
              Positioned.fill(
                child: isChristmas
                    ? DashboardSnow(key: ValueKey(appearance))
                    : FestiveAmbientOverlay(
                        key: ValueKey((occasion, appearance)),
                        occasion: occasion,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeLayout extends ConsumerStatefulWidget {
  const _HomeLayout({this.christmasAppearance});

  final Object? christmasAppearance;

  @override
  ConsumerState<_HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends ConsumerState<_HomeLayout> {
  Timer? _automaticRefreshCooldown;
  bool _refreshPending = false;

  void _onVisibilityChanged(bool isVisible) {
    if (!isVisible || _automaticRefreshCooldown != null) {
      _refreshPending = isVisible;
      return;
    }
    _startAutomaticRefresh();
  }

  void _startAutomaticRefresh() {
    final interval = ref.read(homeAutomaticRefreshIntervalProvider);
    _automaticRefreshCooldown = Timer(interval, () {
      _automaticRefreshCooldown = null;
      if (_refreshPending) _startAutomaticRefresh();
    });
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    _refreshPending = false;
    if (dto.AppConfig.enableLiveClasses &&
        !ref.read(dashboardLiveClassProvider).isLoading) {
      ref.refresh(dashboardLiveClassProvider.future).ignore();
    }

    final dashboard = ref.read(dashboardBootstrapProvider).isLoading
        ? ref.read(dashboardBootstrapProvider.future)
        : ref.refresh(dashboardBootstrapProvider.future);
    await dashboard.catchError((Object _) {});
  }

  @override
  void dispose() {
    _automaticRefreshCooldown?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    listenForAppRouteVisibility(context, ref, _onVisibilityChanged);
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
                    GreetingSectionWidget(
                      christmasAppearance: widget.christmasAppearance,
                    ),
                    TopCarouselSectionWidget(
                      showChristmasSnow: widget.christmasAppearance != null,
                    ),
                    if (dto.AppConfig.enableLiveClasses)
                      const DashboardLiveSectionCard(),
                    if (dto.AppConfig.showTodaySchedule)
                      const TodayScheduleSectionWidget(),
                    const LessonCardsSectionWrapper(),
                    if (dto.AppConfig.showPopularCoursesSection)
                      DashboardProductsSection(
                        title: L10n.of(context).dashboardPopularCoursesTitle,
                        productsProvider: popularProductsProvider,
                      ),
                    if (dto.AppConfig.showRecentlyAddedSection)
                      DashboardProductsSection(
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

class DashboardProductsSection extends ConsumerWidget {
  const DashboardProductsSection({
    super.key,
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
    final isIos = ref.watch(isAppleIapPlatformProvider);
    final catalog = isIos
        ? ref.watch(appleIapCatalogProvider)
        : const <String, ProductDetails>{};
    if (isIos && products.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(appleIapCatalogProvider.notifier).loadForProducts(products);
      });
    }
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
                Expanded(
                  child: AppSemantics.header(
                    label: title,
                    child: AppText.title(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (storeEnabled && !isSkeleton) ...[
                  SizedBox(width: design.spacing.sm),
                  AppSemantics.button(
                    label: l10n.viewAllAction,
                    onTap: () => context.go('/store'),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.go('/store'),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          widthFactor: 1.0,
                          child: AppText.labelSmall(
                            l10n.viewAllAction,
                            color: design.colors.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(height: design.spacing.sm),
          ResponsiveHomeRow(
            tabletBuilder: (context, constraints) => HorizontalThreeTileRow(
              itemCount: displayItems.length,
              semanticsLabel: title,
              heightBuilder: (context, tileWidth) =>
                  _calculateProductCardHeight(context, design, tileWidth),
              itemBuilder: (context, index, tileWidth, cardHeight) {
                return _buildProductItem(
                  ref,
                  displayItems[index],
                  index: index,
                  isSkeleton: isSkeleton,
                  compact: true,
                  isIos: isIos,
                  catalog: catalog,
                );
              },
            ),
            phoneBuilder: (context, constraints) {
              final cardWidth = math.max(
                ThreeTileRowMetrics.phoneMinProductCardWidth,
                (constraints.maxWidth *
                        ThreeTileRowMetrics.phoneCarouselViewportFraction) -
                    design.spacing.md,
              );
              return AppSemantics.scrollableList(
                itemCount: displayItems.length,
                label: title,
                child: SingleChildScrollView(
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
                          child: _buildProductItem(
                            ref,
                            displayItems[i],
                            index: i,
                            isSkeleton: isSkeleton,
                            compact: false,
                            isIos: isIos,
                            catalog: catalog,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(
    WidgetRef ref,
    dto.ProductDto item, {
    required int index,
    required bool isSkeleton,
    required bool compact,
    required bool isIos,
    required Map<String, ProductDetails> catalog,
  }) {
    final appleId = item.defaultAppleProductId;
    return KeyedSubtree(
      key: ValueKey('product_${item.id}_$index'),
      child: ExcludeSemantics(
        excluding: isSkeleton,
        child: ProductCard(
          product: item,
          isSkeleton: isSkeleton,
          compact: compact,
          isIosOverride: isIos,
          localizedPriceOverride: appleId != null
              ? catalog[appleId]?.price
              : null,
          isPriceLoading:
              isIos &&
              item.appleIapEnabled &&
              !item.isFree &&
              appleId != null &&
              catalog[appleId] == null &&
              ref.read(appleIapCatalogProvider.notifier).isPendingFor(appleId),
        ),
      ),
    );
  }

  double _calculateProductCardHeight(
    BuildContext context,
    DesignConfig design,
    double tileWidth,
  ) {
    final textScaler = MediaQuery.textScalerOf(context);
    final titleHeight =
        ThreeTileRowMetrics.scaledLineHeight(
          textScaler,
          design.typography.cardTitle,
          defaultSize: 14.0,
          defaultHeight: 1.2,
        ) *
        2;
    // Card vertical padding (8*2) + title/price gap (4) + price box (24) + border buffer (6).
    final fixedChromeHeight =
        (design.spacing.sm * 2) + design.spacing.xs + design.spacing.lg + 6.0;
    final imageHeight = tileWidth / (16 / 9);
    return imageHeight + fixedChromeHeight + titleHeight;
  }
}
