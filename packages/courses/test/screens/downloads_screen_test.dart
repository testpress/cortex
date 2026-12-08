import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDownloadsRepository extends Fake implements DownloadsRepository {
  final List<DownloadItem> items;

  _FakeDownloadsRepository(this.items);

  @override
  Stream<List<DownloadItem>> watchAllDownloads() => Stream.value(items);

  @override
  Future<void> synchronize() async {}
}

void main() {
  final sampleItems = [
    const DownloadItem(
      id: 'vid-1',
      title: 'Sample Video',
      course: 'Course A',
      chapter: 'Chapter 1',
      sizeInBytes: 1024,
      downloadedDate: '2026-01-01T00:00:00Z',
      type: DownloadType.video,
      status: DownloadStatus.completed,
      progress: 100,
    ),
    const DownloadItem(
      id: 'att-1',
      title: 'Sample Attachment PDF',
      course: 'Course A',
      chapter: 'Chapter 1',
      sizeInBytes: 2048,
      downloadedDate: '2026-01-01T00:00:00Z',
      type: DownloadType.attachment,
      status: DownloadStatus.completed,
      progress: 100,
      fileType: 'PDF',
    ),
  ];

  Widget wrap(Widget child) {
    return ProviderScope(
      overrides: [
        downloadsRepositoryProvider.overrideWith(
          (ref) async => _FakeDownloadsRepository(sampleItems),
        ),
      ],
      child: DesignProvider(
        config: DesignConfig.defaults(),
        child: LocalizationProvider(
          child: Builder(
            builder: (context) {
              final locale = LocalizationProvider.of(context).locale;
              return WidgetsApp(
                color: const Color(0xFFFFFFFF),
                locale: locale,
                localizationsDelegates: LocalizationProvider.delegates,
                pageRouteBuilder: <T>(settings, builder) => AppRoute<T>(
                  page: builder(context),
                  settings: settings,
                ),
                home: child,
              );
            },
          ),
        ),
      ),
    );
  }

  group('DownloadsScreen initialTab', () {
    testWidgets('defaults to Videos tab when initialTab is omitted', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const DownloadsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Sample Video'), findsOneWidget);
      expect(find.text('Sample Attachment PDF'), findsNothing);
    });

    testWidgets('shows Attachments tab when initialTab is attachment', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(const DownloadsScreen(initialTab: DownloadType.attachment)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sample Attachment PDF'), findsOneWidget);
      expect(find.text('Sample Video'), findsNothing);
    });

    testWidgets('back button navigates to /home when there is nothing to pop', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/downloads',
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, __) => const SizedBox(key: Key('home')),
          ),
          GoRoute(
            path: '/downloads',
            builder: (_, __) => const DownloadsScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            downloadsRepositoryProvider.overrideWith(
              (ref) async => _FakeDownloadsRepository(sampleItems),
            ),
          ],
          child: DesignProvider(
            config: DesignConfig.defaults(),
            child: LocalizationProvider(
              child: Builder(
                builder: (context) {
                  final locale = LocalizationProvider.of(context).locale;
                  return WidgetsApp.router(
                    color: const Color(0xFFFFFFFF),
                    locale: locale,
                    localizationsDelegates: LocalizationProvider.delegates,
                    routerConfig: router,
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home')), findsOneWidget);
    });
  });
}
