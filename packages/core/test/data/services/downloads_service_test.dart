import 'package:background_downloader/background_downloader.dart' as bg;
import 'package:core/data/services/downloads_service.dart';
import 'package:core/data/services/sentry_service.dart';
import 'package:core/network/file_downloader.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.bbflight.background_downloader');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => null);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  DownloadsService createService() {
    return DownloadsService(
      FileDownloader(authenticatedDio: Dio()),
      SentryService(),
    );
  }

  group('DownloadsService notification tap handling', () {
    test('buffers notification tap when no listener is subscribed', () {
      final service = createService();
      addTearDown(service.dispose);

      final task = bg.DownloadTask(url: 'https://example.com/file.pdf');
      service.handleNotificationTap(task, bg.NotificationType.complete);

      expect(
        service.consumePendingNotificationTap(),
        bg.NotificationType.complete,
      );
      expect(service.consumePendingNotificationTap(), isNull);
    });

    test('clearPendingNotificationTap discards buffered tap', () {
      final service = createService();
      addTearDown(service.dispose);

      final task = bg.DownloadTask(url: 'https://example.com/file.pdf');
      service.handleNotificationTap(task, bg.NotificationType.running);
      service.clearPendingNotificationTap();

      expect(service.consumePendingNotificationTap(), isNull);
    });

    test('emits tap events to active listeners without buffering', () async {
      final service = createService();
      addTearDown(service.dispose);

      final events = <bg.NotificationType>[];
      final sub = service.notificationTaps.listen(events.add);
      addTearDown(sub.cancel);

      final task = bg.DownloadTask(url: 'https://example.com/file.pdf');
      service.handleNotificationTap(task, bg.NotificationType.running);
      service.handleNotificationTap(task, bg.NotificationType.complete);
      await pumpEventQueue();

      expect(events, [
        bg.NotificationType.running,
        bg.NotificationType.complete,
      ]);
      expect(service.consumePendingNotificationTap(), isNull);
    });
  });
}
