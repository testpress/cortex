import 'package:core/data/config/app_config.dart';
import 'package:core/data/config/institute_settings.dart';
import 'app_router.dart';

/// A single declarative rule mapping an incoming URL pattern to an internal route.
class DeepLinkRule {
  final List<String> patternSegments;
  final String target;
  final bool matchPrefix;
  final Map<String, Set<String>>? allowedParams;
  final Map<String, Set<String>>? excludedParams;

  DeepLinkRule(
    String pattern,
    this.target, {
    this.matchPrefix = false,
    this.allowedParams,
    this.excludedParams,
  }) : patternSegments = pattern.split('/').where((s) => s.isNotEmpty).toList();

  /// Attempts to match [segments] against this rule's pattern.
  /// Returns the substituted target route if matched, or `null` otherwise.
  String? match(List<String> segments) {
    if (matchPrefix) {
      if (segments.length < patternSegments.length) return null;
    } else {
      if (segments.length != patternSegments.length) return null;
    }

    final params = <String, String>{};
    for (int i = 0; i < patternSegments.length; i++) {
      final pSeg = patternSegments[i];
      final uSeg = segments[i];

      if (pSeg.startsWith(':')) {
        final lower = uSeg.toLowerCase();
        final allowed = allowedParams?[pSeg];
        if (allowed != null && !allowed.contains(lower)) {
          return null;
        }
        final excluded = excludedParams?[pSeg];
        if (excluded != null && excluded.contains(lower)) {
          return null;
        }
        params[pSeg] = uSeg;
      } else if (pSeg.toLowerCase() != uSeg.toLowerCase()) {
        return null;
      }
    }

    final parts = target.split('?');
    final pathPart = parts[0];
    final queryPart = parts.length > 1 ? parts.sublist(1).join('?') : null;

    final targetSegments = pathPart
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    final resolvedSegments = targetSegments.map((segment) {
      if (segment.startsWith(':') && params.containsKey(segment)) {
        return Uri.encodeComponent(params[segment]!);
      }
      return segment;
    }).toList();
    final resolvedPath = resolvedSegments.isEmpty
        ? '/'
        : '/${resolvedSegments.join('/')}';
    return queryPart != null ? '$resolvedPath?$queryPart' : resolvedPath;
  }
}

/// Utility to normalize external URLs and push notification deep links
/// into valid internal GoRouter routes using a declarative rule table.
class DeepLinkHandler {
  const DeepLinkHandler._();

  /// Default fallback destination when a route cannot be resolved or is invalid.
  static const String defaultRoute = '/home';

  static const String _testpressDomain = 'testpress.in';

  static bool _matchesDomain(String host, String domain) =>
      host == domain || host.endsWith('.$domain');

  static String? _hostFromUrl(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    final withScheme = trimmed.contains('://') ? trimmed : 'https://$trimmed';
    final host = Uri.tryParse(withScheme)?.host.trim().toLowerCase() ?? '';
    return host.isEmpty ? null : host;
  }

  /// Extracts the configured app host from institute [settings], or `null`.
  static String? extractAppHost(InstituteSettings? settings) =>
      _hostFromUrl(settings?.domainUrl);

  /// Returns `true` if [host] belongs to the platform domain, the configured
  /// tenant [appHost], or a domain injected for the active build.
  static bool isInternalHost(String host, {String? appHost}) {
    if (host.isEmpty) return false;
    final target = host.toLowerCase();
    if (_matchesDomain(target, _testpressDomain)) return true;

    final apiHost = _hostFromUrl(AppConfig.apiBaseUrl);
    if (apiHost != null && target == apiHost) return true;

    final configuredHosts = <String?>[
      appHost?.trim().toLowerCase(),
      _hostFromUrl(AppConfig.deepLinkHost),
      _hostFromUrl(AppConfig.whiteLabeledHost),
    ];
    for (final candidate in configuredHosts) {
      if (candidate == null || candidate.isEmpty) continue;
      if (_matchesDomain(target, candidate)) {
        return true;
      }
    }
    return false;
  }

  /// Declarative table of URL pattern to internal target route rules.
  static final List<DeepLinkRule> rules = [
    // Dashboard & Home aliases
    DeepLinkRule('/home', '/home'),
    DeepLinkRule('/dashboard', '/home'),
    DeepLinkRule('/learn', '/home'),
    DeepLinkRule('/leaderboard', '/home'),

    // Authentication
    DeepLinkRule('/login', '/login'),
    DeepLinkRule('/otp_login', '/mobile-login'),
    DeepLinkRule('/password/reset', '/forgot-password', matchPrefix: true),
    DeepLinkRule('/activate', '/signup'),
    DeepLinkRule('/register', '/signup'),
    DeepLinkRule('/signup', '/signup'),

    // Lessons & Chapter content (legacy exam chapter content is unified into lesson player)
    DeepLinkRule('/exams/chapter_content/:id', '/study/lesson/:id'),
    DeepLinkRule('/courses/:courseId/contents/:id', '/study/lesson/:id'),
    DeepLinkRule(
      '/courses/:courseId/:chapterId/:id',
      '/study/lesson/:id',
      excludedParams: {
        ':courseId': {'chapters', 'contents'},
        ':chapterId': {'chapters', 'contents'},
      },
    ),
    DeepLinkRule('/chapters/:chapterId/:id', '/study/lesson/:id'),
    DeepLinkRule('/chapters/:chapterId', '/study'),
    DeepLinkRule('/chapters', '/study', matchPrefix: true),
    DeepLinkRule('/study/lesson/:id', '/study/lesson/:id'),

    // Course & Chapter hierarchy
    DeepLinkRule(
      '/courses/:courseId/chapters/:chapterId',
      '/study/course/:courseId/chapters/:chapterId',
    ),
    DeepLinkRule(
      '/learn/:courseId/chapters/:chapterId',
      '/study/course/:courseId/chapters/:chapterId',
    ),
    DeepLinkRule('/learn/:courseId/contents/:id', '/study/lesson/:id'),
    DeepLinkRule(
      '/learn/:courseId/chapters',
      '/study/course/:courseId/chapters',
    ),
    DeepLinkRule(
      '/learn/:courseId',
      '/study/course/:courseId/chapters',
      excludedParams: {
        ':courseId': {'chapters', 'contents'},
      },
    ),
    DeepLinkRule(
      '/study/course/:courseId/chapters/:chapterId',
      '/study/course/:courseId/chapters/:chapterId',
    ),
    DeepLinkRule(
      '/courses/:courseId/chapters',
      '/study/course/:courseId/chapters',
    ),
    DeepLinkRule(
      '/study/course/:courseId/chapters',
      '/study/course/:courseId/chapters',
    ),
    DeepLinkRule(
      '/courses/:courseId',
      '/study/course/:courseId/chapters',
      excludedParams: {
        ':courseId': {'chapters', 'contents'},
      },
    ),
    DeepLinkRule(
      '/study/course/:courseId',
      '/study/course/:courseId/chapters',
      excludedParams: {
        ':courseId': {'chapters', 'lesson'},
      },
    ),
    DeepLinkRule('/courses', '/study', matchPrefix: true),
    DeepLinkRule('/study', '/study', matchPrefix: true),

    // Exams (prefix match handles /exams, /exams/available, /exams/upcoming, /exams/history)
    DeepLinkRule('/exams', '/exams', matchPrefix: true),

    // Store & Products
    DeepLinkRule('/products/:slug', '/store/product/:slug'),
    DeepLinkRule('/store/product/:slug', '/store/product/:slug'),
    DeepLinkRule('/products', '/store'),
    DeepLinkRule('/store', '/store', matchPrefix: true),

    // Posts & Announcements
    DeepLinkRule('/p/:slug', '/home/posts/:slug?is_short_link=true'),
    DeepLinkRule('/posts/:slug', '/home/posts/:slug'),
    DeepLinkRule('/p', '/home/posts'),
    DeepLinkRule('/posts', '/home/posts'),

    // Discussions & Forum
    DeepLinkRule(
      '/discussions/forum/posts/:slug',
      '/home/discussions/forum/posts/:slug',
    ),
    DeepLinkRule('/discussions/doubts/:id', '/home/discussions/doubts/:id'),
    DeepLinkRule('/discussions/doubts', '/home/discussions/doubts'),
    DeepLinkRule('/discussions/forum', '/home/discussions/forum'),
    DeepLinkRule('/discussions', '/home/discussions/forum', matchPrefix: true),

    // Profile & User
    DeepLinkRule(
      '/profile/:sub',
      '/profile/:sub',
      allowedParams: {
        ':sub': {
          'notifications',
          'edit',
          'settings',
          'login-activity',
          'certificates',
        },
      },
    ),
    DeepLinkRule(
      '/user/:sub',
      '/profile/:sub',
      allowedParams: {
        ':sub': {
          'notifications',
          'edit',
          'settings',
          'login-activity',
          'certificates',
        },
      },
    ),
    DeepLinkRule('/profile', '/profile', matchPrefix: true),
    DeepLinkRule('/user', '/profile', matchPrefix: true),

    // AI Chatbot
    DeepLinkRule(
      '/ai/:sub',
      '/ai/:sub',
      allowedParams: {
        ':sub': {'chat', 'history'},
      },
    ),
    DeepLinkRule('/ai', '/ai', matchPrefix: true),
  ];

  /// Resolves an incoming [rawUrl] (absolute URL, relative path, or custom scheme)
  /// to a recognized internal GoRouter path using the declarative rule table.
  ///
  /// Automatically strips query parameters, fragments, and trailing slashes.
  /// If the URL is empty, invalid, or unrecognized, [defaultRoute] is returned.
  static String resolve(String? rawUrl, {String? appHost}) {
    return tryResolve(rawUrl, appHost: appHost) ?? defaultRoute;
  }

  /// Attempts to resolve an incoming [rawUrl] to an internal GoRouter route.
  ///
  /// Returns `null` if the URL does not match any internal deep link rule.
  static String? tryResolve(String? rawUrl, {String? appHost}) {
    if (rawUrl == null) return null;

    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;

    final isHttp = uri.scheme == 'http' || uri.scheme == 'https';
    if (isHttp &&
        uri.host.isNotEmpty &&
        !isInternalHost(uri.host, appHost: appHost)) {
      return null;
    }

    List<String> segments = uri.pathSegments
        .where((s) => s.trim().isNotEmpty)
        .toList();

    // Support custom schemes (e.g. testpress://dashboard) where host acts as the first segment
    if (uri.scheme.isNotEmpty &&
        uri.scheme != 'http' &&
        uri.scheme != 'https' &&
        uri.host.isNotEmpty &&
        !uri.host.contains('.')) {
      segments = [uri.host, ...segments];
    }

    if (segments.isEmpty) {
      if (trimmed == '/' || isInternalHost(uri.host, appHost: appHost)) {
        return defaultRoute;
      }
      return null;
    }

    for (final rule in rules) {
      final matched = rule.match(segments);
      if (matched != null) {
        return matched;
      }
    }

    return null;
  }

  /// Returns `true` if [rawUrl] is an external web URL with an http/https scheme
  /// that does not map to any recognized internal app route.
  static bool isExternalUrl(String? rawUrl, {String? appHost}) {
    if (rawUrl == null) return false;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;

    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    if (uri.host.isEmpty) return false;

    final internalRoute = tryResolve(trimmed, appHost: appHost);
    if (internalRoute != null) return false;

    return true;
  }

  /// Filters a resolved [route] based on active navigation tabs and feature flags.
  ///
  /// If the destination feature or tab is disabled for the current institute build or
  /// configuration, returns a safe fallback route (e.g., '/study' for disabled exam tab,
  /// '/profile' for disabled certificates, or [defaultRoute]).
  static String filterRouteByAvailability(
    String route, {
    InstituteSettings? settings,
    bool? showExamTab,
    bool? showCertificate,
    bool? showProfileTab,
  }) {
    final effectiveShowProfile = showProfileTab ?? AppConfig.showProfileTab;
    final effectiveShowExam = showExamTab ?? AppConfig.showExamTab;
    final activeTabs = NavTab.active(settings);

    if (route == '/profile' || route.startsWith('/profile/')) {
      final isProfileActive = showProfileTab != null
          ? effectiveShowProfile
          : activeTabs.contains(NavTab.profile);
      if (!isProfileActive) {
        return defaultRoute;
      }
    }

    final effectiveShowCert = showCertificate ?? AppConfig.showCertificate;
    if (route.startsWith('/profile/certificates')) {
      if (!effectiveShowCert) {
        return '/profile';
      }
    }

    if (route == '/exams' || route.startsWith('/exams/')) {
      final isExamActive = showExamTab != null
          ? effectiveShowExam
          : activeTabs.contains(NavTab.exams);
      if (!isExamActive) {
        return activeTabs.contains(NavTab.study) ? '/study' : defaultRoute;
      }
    }

    if (route == '/store' || route.startsWith('/store/')) {
      if (!activeTabs.contains(NavTab.store)) {
        return defaultRoute;
      }
    }

    if (route == '/ai' || route.startsWith('/ai/')) {
      if (!activeTabs.contains(NavTab.ai)) {
        return defaultRoute;
      }
    }

    if (route == '/info' || route.startsWith('/info/')) {
      if (!activeTabs.contains(NavTab.info)) {
        return defaultRoute;
      }
    }

    if (route == '/home/posts' ||
        route.startsWith('/home/posts/') ||
        route.startsWith('/home/posts?')) {
      if (settings != null && !settings.postsEnabled) {
        return defaultRoute;
      }
    }

    return route;
  }
}
