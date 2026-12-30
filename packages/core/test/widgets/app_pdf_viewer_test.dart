import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoopSentryService extends SentryService {
  @override
  Future<void> captureException(
    dynamic exception, {
    Map<String, dynamic>? contexts,
    AppErrorLevel? level,
    dynamic stackTrace,
    Map<String, String>? tags,
    bool bypassFilter = false,
  }) async {}
}

class _StubFileDownloader extends FileDownloader {
  _StubFileDownloader() : super(authenticatedDio: Dio());

  final Uint8List payload = Uint8List.fromList(
    utf8.encode('%PDF-1.4\n${'A' * 1500}\n%%EOF'),
  );

  @override
  Future<String> downloadToPath({
    required String url,
    required String savePath,
    CancelToken? cancelToken,
    void Function(int count, int total)? onReceiveProgress,
    bool requireAuth = false,
  }) async {
    final file = File(savePath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(payload);
    return savePath;
  }
}

class _SpyReadOnlyPdfCacheService extends ReadOnlyPdfCacheService {
  _SpyReadOnlyPdfCacheService({
    required super.fileDownloader,
    required super.sentryService,
    required super.checkInternet,
    required super.cacheRootDirProvider,
  });

  final Completer<void> loadCompleted = Completer<void>();

  @override
  Future<Uint8List> getOrFetchPdfBytes({
    required String lessonId,
    required String url,
  }) async {
    try {
      return await super.getOrFetchPdfBytes(lessonId: lessonId, url: url);
    } finally {
      if (!loadCompleted.isCompleted) {
        loadCompleted.complete();
      }
    }
  }
}

void main() {
  const connectivityChannel = MethodChannel(
    'dev.fluttercommunity.plus/connectivity',
  );

  late Directory tempRoot;
  late _StubFileDownloader fileDownloader;
  late bool isOnline;

  Widget wrapViewer(Widget child, ReadOnlyPdfCacheService cacheService) {
    return ProviderScope(
      overrides: [
        userProvider.overrideWith((ref) => Stream.value(null)),
        sentryServiceProvider.overrideWithValue(_NoopSentryService()),
        readOnlyPdfCacheServiceProvider.overrideWithValue(cacheService),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return WidgetsApp(
                color: const Color(0xFF000000),
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
                pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
                  settings: settings,
                  pageBuilder: (ctx, anim1, anim2) => builder(ctx),
                ),
                home: child,
              );
            },
          ),
        ),
      ),
    );
  }

  setUp(() async {
    tempRoot = await Directory.systemTemp.createTemp('app_pdf_viewer_test');
    fileDownloader = _StubFileDownloader();
    isOnline = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          connectivityChannel,
          (call) async => isOnline ? ['wifi'] : ['none'],
        );
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, null);
    if (await tempRoot.exists()) {
      await tempRoot.delete(recursive: true);
    }
  });

  group('AppPdfViewer.readOnly offline behavior', () {
    testWidgets(
      'renders cached Read-Only PDF when device is offline without hitting network gate',
      (tester) async {
        const onlineUrl =
            'https://cdn.example.com/courses/10/notes.pdf?Expires=100';
        const offlineUrl =
            'https://cdn.example.com/courses/10/notes.pdf?Expires=999';

        // Seed cache while online.
        final seedService = ReadOnlyPdfCacheService(
          fileDownloader: fileDownloader,
          sentryService: _NoopSentryService(),
          checkInternet: () async => true,
          cacheRootDirProvider: () async => tempRoot,
        );
        await tester.runAsync(
          () => seedService.getOrFetchPdfBytes(lessonId: '701', url: onlineUrl),
        );

        // Switch device offline (connectivity plugin + cache checkInternet both offline).
        isOnline = false;
        final offlineService = _SpyReadOnlyPdfCacheService(
          fileDownloader: fileDownloader,
          sentryService: _NoopSentryService(),
          checkInternet: () async => false,
          cacheRootDirProvider: () async => tempRoot,
        );

        Uint8List? renderedBytes;
        await tester.pumpWidget(
          wrapViewer(
            AppPdfViewer.readOnly(
              url: offlineUrl,
              readOnlyLessonId: '701',
              readOnlyViewerBuilder: (bytes) {
                renderedBytes = bytes;
                return const SizedBox(key: ValueKey('readonly_viewer_ready'));
              },
            ),
            offlineService,
          ),
        );

        await tester.runAsync(() => offlineService.loadCompleted.future);
        await tester.pump();

        expect(renderedBytes, fileDownloader.payload);
        expect(
          find.byKey(const ValueKey('readonly_viewer_ready')),
          findsOneWidget,
        );
        expect(find.byType(AppErrorView), findsNothing);
      },
    );

    testWidgets(
      'shows offline error view when uncached Read-Only PDF is opened offline',
      (tester) async {
        isOnline = false;
        final offlineService = _SpyReadOnlyPdfCacheService(
          fileDownloader: fileDownloader,
          sentryService: _NoopSentryService(),
          checkInternet: () async => false,
          cacheRootDirProvider: () async => tempRoot,
        );

        await tester.pumpWidget(
          wrapViewer(
            AppPdfViewer.readOnly(
              url: 'https://cdn.example.com/courses/10/uncached.pdf',
              readOnlyLessonId: '702',
              readOnlyViewerBuilder: (_) =>
                  const SizedBox(key: ValueKey('readonly_viewer_ready')),
            ),
            offlineService,
          ),
        );

        await tester.runAsync(() => offlineService.loadCompleted.future);
        await tester.pump();
        await tester.pump();

        expect(
          find.byKey(const ValueKey('readonly_viewer_ready')),
          findsNothing,
        );
        expect(find.byType(AppErrorView), findsOneWidget);
        expect(find.text('Connection Error'), findsOneWidget);
      },
    );
  });
}
