import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:testpress/testpress.dart';
import 'package:flutter_quill/flutter_quill.dart' as quill;
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();
  await LocalizationProvider.initializeDateFormatting();
  try {
    await initializeFirebaseMessaging();
  } catch (error, stackTrace) {
    // Firebase is optional for local builds without platform configuration.
    dev.log(
      'Firebase messaging initialization skipped',
      error: error,
      stackTrace: stackTrace,
    );
  }
  await DeviceOrientationHelper.initialize();
  final sharedPreferences = await SharedPreferences.getInstance();

  // Read auth state before runApp() via the encapsulated helper so the router
  // can set initialLocation correctly on the first frame for authenticated
  // users. Never throws — see AuthLocalDataSource.checkCachedLogin().
  final isLoggedIn = await AuthLocalDataSource.checkCachedLogin();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        cachedAuthFlagProvider.overrideWithValue(isLoggedIn),
      ],
      child: const CortexAppRoot(),
    ),
  );
}

/// Root widget with mutable DesignConfig for hot reload testing.
///
/// To test runtime design changes:
/// 1. Change the primary color below
/// 2. Save the file (hot reload)
/// 3. See the UI update immediately
class CortexAppRoot extends ConsumerWidget {
  const CortexAppRoot({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 🚀 BOOTSTRAP: Kick off app initialization (data seeding, etc.)
    ref.watch(appInitializationProvider);

    // 📱 ORIENTATION: Ensure tablets are unlocked once window geometry is established
    final view = View.of(context);
    final size = view.physicalSize / view.devicePixelRatio;
    if (DeviceOrientationHelper.isTablet(size)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        DeviceOrientationHelper.configureOrientations(size);
      });
    }

    // 🎨 DARK MODE SUPPORT: Both configs are now passed to DesignProvider.
    final lightConfig = DesignConfig.light();
    final darkConfig = DesignConfig.dark();
    final mode = ref.watch(designModeProvider);

    // 🌍 LOCALIZATION SUPPORT: Wrapping the root with LocalizationProvider.
    return LocalizationProvider(
      child: DesignProvider(
        config: lightConfig,
        darkConfig: darkConfig,
        mode: mode,
        child: const CortexApp(),
      ),
    );
  }
}

/// Cortex reference application.
class CortexApp extends ConsumerWidget {
  const CortexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final languageAsync = ref.watch(appLanguageSettingsNotifierProvider);
    final sessionExpiredMessage = ref.watch(sessionExpiredProvider);

    final locale = languageAsync.maybeWhen(
      data: (settings) => settings.languageCode == 'system'
          ? null
          : Locale(settings.languageCode),
      orElse: () => null, // Default to system resolution while loading
    );

    final scaleMultiplier = ref.watch(appTextScaleMultiplierProvider);
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      title: 'Cortex',
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: [
        ...LocalizationProvider.delegates,
        const _FallbackQuillDelegate(),
      ],
      supportedLocales: LocalizationProvider.supportedLocales,
      localeListResolutionCallback: (locales, supportedLocales) {
        if (locales != null) {
          for (final locale in locales) {
            for (final supportedLocale in supportedLocales) {
              if (supportedLocale.languageCode == locale.languageCode) {
                return supportedLocale;
              }
            }
          }
        }
        return const Locale('en');
      },
      routerConfig: router,
      // Derive the font family from the design typography scale so the font
      // is declared once in core and the app shell just reads it.
      theme: ThemeData(
        fontFamily: design.typographyScale.base.fontFamily,
        scaffoldBackgroundColor: design.colors.canvas,
        canvasColor: design.colors.canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: design.colors.primary,
          surface: design.colors.surface,
          brightness: design.isDark ? Brightness.dark : Brightness.light,
        ),
      ),
      builder: (context, child) {
        final originalData = MediaQuery.of(context);
        final systemScale = originalData.textScaler.scale(1.0);
        final unFocusChild = GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child ?? const SizedBox.shrink(),
        );
        final scaled = MediaQuery(
          data: originalData.copyWith(
            textScaler: TextScaler.linear(systemScale * scaleMultiplier),
          ),
          child: ChristmasSplash(
            router: router,
            child: DefaultTextStyle(
              style: design.typography.body.copyWith(
                color: design.colors.textPrimary,
                decoration: TextDecoration.none,
              ),
              child: unFocusChild,
            ),
          ),
        );

        // Session expired overlay is placed here — above the Navigator —
        // so it is never part of any route transition and cannot overlap
        // the incoming Login screen.
        final rootContent = sessionExpiredMessage != null
            ? Stack(
                children: [
                  scaled,
                  Positioned.fill(
                    child: SessionExpiredDialog(
                      message: sessionExpiredMessage,
                      onSignIn: () => ref.read(authProvider.notifier).logout(),
                    ),
                  ),
                ],
              )
            : scaled;

        return AppScreenshotGuard(child: rootContent);
      },
    );
  }
}

class _FallbackQuillDelegate
    extends LocalizationsDelegate<quill.FlutterQuillLocalizations> {
  const _FallbackQuillDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<quill.FlutterQuillLocalizations> load(Locale locale) async {
    if (quill.FlutterQuillLocalizations.delegate.isSupported(locale)) {
      return quill.FlutterQuillLocalizations.delegate.load(locale);
    }
    return quill.FlutterQuillLocalizations.delegate.load(const Locale('en'));
  }

  @override
  bool shouldReload(_FallbackQuillDelegate old) => false;
}
