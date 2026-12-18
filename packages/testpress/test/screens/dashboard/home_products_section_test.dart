import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:testpress/screens/dashboard/paid_active_home_screen.dart';

void main() {
  List<ProductDto> buildProducts(
    int count, {
    String prefix = 'Course',
    String price = '999.00',
  }) {
    return List.generate(
      count,
      (index) => ProductDto(
        id: index + 1,
        title: '$prefix Title ${index + 1}',
        slug: '${prefix.toLowerCase()}-${index + 1}',
        price: price,
        courses: const [],
      ),
    );
  }

  Widget wrapSections(
    List<Override> overrides, {
    double width = 390,
    double height = 844,
    TextScaler textScaler = TextScaler.noScaling,
    TextDirection textDirection = TextDirection.ltr,
  }) {
    return ProviderScope(
      overrides: overrides,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, height), textScaler: textScaler),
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
                    textDirection: textDirection,
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: width,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              DashboardProductsSection(
                                title: 'Popular Courses',
                                productsProvider: popularProductsProvider,
                              ),
                              DashboardProductsSection(
                                title: 'Recently Added',
                                productsProvider: recentlyAddedProductsProvider,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  List<Override> baseOverrides({
    List<ProductDto> popular = const [],
    List<ProductDto> recentlyAdded = const [],
    bool loading = false,
  }) {
    return [
      isDashboardInitialLoadingProvider.overrideWith((ref) => loading),
      popularProductsProvider.overrideWith((ref) => Stream.value(popular)),
      recentlyAddedProductsProvider.overrideWith(
        (ref) => Stream.value(recentlyAdded),
      ),
      isAppleIapPlatformProvider.overrideWith((ref) => false),
      instituteSettingsProvider.overrideWith((ref) => null),
    ];
  }

  group('Home Popular Courses & Recently Added phone vs tablet layout', () {
    testWidgets(
      'restores 0.45-width horizontal Row on phones and narrow split-screen',
      (tester) async {
        const viewportWidth = 390.0;
        final design = DesignConfig.defaults();
        final expectedPhoneCardWidth =
            (viewportWidth * 0.45) - design.spacing.md;

        await tester.pumpWidget(
          wrapSections(
            baseOverrides(
              popular: buildProducts(4, prefix: 'Popular'),
              recentlyAdded: buildProducts(3, prefix: 'Recent'),
            ),
            width: viewportWidth,
            height: 844,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(HorizontalThreeTileRow), findsNothing);

        final p0 = tester.getRect(
          find.ancestor(
            of: find.text('Popular Title 1'),
            matching: find.byType(ProductCard),
          ),
        );
        expect(p0.left, closeTo(design.spacing.md, 0.01));
        expect(p0.width, closeTo(expectedPhoneCardWidth, 0.01));
      },
    );

    testWidgets(
      'displays 3 ProductCard tiles per row with symmetric insets on tablets',
      (tester) async {
        const viewportWidth = 768.0;
        const viewportHeight = 1024.0;
        final design = DesignConfig.defaults();
        final expectedTileWidth = ThreeTileRowMetrics.tileWidth(
          maxWidth: viewportWidth,
          horizontalPadding: design.spacing.lg,
          tileSpacing: design.spacing.sm,
        );

        await tester.pumpWidget(
          wrapSections(
            baseOverrides(
              popular: buildProducts(4, prefix: 'Popular'),
              recentlyAdded: buildProducts(3, prefix: 'Recent'),
            ),
            width: viewportWidth,
            height: viewportHeight,
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.byType(HorizontalThreeTileRow), findsNWidgets(2));

        final p0 = tester.getRect(
          find.ancestor(
            of: find.text('Popular Title 1'),
            matching: find.byType(ProductCard),
          ),
        );
        final p1 = tester.getRect(
          find.ancestor(
            of: find.text('Popular Title 2'),
            matching: find.byType(ProductCard),
          ),
        );
        final p2 = tester.getRect(
          find.ancestor(
            of: find.text('Popular Title 3'),
            matching: find.byType(ProductCard),
          ),
        );
        final r0 = tester.getRect(
          find.ancestor(
            of: find.text('Recent Title 1'),
            matching: find.byType(ProductCard),
          ),
        );

        expect(p0.left, closeTo(design.spacing.lg, 0.01));
        expect(p0.width, closeTo(expectedTileWidth, 0.01));
        expect(p1.width, closeTo(expectedTileWidth, 0.01));
        expect(p2.width, closeTo(expectedTileWidth, 0.01));
        expect(r0.width, closeTo(expectedTileWidth, 0.01));
        expect(p1.left - p0.right, closeTo(design.spacing.sm, 0.01));
        expect(viewportWidth - p2.right, closeTo(design.spacing.lg, 0.01));
        expect(p0.height, closeTo(p1.height, 0.01));
        expect(p1.height, closeTo(p2.height, 0.01));
        expect(p0.height, closeTo(r0.height, 0.01));
      },
    );

    testWidgets(
      'renders without overflow on compact widths and elevated text scaling',
      (tester) async {
        for (final size in const [Size(320, 568), Size(768, 1024)]) {
          await tester.pumpWidget(
            wrapSections(
              baseOverrides(
                popular: const [
                  ProductDto(
                    id: 1,
                    title: 'Short',
                    slug: 'short',
                    price: '0.00',
                    courses: [],
                  ),
                  ProductDto(
                    id: 2,
                    title:
                        'UltraLongCourseTitleWithoutSpacesThatMustEllipsizeCleanly',
                    slug: 'long',
                    price: '1999.00',
                    courses: [],
                  ),
                ],
                recentlyAdded: buildProducts(3, prefix: 'Recent'),
              ),
              width: size.width,
              height: size.height,
              textScaler: const TextScaler.linear(2.0),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull, reason: 'Failed at $size');
        }
      },
    );

    testWidgets(
      'renders 3 skeleton ProductCards per section with loaded parity on tablet',
      (tester) async {
        await tester.pumpWidget(
          wrapSections(baseOverrides(loading: true), width: 768, height: 1024),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);

        final skeletonCards = find.byType(ProductCard);
        expect(skeletonCards, findsNWidgets(6));
        final skeletonRect = tester.getRect(skeletonCards.first);

        await tester.pumpWidget(
          wrapSections(
            baseOverrides(
              popular: buildProducts(3, prefix: 'Popular'),
              recentlyAdded: buildProducts(3, prefix: 'Recent'),
              loading: false,
            ),
            width: 768,
            height: 1024,
          ),
        );
        await tester.pump();

        final loadedRect = tester.getRect(find.byType(ProductCard).first);
        expect(skeletonRect.width, closeTo(loadedRect.width, 0.01));
        expect(skeletonRect.height, closeTo(loadedRect.height, 0.01));
      },
    );
  });
}
