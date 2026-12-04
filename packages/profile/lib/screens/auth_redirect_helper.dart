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

/// Returns the sanitized `?redirect=` target from the current route, or `/home`.
String resolveAuthRedirectTarget(BuildContext context) {
  final redirect = _currentRedirectParam(context);
  if (redirect != null &&
      redirect.startsWith('/') &&
      !redirect.startsWith('//')) {
    return redirect;
  }
  return '/home';
}

/// Pushes [path] while forwarding any `?redirect=` query parameter from [context].
Future<T?> pushWithRedirect<T>(
  BuildContext context,
  String path, {
  Object? extra,
}) {
  final redirect = _currentRedirectParam(context);
  final target = (redirect != null && redirect.isNotEmpty)
      ? '$path?redirect=${Uri.encodeComponent(redirect)}'
      : path;
  return context.push<T>(target, extra: extra);
}
