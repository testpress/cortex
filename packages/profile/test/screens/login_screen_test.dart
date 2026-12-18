import 'dart:convert';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/screens/login_screen.dart';
import 'package:profile/widgets/login_branding.dart';

/// Minimal valid 1x1 transparent PNG bytes.
final _transparentPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _FakeLoginAssetBundle extends CachingAssetBundle {
  _FakeLoginAssetBundle(this.assets);

  final Set<String> assets;

  @override
  Future<ByteData> load(String key) async {
    if (key == 'AssetManifest.bin') {
      final manifest = <String, List<Object>>{
        for (final asset in assets)
          asset: <Object>[
            <String, Object>{'asset': asset},
          ],
      };
      return const StandardMessageCodec().encodeMessage(manifest)!;
    }
    if (key == 'AssetManifest.json') {
      final manifest = <String, List<String>>{
        for (final asset in assets) asset: <String>[asset],
      };
      final bytes = utf8.encode(jsonEncode(manifest));
      return ByteData.sublistView(Uint8List.fromList(bytes));
    }
    if (assets.contains(key)) {
      return ByteData.sublistView(_transparentPngBytes);
    }
    throw FlutterError('Unable to load asset: "$key".');
  }
}

void main() {
  tearDown(() {
    AppConfig.loginBackgroundMobilePathOverride = null;
    AppConfig.loginBackgroundTabletPortraitPathOverride = null;
    AppConfig.loginBackgroundTabletLandscapePathOverride = null;
    AppConfig.hideLoginBrandingOnBackgroundOverride = null;
  });

  Widget buildTestApp({
    required AssetBundle bundle,
    Size surfaceSize = const Size(400, 800),
  }) {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(path: '/home', builder: (context, state) => const SizedBox()),
      ],
    );

    return DefaultAssetBundle(
      bundle: bundle,
      child: ProviderScope(
        overrides: [instituteSettingsProvider.overrideWith((ref) => null)],
        child: DesignProvider(
          config: DesignConfig.defaults(),
          child: LocalizationProvider(
            child: Builder(
              builder: (context) {
                final locale = LocalizationProvider.of(context).locale;
                return MediaQuery(
                  data: MediaQueryData(size: surfaceSize),
                  child: MaterialApp.router(
                    routerConfig: router,
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    supportedLocales: LocalizationProvider.supportedLocales,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> setViewportSize(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  group('LoginScreen responsive background', () {
    const mobileBgPath = 'assets/images/brilliant_pala_login_bg_mobile.jpg';
    const tabletPortraitBgPath =
        'assets/images/brilliant_pala_login_bg_tablet_portrait.jpg';
    const tabletLandscapeBgPath =
        'assets/images/brilliant_pala_login_bg_tablet_landscape.jpg';

    final allConfiguredAssets = {
      mobileBgPath,
      tabletPortraitBgPath,
      tabletLandscapeBgPath,
    };

    void enableConfiguredBackgrounds({bool hideBranding = true}) {
      AppConfig.loginBackgroundMobilePathOverride = mobileBgPath;
      AppConfig.loginBackgroundTabletPortraitPathOverride =
          tabletPortraitBgPath;
      AppConfig.loginBackgroundTabletLandscapePathOverride =
          tabletLandscapeBgPath;
      AppConfig.hideLoginBrandingOnBackgroundOverride = hideBranding;
    }

    testWidgets(
      'uses mobile portrait background and hides duplicate LoginBranding',
      (tester) async {
        enableConfiguredBackgrounds();
        await setViewportSize(tester, const Size(400, 800));

        await tester.pumpWidget(
          buildTestApp(bundle: _FakeLoginAssetBundle(allConfiguredAssets)),
        );
        await tester.pumpAndSettle();

        final image = tester.widget<Image>(find.byType(Image));
        final assetImage = image.image as AssetImage;
        expect(assetImage.assetName, mobileBgPath);
        expect(image.excludeFromSemantics, isTrue);
        expect(find.byType(LoginBranding), findsNothing);
        expect(find.byType(AppButton), findsOneWidget);
      },
    );

    testWidgets('uses tablet portrait background on portrait tablet sizes', (
      tester,
    ) async {
      enableConfiguredBackgrounds();
      await setViewportSize(tester, const Size(800, 1280));

      await tester.pumpWidget(
        buildTestApp(
          bundle: _FakeLoginAssetBundle(allConfiguredAssets),
          surfaceSize: const Size(800, 1280),
        ),
      );
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byType(Image));
      final assetImage = image.image as AssetImage;
      expect(assetImage.assetName, tabletPortraitBgPath);
      expect(find.byType(LoginBranding), findsNothing);
    });

    testWidgets('uses tablet landscape background on landscape tablet sizes', (
      tester,
    ) async {
      enableConfiguredBackgrounds();
      await setViewportSize(tester, const Size(1280, 800));

      await tester.pumpWidget(
        buildTestApp(
          bundle: _FakeLoginAssetBundle(allConfiguredAssets),
          surfaceSize: const Size(1280, 800),
        ),
      );
      await tester.pumpAndSettle();

      final image = tester.widget<Image>(find.byType(Image));
      final assetImage = image.image as AssetImage;
      expect(assetImage.assetName, tabletLandscapeBgPath);
      expect(find.byType(LoginBranding), findsNothing);
    });

    testWidgets(
      'falls back to solid surface and LoginBranding when asset is missing',
      (tester) async {
        AppConfig.loginBackgroundMobilePathOverride = '';
        AppConfig.loginBackgroundTabletPortraitPathOverride = '';
        AppConfig.loginBackgroundTabletLandscapePathOverride = '';
        AppConfig.hideLoginBrandingOnBackgroundOverride = false;
        await setViewportSize(tester, const Size(400, 800));

        await tester.pumpWidget(
          buildTestApp(bundle: _FakeLoginAssetBundle(const {})),
        );
        await tester.pumpAndSettle();

        expect(find.byType(Image), findsNothing);
        expect(find.byType(LoginBranding), findsOneWidget);
      },
    );

    testWidgets(
      'switches tablet portrait to landscape without dropping background image',
      (tester) async {
        enableConfiguredBackgrounds();
        final bundle = _FakeLoginAssetBundle(allConfiguredAssets);
        await setViewportSize(tester, const Size(800, 1280));

        await tester.pumpWidget(
          buildTestApp(bundle: bundle, surfaceSize: const Size(800, 1280)),
        );
        await tester.pumpAndSettle();

        expect(
          (tester.widget<Image>(find.byType(Image)).image as AssetImage)
              .assetName,
          tabletPortraitBgPath,
        );

        await setViewportSize(tester, const Size(1280, 800));
        await tester.pumpWidget(
          buildTestApp(bundle: bundle, surfaceSize: const Size(1280, 800)),
        );
        // Immediate frame after resize/rotation should still render background image.
        await tester.pump();

        expect(find.byType(Image), findsOneWidget);
        expect(
          (tester.widget<Image>(find.byType(Image)).image as AssetImage)
              .assetName,
          tabletLandscapeBgPath,
        );
      },
    );
  });
}
