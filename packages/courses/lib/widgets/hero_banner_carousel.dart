import 'package:flutter/widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:core/core.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'dart:async';

class HeroBanner {
  final String id;
  final String imageUrl;
  final String title;
  final String link;

  const HeroBanner({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.link,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HeroBanner &&
        other.id == id &&
        other.imageUrl == imageUrl &&
        other.title == title &&
        other.link == link;
  }

  @override
  int get hashCode => Object.hash(id, imageUrl, title, link);
}

/// Auto-scrolling image banner carousel for the home dashboard.
class HeroBannerCarousel extends StatefulWidget {
  const HeroBannerCarousel({
    super.key,
    required this.banners,
    this.autoPlayInterval = const Duration(seconds: 4),
    this.isLoading = false,
    this.onBannerTap,
  });

  final List<HeroBanner> banners;
  final Duration autoPlayInterval;
  final bool isLoading;
  final void Function(HeroBanner banner)? onBannerTap;

  @override
  State<HeroBannerCarousel> createState() => _HeroBannerCarouselState();
}

class _HeroBannerCarouselState extends State<HeroBannerCarousel> {
  late final PageController _controller;
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: 0);
    if (widget.banners.length > 1) {
      _startTimer();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(widget.autoPlayInterval, (timer) {
      if (!mounted) return;
      if (!MotionPreferences.shouldAnimate(context)) return;

      if (_currentIndex < widget.banners.length - 1) {
        _currentIndex++;
      } else {
        _currentIndex = 0;
      }
      final design = Design.of(context);
      _controller.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 500),
        curve: MotionPreferences.curve(context, design.motion.easeOut),
      );
    });
  }

  @override
  void didUpdateWidget(HeroBannerCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(widget.banners, oldWidget.banners)) {
      _timer?.cancel();
      if (_currentIndex >= widget.banners.length) {
        _currentIndex = 0;
      }
      if (widget.banners.length > 1) {
        _startTimer();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final isSkeleton = widget.isLoading;

    if (widget.banners.isEmpty && !isSkeleton) {
      return const SizedBox.shrink();
    }

    return Skeletonizer(
      enabled: isSkeleton,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
        child: AspectRatio(
          aspectRatio: 5 / 2,
          child: ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(design.radius.xl)),
            child: isSkeleton
                ? const Bone(
                    width: double.infinity,
                    height: double.infinity,
                  )
                : Stack(
                    children: [
                      Listener(
                        onPointerDown: (_) => _timer?.cancel(),
                        onPointerUp: (_) {
                          if (widget.banners.length > 1) {
                            _timer?.cancel();
                            _startTimer();
                          }
                        },
                        onPointerCancel: (_) {
                          if (widget.banners.length > 1) {
                            _timer?.cancel();
                            _startTimer();
                          }
                        },
                        child: PageView.builder(
                          controller: _controller,
                          physics: const BouncingScrollPhysics(),
                          onPageChanged: (index) {
                            setState(() {
                              _currentIndex = index;
                            });
                          },
                          itemCount: widget.banners.length,
                          itemBuilder: (context, index) {
                            final banner = widget.banners[index];
                            final label = banner.title.isNotEmpty
                                ? banner.title
                                : l10n.heroBannerFallbackTitle(index + 1);
                            final trimmedLink = banner.link.trim();
                            final isActionable = widget.onBannerTap != null &&
                                trimmedLink.isNotEmpty &&
                                trimmedLink != '#';

                            final content = Container(
                              color: design.colors.surfaceVariant,
                              child: banner.imageUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: banner.imageUrl,
                                      fit: BoxFit.contain,
                                      fadeInDuration: Duration.zero,
                                      filterQuality: FilterQuality.high,
                                      memCacheWidth: 800,
                                      alignment: Alignment.topCenter,
                                      placeholder: (context, url) => Container(
                                        color: Color.lerp(
                                          design.colors.primaryContainer,
                                          design.colors.surfaceVariant,
                                          0.5,
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          Container(
                                        color: Color.lerp(
                                          design.colors.primaryContainer,
                                          design.colors.surfaceVariant,
                                          0.5,
                                        ),
                                      ),
                                    )
                                  : Container(
                                      color: Color.lerp(
                                        design.colors.primaryContainer,
                                        design.colors.surfaceVariant,
                                        0.5,
                                      ),
                                    ),
                            );

                            if (isActionable) {
                              return AppSemantics.button(
                                label: label,
                                onTap: () => widget.onBannerTap!(banner),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => widget.onBannerTap!(banner),
                                  child: content,
                                ),
                              );
                            }

                            return AppSemantics.container(
                              label: label,
                              child: content,
                            );
                          },
                        ),
                      ),
                      if (widget.banners.length > 1)
                        Positioned(
                          bottom: design.spacing.sm,
                          left: 0,
                          right: 0,
                          child: AppSemantics.container(
                            label: l10n.heroBannerPageIndicator(
                              _currentIndex + 1,
                              widget.banners.length,
                            ),
                            child: Center(
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: design.spacing.sm,
                                  vertical: design.spacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: design.colors.overlay
                                      .withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(
                                    design.radius.lg,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(widget.banners.length,
                                      (index) {
                                    final isActive = _currentIndex == index;
                                    return AnimatedContainer(
                                      duration: MotionPreferences.duration(
                                        context,
                                        design.motion.normal,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 3),
                                      height: 6,
                                      width: isActive ? 20 : 6,
                                      decoration: BoxDecoration(
                                        color: isActive
                                            ? design.colors.onPrimary
                                            : design.colors.onPrimary
                                                .withValues(alpha: 0.6),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
