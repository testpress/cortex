import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import '../../../navigation/app_router.dart';
import '../../../navigation/deep_link_handler.dart';
import '../../../navigation/url_dispatcher.dart';
import 'dashboard_card_snow.dart';
import 'festive_decorate_card.dart';

class TopCarouselSectionWidget extends ConsumerWidget {
  const TopCarouselSectionWidget({super.key, this.showChristmasSnow = false});

  final bool showChristmasSnow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final heroBanners = ref.watch(heroBannersProvider);
    final showHeroSkeleton = ref.watch(isDashboardInitialLoadingProvider);
    final banners = heroBanners.valueOrNull ?? [];

    if (banners.isEmpty && !showHeroSkeleton) {
      return const SizedBox.shrink();
    }

    final snowOnBanner = showChristmasSnow && !showHeroSkeleton;
    return Padding(
      padding: EdgeInsets.only(bottom: design.spacing.md),
      child: FestiveDecorateCard(
        decoration: snowOnBanner
            ? Padding(
                padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
                child: const ChristmasCardSnow(),
              )
            : null,
        child: Padding(
          padding: EdgeInsets.only(
            top: snowOnBanner ? ChristmasCardSnow.topOverhang : 0,
          ),
          child: HeroBannerCarousel(
            banners: showHeroSkeleton
                ? []
                : banners
                      .map(
                        (d) => HeroBanner(
                          id: d.id,
                          imageUrl: d.imageUrl,
                          title: d.title ?? '',
                          link: d.link ?? '#',
                        ),
                      )
                      .toList(),
            isLoading: showHeroSkeleton,
            onBannerTap: (banner) {
              unawaited(_handleBannerTap(ref, banner.link));
            },
          ),
        ),
      ),
    );
  }

  Future<void> _handleBannerTap(WidgetRef ref, String rawUrl) async {
    final settings = ref.read(instituteSettingsProvider);
    final router = ref.read(goRouterProvider);
    final isIos = ref.read(isAppleIapPlatformProvider);
    final appleIapEnabled = settings?.appleIapEnabled ?? false;

    if (isIos && appleIapEnabled) {
      final trimmed = rawUrl.trim();
      final appHost = extractAppHost(settings);
      if (!DeepLinkHandler.isExternalUrl(trimmed, appHost: appHost)) {
        var resolved = DeepLinkHandler.resolve(trimmed, appHost: appHost);
        resolved = DeepLinkHandler.filterRouteByAvailability(
          resolved,
          settings: settings,
        );
        const prefix = '/store/product/';
        if (resolved.startsWith(prefix)) {
          final slug = resolved.substring(prefix.length).split('?').first;
          if (slug.isEmpty) return;
          try {
            final product = await ref
                .read(storeRepositoryProvider)
                .fetchProductDetail(slug);
            if (!product.appleIapEnabled) return;
            unawaited(router.push(resolved, extra: product));
          } catch (_) {
            return;
          }
          return;
        }
      }
    }

    await dispatchAppUrl(
      rawUrl: rawUrl,
      router: router,
      settings: settings,
      logSource: 'TopCarouselSectionWidget',
    );
  }
}
