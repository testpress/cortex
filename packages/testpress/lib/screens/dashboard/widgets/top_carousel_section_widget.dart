import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import '../../../navigation/app_router.dart';
import '../../../navigation/url_dispatcher.dart';

class TopCarouselSectionWidget extends ConsumerWidget {
  const TopCarouselSectionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final heroBanners = ref.watch(heroBannersProvider);
    final showHeroSkeleton = ref.watch(isDashboardInitialLoadingProvider);
    final banners = heroBanners.valueOrNull ?? [];

    if (banners.isEmpty && !showHeroSkeleton) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(bottom: design.spacing.md),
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
          unawaited(
            dispatchAppUrl(
              rawUrl: banner.link,
              router: ref.read(goRouterProvider),
              settings: ref.read(instituteSettingsProvider),
              logSource: 'TopCarouselSectionWidget',
            ),
          );
        },
      ),
    );
  }
}
