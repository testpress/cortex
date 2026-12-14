import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import '../../providers/store_providers.dart';
import 'product_card.dart';

final _skeletonProducts = List.filled(
  6,
  ProductDto(
    id: 0,
    title: 'Loading product name',
    slug: '',
    price: '9999.00',
    strikeThroughPrice: '12000.00',
    courses: const [],
    image: 'https://example.com/placeholder.jpg',
  ),
);

class ProductList extends ConsumerWidget {
  const ProductList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final productsAsync = ref.watch(storeProductsProvider);
    final isIos = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final catalog = isIos
        ? ref.watch(appleIapCatalogProvider)
        : const <String, ProductDetails>{};

    return productsAsync.when(
      loading: () => _buildGrid(context, _skeletonProducts, isLoading: true),
      error: (err, __) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: AppErrorView(
          error: err,
          onRetry: () => ref.invalidate(storeProductsProvider),
        ),
      ),
      data: (response) {
        if (response.results.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(design.spacing.xl),
              child: AppText.body(L10n.of(context).storeNoProductsFound),
            ),
          );
        }

        if (isIos) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref
                .read(appleIapCatalogProvider.notifier)
                .loadForProducts(response.results);
          });
        }

        final displayList = [...response.results];
        if (productsAsync.isLoading) {
          displayList.addAll(_skeletonProducts.take(2));
        }

        return _buildGrid(
          context,
          displayList,
          isLoading: false,
          catalog: catalog,
          isIos: isIos,
          isPricePending: isIos
              ? ref.read(appleIapCatalogProvider.notifier).isPendingFor
              : null,
        );
      },
    );
  }

  Widget _buildGrid(
    BuildContext context,
    List<ProductDto> products, {
    required bool isLoading,
    Map<String, ProductDetails> catalog = const {},
    bool isIos = false,
    bool Function(String?)? isPricePending,
  }) {
    final design = Design.of(context);

    return Padding(
      padding: EdgeInsets.all(design.spacing.md),
      child: AppSemantics.scrollableList(
        label: L10n.of(context).storeProductsLabel,
        itemCount: products.length,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - design.spacing.md) / 2;
            return Align(
              alignment: Alignment.topLeft,
              child: Wrap(
                spacing: design.spacing.md,
                runSpacing: design.spacing.md,
                children: products.map((p) {
                  final appleId = p.defaultAppleProductId;
                  final localizedPrice =
                      appleId != null ? catalog[appleId]?.price : null;
                  return SizedBox(
                    width: itemWidth,
                    child: ProductCard(
                      product: p,
                      isSkeleton: isLoading || p.id == 0,
                      localizedPriceOverride: localizedPrice,
                      isPriceLoading: isIos &&
                          p.appleIapEnabled &&
                          !p.isFree &&
                          localizedPrice == null &&
                          (isPricePending?.call(appleId) ?? false),
                    ),
                  );
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}
