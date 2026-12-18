import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:profile/providers/notification_preferences_provider.dart';
import '../navigation/app_router.dart';
import '../navigation/bootstrap_provider.dart';
import '../navigation/deep_link_handler.dart';
import '../navigation/url_dispatcher.dart';

part 'push_notification_service.g.dart';

class PushNotificationChannels {
  PushNotificationChannels._();

  static const postsId = 'posts_channel';
  static const postsName = 'Posts';
  static const postsDescription =
      'Notifications for new articles and announcements';
  static const contentsId = 'contents_channel';
  static const contentsName = 'Learning Content';
  static const contentsDescription =
      'Notifications for exams, tests, and chapters';
}

enum NotificationCategory { posts, contents, live, other }

bool _firebaseMessagingHandlerRegistered = false;

/// Initializes Firebase and registers the background handler before the app
/// starts. This is intentionally public so the application shell can call it
/// before [runApp].
Future<void> initializeFirebaseMessaging() async {
  if (_firebaseMessagingHandlerRegistered) return;

  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  _firebaseMessagingHandlerRegistered = true;
}

/// Displays backend data-only FCM messages while the app is backgrounded.
///
/// Firebase invokes this top-level function in a background isolate, so it
/// must not depend on Riverpod, BuildContext, or the app's service instance.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();

    // The OS already handles background pushes with a notification block.
    if (message.notification != null) return;

    final title = notificationTitleFromMessage(message);
    final body = notificationBodyFromMessage(message);
    if (title == null || body == null) return;

    final preference = notificationPreferenceForMessage(message);
    if (preference != null &&
        !(await NotificationPreferencesState.loadFromDisk()).isEnabled(
          preference,
        )) {
      return;
    }

    final url = notificationUrlFromMessage(message);
    final channelId = notificationChannelIdForUrl(url);
    final imageUrl = notificationImageUrlFromMessage(message);

    final imageFilePath = await downloadNotificationImage(imageUrl);

    final localNotifications = FlutterLocalNotificationsPlugin();

    await localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _createNotificationChannels(localNotifications);

    // The user may have turned this category off during the image download
    // or notification setup.
    if (preference != null &&
        !(await NotificationPreferencesState.loadFromDisk()).isEnabled(
          preference,
        )) {
      return;
    }

    await localNotifications.show(
      notificationIdForMessage(message),
      title,
      body,
      notificationDetailsForChannel(
        channelId,
        imageFilePath: imageFilePath,
        title: title,
        body: body,
      ),
      payload: url,
    );
  } catch (error, stackTrace) {
    debugPrint('FCM background notification failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }
}

Future<void> _createNotificationChannels(
  FlutterLocalNotificationsPlugin localNotifications,
) async {
  final androidPlugin = localNotifications
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  await androidPlugin?.createNotificationChannel(
    const AndroidNotificationChannel(
      PushNotificationChannels.postsId,
      PushNotificationChannels.postsName,
      description: PushNotificationChannels.postsDescription,
      importance: Importance.high,
    ),
  );
  await androidPlugin?.createNotificationChannel(
    const AndroidNotificationChannel(
      PushNotificationChannels.contentsId,
      PushNotificationChannels.contentsName,
      description: PushNotificationChannels.contentsDescription,
      importance: Importance.high,
    ),
  );
}

String? notificationTitleFromMessage(
  RemoteMessage message, {
  bool includeNotificationFallback = true,
}) {
  return _firstNonBlank([
    message.data['title']?.toString(),
    if (includeNotificationFallback) message.notification?.title,
  ]);
}

String? notificationBodyFromMessage(
  RemoteMessage message, {
  bool includeNotificationFallback = true,
}) {
  return _firstNonBlank([
    message.data['summary']?.toString(),
    message.data['body']?.toString(),
    message.data['description']?.toString(),
    if (includeNotificationFallback) message.notification?.body,
  ]);
}

String? _firstNonBlank(Iterable<String?> values) {
  for (final value in values) {
    if (value != null && value.trim().isNotEmpty) return value;
  }
  return null;
}

String? notificationUrlFromMessage(RemoteMessage message) {
  return _firstNonBlank([
    message.data['destination_url']?.toString(),
    message.data['short_url']?.toString(),
    message.data['url']?.toString(),
    message.data['link']?.toString(),
    message.data['redirect_url']?.toString(),
  ]);
}

String? notificationImageUrlFromMessage(RemoteMessage message) {
  return _firstNonBlank([
    message.data['image_url']?.toString(),
    message.data['image']?.toString(),
    message.notification?.android?.imageUrl,
    message.notification?.apple?.imageUrl,
  ]);
}

Uri? _parseAndValidateImageUrl(String? imageUrl) {
  if (imageUrl == null) return null;
  final trimmed = imageUrl.trim();
  if (trimmed.isEmpty) return null;

  final uri = Uri.tryParse(trimmed);
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
    return null;
  }
  return uri;
}

Future<List<int>?> _fetchImageBytes(
  Uri uri, {
  required HttpClient client,
  int maxBytes = 2 * 1024 * 1024,
}) async {
  final request = await client.getUrl(uri);
  request.followRedirects = false;
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    return null;
  }

  if (response.contentLength > maxBytes) {
    return null;
  }

  final buffer = <int>[];
  await for (final chunk in response) {
    if (buffer.length + chunk.length > maxBytes) {
      return null;
    }
    buffer.addAll(chunk);
  }

  return buffer.isEmpty ? null : buffer;
}

String _resolveImageExtension(Uri uri) {
  if (uri.pathSegments.isNotEmpty && uri.pathSegments.last.contains('.')) {
    final rawExt = uri.pathSegments.last.split('.').last.toLowerCase();
    const validExtensions = {'jpg', 'jpeg', 'png', 'webp', 'gif'};
    if (validExtensions.contains(rawExt)) {
      return rawExt;
    }
  }
  return 'jpg';
}

Future<void> _pruneOldNotificationImages(
  Directory tempDir, {
  int maxFiles = 5,
}) async {
  try {
    final files = <File>[];
    await for (final entity in tempDir.list()) {
      if (entity is File &&
          entity.uri.pathSegments.isNotEmpty &&
          entity.uri.pathSegments.last.startsWith('notif_img_')) {
        files.add(entity);
      }
    }
    if (files.length >= maxFiles) {
      files.sort(
        (a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()),
      );
      final deleteCount = files.length - maxFiles + 1;
      for (var i = 0; i < deleteCount; i++) {
        await files[i].delete();
      }
    }
  } catch (error) {
    dev.log(
      'Failed to prune old notification images',
      name: 'PushNotificationService',
      error: error,
    );
  }
}

@visibleForTesting
Future<void> pruneOldNotificationImagesForTesting(
  Directory tempDir, {
  int maxFiles = 5,
}) => _pruneOldNotificationImages(tempDir, maxFiles: maxFiles);

Future<String> _saveToTempFile(List<int> bytes, Uri uri) async {
  Directory tempDir;
  try {
    tempDir = await getTemporaryDirectory();
  } catch (error) {
    dev.log(
      'Failed to get temporary directory, falling back to system temp',
      name: 'PushNotificationService',
      error: error,
    );
    tempDir = Directory.systemTemp;
  }

  await _pruneOldNotificationImages(tempDir);

  final ext = _resolveImageExtension(uri);
  final fileName = 'notif_img_${DateTime.now().microsecondsSinceEpoch}.$ext';
  final file = File('${tempDir.path}/$fileName');
  await file.writeAsBytes(bytes);
  return file.path;
}

Future<String?> downloadNotificationImage(
  String? imageUrl, {
  Duration timeout = const Duration(seconds: 8),
  int maxBytes = 2 * 1024 * 1024,
  HttpClient? client,
}) async {
  final uri = _parseAndValidateImageUrl(imageUrl);
  if (uri == null) return null;

  final deadline = DateTime.now().add(timeout);
  final httpClient = client ?? (HttpClient()..connectionTimeout = timeout);

  try {
    Future<String?> executeDownload() async {
      final bytes = await _fetchImageBytes(
        uri,
        client: httpClient,
        maxBytes: maxBytes,
      );
      if (bytes == null || bytes.isEmpty) return null;
      if (DateTime.now().isAfter(deadline)) return null;

      return await _saveToTempFile(bytes, uri);
    }

    return await executeDownload().timeout(
      timeout,
      onTimeout: () {
        if (client == null) httpClient.close(force: true);
        return null;
      },
    );
  } catch (error, stackTrace) {
    dev.log(
      'Failed to download notification image: $imageUrl',
      name: 'PushNotificationService',
      error: error,
      stackTrace: stackTrace,
    );
    return null;
  } finally {
    if (client == null) httpClient.close(force: true);
  }
}

NotificationCategory notificationCategoryForUrl(String? url) {
  final uri = url == null ? null : Uri.tryParse(url);
  final firstSegment = uri != null && uri.pathSegments.isNotEmpty
      ? uri.pathSegments.first
      : null;
  if (firstSegment == 'exams' ||
      firstSegment == 'chapters' ||
      firstSegment == 'courses') {
    return NotificationCategory.contents;
  }
  if (firstSegment == 'live' || firstSegment == 'live-classes') {
    return NotificationCategory.live;
  }
  if (firstSegment == 'p' || firstSegment == 'posts') {
    return NotificationCategory.posts;
  }
  return NotificationCategory.other;
}

NotificationPreferenceType? notificationPreferenceForMessage(
  RemoteMessage message,
) {
  final explicitPreference = switch (message.data['notification_category']) {
    'live_class_reminders' => NotificationPreferenceType.liveClassReminders,
    'test_assessment_alerts' => NotificationPreferenceType.testAssessmentAlerts,
    'announcements_updates' => NotificationPreferenceType.announcementsUpdates,
    'achievements_badges' => NotificationPreferenceType.achievementsBadges,
    _ => null,
  };
  if (explicitPreference != null) return explicitPreference;

  // Testpress custom announcements can redirect to any destination.
  if (message.data.containsKey('html_body')) {
    return NotificationPreferenceType.announcementsUpdates;
  }

  // Default live reminders share the chapter-content URL with other alerts.
  final shortUrl = message.data['short_url'];
  final path = shortUrl is String ? Uri.tryParse(shortUrl)?.path : null;
  if (message.data['title'] == 'Reminder' &&
      path != null &&
      _chapterContentPath.hasMatch(path)) {
    return NotificationPreferenceType.liveClassReminders;
  }

  return switch (notificationCategoryForUrl(
    notificationUrlFromMessage(message),
  )) {
    NotificationCategory.contents =>
      NotificationPreferenceType.testAssessmentAlerts,
    NotificationCategory.posts =>
      NotificationPreferenceType.announcementsUpdates,
    NotificationCategory.live => NotificationPreferenceType.liveClassReminders,
    NotificationCategory.other => null,
  };
}

final _chapterContentPath = RegExp(r'^/chapters/[^/]+/[0-9]+/?$');

String notificationChannelIdForUrl(String? url) {
  return notificationCategoryForUrl(url) == NotificationCategory.contents
      ? PushNotificationChannels.contentsId
      : PushNotificationChannels.postsId;
}

int notificationIdForMessage(RemoteMessage message) {
  final rawId =
      message.messageId?.hashCode ??
      DateTime.now().millisecondsSinceEpoch ~/ 1000;
  return rawId & 0x7FFFFFFF;
}

NotificationDetails notificationDetailsForChannel(
  String channelId, {
  String? imageFilePath,
  String? title,
  String? body,
}) {
  final isPosts = channelId == PushNotificationChannels.postsId;
  final channelName = isPosts
      ? PushNotificationChannels.postsName
      : PushNotificationChannels.contentsName;

  final bitmap = imageFilePath != null
      ? FilePathAndroidBitmap(imageFilePath)
      : null;

  final BigPictureStyleInformation? bigPictureStyleInformation = bitmap != null
      ? BigPictureStyleInformation(
          bitmap,
          contentTitle: title,
          summaryText: body,
          hideExpandedLargeIcon: true,
        )
      : null;

  return NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      largeIcon: bitmap,
      styleInformation: bigPictureStyleInformation,
    ),
    iOS: DarwinNotificationDetails(
      attachments: imageFilePath != null
          ? [DarwinNotificationAttachment(imageFilePath)]
          : null,
    ),
  );
}

class PushNotificationService {
  final Ref _ref;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool _localNotificationsInitialized = false;
  Future<void>? _localNotificationsInitFuture;
  String? _pendingDeepLink;
  DateTime? _pendingDeepLinkTimestamp;
  static const Duration _pendingLinkTtl = Duration(minutes: 30);

  PushNotificationService(this._ref);

  /// Clears any pending deep link (e.g. on user logout).
  void clearPendingLink() {
    _pendingDeepLink = null;
    _pendingDeepLinkTimestamp = null;
  }

  @visibleForTesting
  String? get pendingDeepLink => _pendingDeepLink;

  @visibleForTesting
  DateTime? get pendingDeepLinkTimestamp => _pendingDeepLinkTimestamp;

  @visibleForTesting
  void handleDeepLink(String? url) => _handleDeepLink(url);

  @visibleForTesting
  void setPendingDeepLink(String? url, DateTime? timestamp) {
    _pendingDeepLink = url;
    _pendingDeepLinkTimestamp = timestamp;
  }

  /// Flushes and dispatches any valid pending deep link that was queued
  /// while waiting for authentication and settings initialization.
  void flushPendingLink() {
    if (_pendingDeepLink != null) {
      final path = _pendingDeepLink!;
      final timestamp = _pendingDeepLinkTimestamp;
      clearPendingLink();
      if (timestamp != null &&
          DateTime.now().difference(timestamp) <= _pendingLinkTtl) {
        unawaited(_dispatchRoute(path));
      }
    }
  }

  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;

    final messaging = FirebaseMessaging.instance;

    await initializeFirebaseMessaging();

    // 2. Request Notification Permissions (iOS & Android 13+)
    await messaging.requestPermission(alert: true, badge: true, sound: true);

    // 3. Initialize Local Notifications (For Foreground Alerts)
    await _initLocalNotifications();

    // 4. Listen to Foreground Messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      unawaited(_showLocalNotification(message));
    });

    // 5. Listen to Taps when app is in Background (but running)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleDeepLink(_extractUrl(message));
    });

    // 6. Listen to Token Refreshes
    messaging.onTokenRefresh.listen((token) {
      unawaited(_syncDeviceToken(token));
    });

    // 7. Handle App Launches from Terminated State
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleDeepLink(_extractUrl(initialMessage));
    }

    // 8. Initial Token Sync if user is logged in
    final token = await messaging.getToken();
    if (token != null) {
      _syncDeviceToken(token);
    }

    // 9. Flush pending deep link if bootstrap reached authenticated during initialization
    if (_ref.read(bootstrapProvider) == BootstrapState.authenticated) {
      flushPendingLink();
    }
  }

  AppLocalizations _resolveLocalizations() {
    final resolvedCode =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    final supported = LocalizationProvider.supportedLocales.any(
      (l) => l.languageCode == resolvedCode,
    );
    return lookupAppLocalizations(
      supported ? Locale(resolvedCode) : const Locale('en'),
    );
  }

  /// Posts a local notification when a video download completes so tapping it
  /// navigates to [payload] (e.g., `/study/lesson/<id>`).
  Future<void> showDownloadCompleteNotification({
    required String title,
    required String payload,
    required int notificationId,
  }) async {
    try {
      await _initLocalNotifications();
      final l10n = _resolveLocalizations();
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          'downloads',
          l10n.downloadsTitle,
          description: l10n.downloadCompleted,
          importance: Importance.high,
        ),
      );
      if (Platform.isAndroid) {
        // Cancel TPStreamsAndroidPlayer's non-tappable notification (same
        // Java assetId.hashCode) before posting our single tappable one.
        await _localNotifications.cancel(notificationId);
      }
      await _localNotifications.show(
        notificationId,
        title,
        l10n.downloadCompleted,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'downloads',
            l10n.downloadsTitle,
            channelDescription: l10n.downloadCompleted,
            importance: Importance.high,
            priority: Priority.high,
            // Replace TPStreamsAndroidPlayer's non-tappable notification
            // (same assetId.hashCode) in-place without a second alert.
            silent: Platform.isAndroid,
            onlyAlertOnce: true,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: payload,
      );
    } catch (error, stackTrace) {
      _ref
          .read(sentryServiceProvider)
          .captureException(
            error,
            stackTrace: stackTrace,
            level: AppErrorLevel.warning,
            tags: {'action': 'showDownloadCompleteNotification'},
          );
    }
  }

  Future<void> _initLocalNotifications() {
    if (_localNotificationsInitialized) return Future.value();
    return _localNotificationsInitFuture ??= _doInitLocalNotifications()
        .catchError((Object error, StackTrace stackTrace) {
          _localNotificationsInitFuture = null;
          Error.throwWithStackTrace(error, stackTrace);
        });
  }

  Future<void> _doInitLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          _handleDeepLink(response.payload!);
        }
      },
    );

    final launchDetails = await _localNotifications
        .getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _handleDeepLink(launchDetails?.notificationResponse?.payload);
    }

    await _createNotificationChannels(_localNotifications);
    _localNotificationsInitialized = true;
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      final title = notificationTitleFromMessage(message);
      final summary = notificationBodyFromMessage(message);
      final url = _extractUrl(message);

      if (title != null && summary != null) {
        final preference = notificationPreferenceForMessage(message);
        bool isEnabled() =>
            preference == null ||
            _ref.read(notificationPreferencesProvider).isEnabled(preference);
        if (!isEnabled()) return;

        final imageUrl = notificationImageUrlFromMessage(message);
        final imageFilePath = await downloadNotificationImage(imageUrl);
        if (!isEnabled()) return;

        await _localNotifications.show(
          notificationIdForMessage(message),
          title,
          summary,
          notificationDetailsForChannel(
            notificationChannelIdForUrl(url),
            imageFilePath: imageFilePath,
            title: title,
            body: summary,
          ),
          payload: url,
        );
      }
    } catch (error, stackTrace) {
      dev.log(
        'Foreground notification display failed',
        name: 'PushNotificationService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  String? _extractUrl(RemoteMessage message) {
    return notificationUrlFromMessage(message);
  }

  String? _getAppHost() => extractAppHost(_ref.read(instituteSettingsProvider));

  void _handleDeepLink(String? url) {
    if (url == null || url.trim().isEmpty) return;

    final appHost = _getAppHost();
    final isExternal = DeepLinkHandler.isExternalUrl(url, appHost: appHost);
    if (isExternal) {
      unawaited(_dispatchRoute(url));
      return;
    }

    final bootstrapState = _ref.read(bootstrapProvider);

    if (bootstrapState == BootstrapState.authenticated) {
      unawaited(_dispatchRoute(url));
    } else {
      // Check if it is a public auth destination that can bypass authentication
      final candidateRoute = DeepLinkHandler.resolve(url, appHost: appHost);
      if (candidateRoute == '/login' || candidateRoute == '/signup') {
        unawaited(_dispatchRoute(url));
      } else {
        _pendingDeepLink = url;
        _pendingDeepLinkTimestamp = DateTime.now();
      }
    }
  }

  Future<void> _dispatchRoute(String rawUrl) async {
    try {
      await dispatchAppUrl(
        rawUrl: rawUrl,
        router: _ref.read(goRouterProvider),
        settings: _ref.read(instituteSettingsProvider),
        logSource: 'PushNotificationService',
      );
    } catch (error, stackTrace) {
      dev.log(
        'Deep link dispatch failed for $rawUrl',
        name: 'PushNotificationService',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _syncDeviceToken(String token) async {
    final isLoggedIn = _ref.read(authProvider).asData?.value ?? false;
    if (!isLoggedIn) return;

    try {
      final userRepo = await _ref.read(userRepositoryProvider.future);
      String hardwareId = token.hashCode.toString();
      try {
        final deviceInfo = DeviceInfoPlugin();
        if (Platform.isAndroid) {
          final androidInfo = await deviceInfo.androidInfo;
          hardwareId = androidInfo.id;
        } else if (Platform.isIOS) {
          final iosInfo = await deviceInfo.iosInfo;
          hardwareId = iosInfo.identifierForVendor ?? token.hashCode.toString();
        }
      } catch (error) {
        dev.log(
          'Failed to read device info, falling back to token hash',
          name: 'PushNotificationService',
          error: error,
        );
      }
      await userRepo.registerDeviceToken(token, hardwareId);
    } catch (error) {
      dev.log(
        'Failed to sync device token',
        name: 'PushNotificationService',
        error: error,
      );
    }
  }
}

@Riverpod(keepAlive: true)
PushNotificationService pushNotificationService(
  PushNotificationServiceRef ref,
) {
  final service = PushNotificationService(ref);

  // Sync token whenever the user logs in
  ref.listen(userProvider, (previous, next) async {
    final user = next.valueOrNull;
    if (user != null) {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        unawaited(service._syncDeviceToken(token));
      }
    }
  });

  // Replay pending deep link once bootstrap transitions to authenticated
  ref.listen<BootstrapState>(bootstrapProvider, (_, next) {
    if (next == BootstrapState.authenticated) {
      service.flushPendingLink();
    }
  });

  // Clear any pending deep link when an active user logs out
  ref.listen(authProvider, (previous, next) {
    final wasLoggedIn = previous?.valueOrNull ?? false;
    final isLoggedIn = next.valueOrNull ?? false;
    if (wasLoggedIn && !isLoggedIn) {
      service.clearPendingLink();
    }
  });

  return service;
}
