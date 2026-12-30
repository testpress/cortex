import 'dart:convert';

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

class _StubReadOnlyPdfCacheService extends ReadOnlyPdfCacheService {
  _StubReadOnlyPdfCacheService({this.bytesToReturn, this.errorToThrow})
    : super(
        fileDownloader: FileDownloader(authenticatedDio: Dio()),
        sentryService: _NoopSentryService(),
      );

  final Uint8List? bytesToReturn;
  final Object? errorToThrow;
  int calls = 0;

  @override
  Future<Uint8List> getOrFetchPdfBytes({
    required String lessonId,
    required String url,
  }) async {
    calls++;
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return bytesToReturn!;
  }
}

void main() {
  const connectivityChannel = MethodChannel(
    'dev.fluttercommunity.plus/connectivity',
  );
  final samplePdfBytes = Uint8List.fromList(
    utf8.encode('%PDF-1.4\n${'A' * 1500}\n%%EOF'),
  );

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

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          connectivityChannel,
          (call) async => ['none'],
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(connectivityChannel, null);
  });

  group('AppPdfViewer.readOnly offline behavior', () {
    testWidgets(
      'renders cached Read-Only PDF when device is offline without hitting network gate',
      (tester) async {
        final stubCache = _StubReadOnlyPdfCacheService(
          bytesToReturn: samplePdfBytes,
        );
        Uint8List? renderedBytes;

        await tester.pumpWidget(
          wrapViewer(
            AppPdfViewer.readOnly(
              url: 'https://cdn.example.com/courses/10/notes.pdf?Expires=999',
              readOnlyLessonId: '701',
              readOnlyViewerBuilder: (bytes) {
                renderedBytes = bytes;
                return const SizedBox(key: ValueKey('readonly_viewer_ready'));
              },
            ),
            stubCache,
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(stubCache.calls, 1);
        expect(renderedBytes, samplePdfBytes);
        expect(
          find.byKey(const ValueKey('readonly_viewer_ready')),
          findsOneWidget,
        );
        expect(find.byType(AppErrorView), findsNothing);
      },
    );

    testWidgets(
      'shows offline error view when uncached Read-Only PDF fails offline',
      (tester) async {
        final stubCache = _StubReadOnlyPdfCacheService(
          errorToThrow: const ApiException(
            'No Internet Connection',
            type: ApiErrorType.noInternet,
          ),
        );

        await tester.pumpWidget(
          wrapViewer(
            AppPdfViewer.readOnly(
              url: 'https://cdn.example.com/courses/10/uncached.pdf',
              readOnlyLessonId: '702',
              readOnlyViewerBuilder: (_) =>
                  const SizedBox(key: ValueKey('readonly_viewer_ready')),
            ),
            stubCache,
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(stubCache.calls, 1);
        expect(
          find.byKey(const ValueKey('readonly_viewer_ready')),
          findsNothing,
        );
        expect(find.byType(AppErrorView), findsOneWidget);
        expect(find.text('Connection Error'), findsOneWidget);
      },
    );

    testWidgets(
      'blocks standard network viewer via hasInternetConnection gate when offline',
      (tester) async {
        final stubCache = _StubReadOnlyPdfCacheService();

        await tester.pumpWidget(
          wrapViewer(
            const AppPdfViewer.network(
              url: 'https://cdn.example.com/courses/10/network.pdf',
            ),
            stubCache,
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(stubCache.calls, 0);
        expect(find.byType(AppErrorView), findsOneWidget);
        expect(find.text('Connection Error'), findsOneWidget);
      },
    );
  });
}
