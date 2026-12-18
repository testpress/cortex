import 'package:background_downloader/background_downloader.dart' as bg;
import 'package:core/data/services/downloads_service.dart';
import 'package:core/data/services/sentry_service.dart';
import 'package:core/network/file_downloader.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tpstreams_player_sdk/tpstreams_player_sdk.dart';

class _FakeTPStreamsDownloadManager extends Fake
    implements TPStreamsDownloadManager {
  final List<(String, String?, Map<String, String>?, String?)> startCalls = [];
  Object? errorToThrow;

  @override
  Stream<List<DownloadAsset>> get downloadsStream => const Stream.empty();

  @override
  Future<void> startDownload(
    String assetId, [
    String? accessToken,
    Map<String, String>? metadata,
    String? resolution,
  ]) async {
    if (errorToThrow != null) throw errorToThrow!;
    startCalls.add((assetId, accessToken, metadata, resolution));
  }
}

class _FakeSentryService extends Fake implements SentryService {
  final List<Object> capturedExceptions = [];

  @override
  Future<void> captureException(
    dynamic exception, {
    dynamic stackTrace,
    dynamic hint,
    dynamic level,
    Map<String, dynamic>? contexts,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {
    capturedExceptions.add(exception as Object);
  }
}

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

  DownloadsService createService({
    TPStreamsDownloadManager? downloadManager,
    SentryService? sentryService,
  }) {
    return DownloadsService(
      FileDownloader(authenticatedDio: Dio()),
      sentryService ?? SentryService(),
      downloadManager: downloadManager,
    );
  }

  group('DownloadsService notification tap handling', () {
    test('buffers notification tap when no listener is subscribed', () {
      final service = createService();
      addTearDown(service.dispose);

      final task = bg.DownloadTask(
        taskId: 'pdf_101',
        url: 'https://example.com/file.pdf',
      );
      service.handleNotificationTap(task, bg.NotificationType.complete);

      expect(
        service.consumePendingNotificationTap(),
        const DownloadNotificationTap(
          taskId: 'pdf_101',
          notificationType: bg.NotificationType.complete,
        ),
      );
      expect(service.consumePendingNotificationTap(), isNull);
    });

    test('clearPendingNotificationTap discards buffered tap', () {
      final service = createService();
      addTearDown(service.dispose);

      final task = bg.DownloadTask(
        taskId: 'att_202',
        url: 'https://example.com/file.pdf',
      );
      service.handleNotificationTap(task, bg.NotificationType.running);
      service.clearPendingNotificationTap();

      expect(service.consumePendingNotificationTap(), isNull);
    });

    test('emits tap events to active listeners without buffering', () async {
      final service = createService();
      addTearDown(service.dispose);

      final events = <DownloadNotificationTap>[];
      final sub = service.notificationTaps.listen(events.add);
      addTearDown(sub.cancel);

      final task = bg.DownloadTask(
        taskId: 'pdf_303',
        url: 'https://example.com/file.pdf',
      );
      service.handleNotificationTap(task, bg.NotificationType.running);
      service.handleNotificationTap(task, bg.NotificationType.complete);
      await pumpEventQueue();

      expect(events, [
        const DownloadNotificationTap(
          taskId: 'pdf_303',
          notificationType: bg.NotificationType.running,
        ),
        const DownloadNotificationTap(
          taskId: 'pdf_303',
          notificationType: bg.NotificationType.complete,
        ),
      ]);
      expect(service.consumePendingNotificationTap(), isNull);
    });
  });

  group('DownloadsService video downloads', () {
    test(
      'startVideoDownload delegates to TPStreamsDownloadManager with metadata',
      () async {
        final manager = _FakeTPStreamsDownloadManager();
        final sentry = _FakeSentryService();
        final service = createService(
          downloadManager: manager,
          sentryService: sentry,
        );
        addTearDown(service.dispose);

        await service.startVideoDownload(
          'asset-123',
          metadata: {'course': 'Physics', 'chapter': 'Kinematics'},
        );

        expect(manager.startCalls, hasLength(1));
        expect(manager.startCalls.single.$1, 'asset-123');
        expect(manager.startCalls.single.$2, isNull);
        expect(manager.startCalls.single.$3, {
          'course': 'Physics',
          'chapter': 'Kinematics',
        });
        expect(manager.startCalls.single.$4, isNull);
        expect(sentry.capturedExceptions, isEmpty);
      },
    );

    test(
      'startVideoDownload captures exception in Sentry and rethrows',
      () async {
        final manager = _FakeTPStreamsDownloadManager()
          ..errorToThrow = StateError('SDK error');
        final sentry = _FakeSentryService();
        final service = createService(
          downloadManager: manager,
          sentryService: sentry,
        );
        addTearDown(service.dispose);

        await expectLater(
          service.startVideoDownload('asset-123'),
          throwsA(isA<StateError>()),
        );
        expect(sentry.capturedExceptions, hasLength(1));
      },
    );
  });
}
