import 'dart:developer' as dev;

import 'package:core/core.dart';
import 'package:core/data/data.dart';

import 'app_router.dart';
import 'deep_link_handler.dart';

/// Extracts the configured app host from [settings], or `null` if unavailable.
String? extractAppHost(InstituteSettings? settings) {
  final domainUrl = settings?.domainUrl;
  if (domainUrl != null && domainUrl.trim().isNotEmpty) {
    return Uri.tryParse(domainUrl.trim())?.host;
  }
  return null;
}

/// Dispatches [rawUrl] to an external browser or an internal GoRouter route.
///
/// Ignores null, empty, or `#` placeholder links.
Future<void> dispatchAppUrl({
  required String? rawUrl,
  required GoRouter router,
  InstituteSettings? settings,
  String logSource = 'UrlDispatcher',
}) async {
  final trimmed = rawUrl?.trim();
  if (trimmed == null || trimmed.isEmpty || trimmed == '#') return;

  final appHost = extractAppHost(settings);
  if (DeepLinkHandler.isExternalUrl(trimmed, appHost: appHost)) {
    final uri = Uri.tryParse(trimmed);
    if (uri != null) {
      try {
        final launched = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) return;
        dev.log('Could not launch external URL: $rawUrl', name: logSource);
      } catch (error, stackTrace) {
        dev.log(
          'Error launching external URL: $rawUrl',
          name: logSource,
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    return;
  }

  var targetPath = DeepLinkHandler.resolve(trimmed, appHost: appHost);
  targetPath = DeepLinkHandler.filterRouteByAvailability(
    targetPath,
    settings: settings,
  );

  final isTabRoute = NavTab.values.any((tab) => tab.id == targetPath);
  if (isTabRoute) {
    router.go(targetPath);
  } else {
    router.push(targetPath);
  }
}
