import 'package:flutter/widgets.dart';
import 'package:core/core.dart';

String? _currentRedirectParam(BuildContext context) {
  try {
    return GoRouterState.of(context).uri.queryParameters['redirect'];
  } catch (_) {
    return GoRouter.maybeOf(
      context,
    )?.routerDelegate.currentConfiguration.uri.queryParameters['redirect'];
  }
}

/// Validates [redirect] as a safe relative in-app route, or returns `null`.
String? sanitizeRedirectTarget(String? redirect) {
  if (redirect == null || redirect.isEmpty) return null;
  if (!redirect.startsWith('/') ||
      redirect.startsWith('//') ||
      redirect.contains(r'\')) {
    return null;
  }
  return redirect;
}

/// Returns the sanitized `?redirect=` target from the current route, or `/home`.
String resolveAuthRedirectTarget(BuildContext context) {
  return sanitizeRedirectTarget(_currentRedirectParam(context)) ?? '/home';
}

/// Pushes [path] while forwarding any sanitized `?redirect=` query parameter from [context].
Future<T?> pushWithRedirect<T>(
  BuildContext context,
  String path, {
  Object? extra,
}) {
  final redirect = sanitizeRedirectTarget(_currentRedirectParam(context));
  final target = redirect != null
      ? '$path?redirect=${Uri.encodeComponent(redirect)}'
      : path;
  return context.push<T>(target, extra: extra);
}
