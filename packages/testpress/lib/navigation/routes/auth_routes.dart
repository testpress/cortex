import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:profile/profile.dart';
import '../../screens/connection_error_screen.dart';
import '../bootstrap_provider.dart';
import '../page_transitions/slide_transition_page.dart';

class AuthRoutes {
  static const _authPaths = {
    '/login',
    '/mobile-login',
    '/otp_login',
    '/signup',
    '/register',
    '/activate',
    '/forgot-password',
    '/password/reset',
    '/otp',
    '/onboarding',
    '/login-activity',
    '/connection-error',
  };

  static final _postDetailPathPattern = RegExp(r'^/home/posts/[^/]+$');
  static final _productDetailPathPattern = RegExp(r'^/store/product/[^/]+$');

  static bool isGuestBrowsablePath(String path) {
    if (!AppConfig.allowGuestBrowsing) return false;
    return path == '/home' ||
        path == '/home/posts' ||
        _postDetailPathPattern.hasMatch(path) ||
        path == '/store' ||
        _productDetailPathPattern.hasMatch(path) ||
        path == '/info';
  }

  // Omit ?redirect= for /home (and /, which normalizes to /home) because /home
  // is already the default post-login target; deep links preserve ?redirect=.
  static String _loginRedirectTarget(GoRouterState state) {
    if (state.uri.path == '/home') return '/login';
    final redirectUrl = Uri.encodeComponent(_relativeLocation(state.uri));
    return '/login?redirect=$redirectUrl';
  }

  /// Converts an absolute platform link URI into a relative in-app location,
  /// preserving path and query so auth redirects stay safe and targetable.
  static String _relativeLocation(Uri uri) {
    if (!uri.hasScheme && !uri.hasAuthority) return uri.toString();
    final path = uri.path.isEmpty ? '/' : uri.path;
    return uri.hasQuery ? '$path?${uri.query}' : path;
  }

  static String? redirect(BuildContext context, GoRouterState state) {
    final rawPath = state.uri.path;
    if (rawPath == '/') {
      return '/home';
    }
    if (rawPath.length > 1 && rawPath.endsWith('/')) {
      final stripped = rawPath.substring(0, rawPath.length - 1);
      final query = state.uri.hasQuery ? '?${state.uri.query}' : '';
      return '$stripped$query';
    }

    final container = ProviderScope.containerOf(context, listen: false);
    final bootstrapState = container.read(bootstrapProvider);
    final path = rawPath;
    final isAuthRoute = _authPaths.contains(path);

    if (bootstrapState == BootstrapState.error) {
      if (path == '/connection-error') return null;
      return '/connection-error';
    }

    if (bootstrapState == BootstrapState.loading) {
      if (path == '/onboarding' || path == '/connection-error') return null;

      final cachedIsLoggedIn = container.read(cachedAuthFlagProvider);
      if (cachedIsLoggedIn) {
        if (isAuthRoute) return '/home';
        return null;
      }

      // Allow unauthenticated users navigating to an auth or guest-browsable route to proceed immediately
      if (isAuthRoute || isGuestBrowsablePath(path)) return null;

      return _loginRedirectTarget(state);
    }

    if (bootstrapState == BootstrapState.enforceStudentData) {
      if (path == '/enforce-student-data') return null;
      return '/enforce-student-data';
    }

    if (bootstrapState == BootstrapState.parallelLoginRequired) {
      if (path == '/login-activity') return null;
      return '/login-activity';
    }

    if (bootstrapState == BootstrapState.authenticated) {
      if ((isAuthRoute && path != '/login-activity') ||
          path == '/enforce-student-data') {
        final redirectParam = state.uri.queryParameters['redirect'];
        if (redirectParam != null && redirectParam.isNotEmpty) {
          final target = redirectParam;
          final targetUri = Uri.tryParse(target);
          final targetPath = targetUri?.path ?? '';
          if (target.startsWith('/') &&
              !target.startsWith('//') &&
              !_authPaths.contains(targetPath)) {
            return target;
          }
        }
        return '/home';
      }
      return null;
    }

    // Unauthenticated
    if (isGuestBrowsablePath(path)) return null;
    if (!isAuthRoute) {
      if (path != '/enforce-student-data') {
        return _loginRedirectTarget(state);
      }
      return '/login';
    }

    // /onboarding, /connection-error, and /enforce-student-data - unauthenticated user landing here must go to login.
    if (path == '/onboarding' ||
        path == '/connection-error' ||
        path == '/enforce-student-data') {
      final redirectParam = state.uri.queryParameters['redirect'];
      if (redirectParam != null && redirectParam.isNotEmpty) {
        final encoded = Uri.encodeComponent(redirectParam);
        return '/login?redirect=$encoded';
      }
      return '/login';
    }

    return null;
  }

  static List<RouteBase> get routes => [
    GoRoute(
      path: '/connection-error',
      builder: (context, state) => const ConnectionErrorScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (context, state) =>
          slideTransitionPage(context, state.pageKey, const LoginScreen()),
    ),
    GoRoute(
      path: '/mobile-login',
      pageBuilder: (context, state) => slideTransitionPage(
        context,
        state.pageKey,
        const MobileLoginScreen(),
      ),
    ),
    GoRoute(
      path: '/signup',
      pageBuilder: (context, state) =>
          slideTransitionPage(context, state.pageKey, const SignupScreen()),
    ),
    GoRoute(
      path: '/register',
      pageBuilder: (context, state) =>
          slideTransitionPage(context, state.pageKey, const SignupScreen()),
    ),
    GoRoute(
      path: '/activate',
      pageBuilder: (context, state) =>
          slideTransitionPage(context, state.pageKey, const SignupScreen()),
    ),
    GoRoute(
      path: '/forgot-password',
      pageBuilder: (context, state) => slideTransitionPage(
        context,
        state.pageKey,
        const ForgotPasswordScreen(),
      ),
    ),
    GoRoute(
      path: '/otp',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final rawChannel = extra['channel'];
        final initialChannel = switch (rawChannel) {
          OtpDeliveryChannel channel => channel,
          String name => OtpDeliveryChannel.values.firstWhere(
            (value) => value.name == name,
            orElse: () => OtpDeliveryChannel.sms,
          ),
          _ => OtpDeliveryChannel.sms,
        };
        return slideTransitionPage(
          context,
          state.pageKey,
          OtpScreen(
            phoneNumber: (extra['phoneNumber'] as String?) ?? '',
            countryCode: (extra['countryCode'] as String?) ?? '',
            initialChannel: initialChannel,
          ),
        );
      },
    ),
    GoRoute(
      path: '/login-activity',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final message =
            extra?['message'] as String? ??
            ProviderScope.containerOf(
              context,
              listen: false,
            ).read(parallelLoginRequiredProvider);
        return slideTransitionPage(
          context,
          state.pageKey,
          LoginActivityScreen(restrictionMessage: message),
        );
      },
    ),
    GoRoute(
      path: '/enforce-student-data',
      pageBuilder: (context, state) => slideTransitionPage(
        context,
        state.pageKey,
        const EnforceStudentDataScreen(),
      ),
    ),
  ];
}
