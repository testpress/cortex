import 'package:skeletonizer/skeletonizer.dart';
import 'package:flutter/widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:core/core.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.isSkeleton = false,
    this.compact = false,
    this.isIosOverride,
    this.localizedPriceOverride,
    this.isPriceLoading = false,
  });

  final ProductDto product;
  final bool isSkeleton;
  final bool compact;
  final bool? isIosOverride;
  final String? localizedPriceOverride;
  final bool isPriceLoading;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final isIos = isIosOverride ?? false;
    final applePrice = isIos
        ? (localizedPriceOverride ??
            (product.appleIapEnabled
                ? product.defaultAppleFormattedPrice
                : null))
        : null;
    final showPriceSkeleton =
        !isSkeleton && !product.isFree && applePrice == null && isPriceLoading;
    final isInteractive = !isSkeleton && product.slug.isNotEmpty;
    final handleTap = isInteractive
        ? () => context.push('/store/product/${product.slug}', extra: product)
        : null;

    return AppSemantics.button(
      label: product.title,
      enabled: isInteractive,
      onTap: handleTap,
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: handleTap,
        child: Skeletonizer(
          enabled: isSkeleton,
          ignoreContainers: true,
          effect: ShimmerEffect(
            baseColor: design.colors.skeleton,
            highlightColor: design.colors.onSkeleton,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cover image
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: design.radius.card.topLeft,
                    topRight: design.radius.card.topRight,
                  ),
                  child: product.thumbnailUrl != null &&
                          product.thumbnailUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.thumbnailUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const _ImagePlaceholder(),
                          errorWidget: (context, url, error) =>
                              const _ImagePlaceholder(),
                        )
                      : const _ImagePlaceholder(),
                ),
              ),

              // Title & price
              Padding(
                padding: EdgeInsets.all(
                  compact ? design.spacing.sm : design.spacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.cardTitle(
                      product.title,
                      maxLines: compact ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: design.spacing.xs),
                    SizedBox(
                      height: design.spacing.lg,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            if (showPriceSkeleton)
                              Skeletonizer(
                                enabled: true,
                                ignoreContainers: true,
                                effect: ShimmerEffect(
                                  baseColor: design.colors.skeleton,
                                  highlightColor: design.colors.onSkeleton,
                                ),
                                child: AppText.title(
                                  '₹${product.price}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            else
                              AppText.title(
                                product.isFree
                                    ? L10n.of(context).free
                                    : (applePrice ?? '₹${product.price}'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                            if (!product.isFree &&
                                !showPriceSkeleton &&
                                applePrice == null &&
                                product.strikeThroughPrice != null &&
                                product.strikeThroughPrice!.isNotEmpty) ...[
                              SizedBox(width: design.spacing.xs),
                              AppText.sm(
                                '₹${product.strikeThroughPrice}',
                                style: TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: design.colors.textSecondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return Container(
      color: design.colors.surfaceVariant,
      child: Center(
        child: Icon(
          LucideIcons.image,
          color: design.colors.textSecondary,
        ),
      ),
    );
  }
}
