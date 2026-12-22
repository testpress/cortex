import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:core/screens/bp_elearn_announcements/announcements_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAnnouncementsDataSource extends MockDataSource {
  _FakeAnnouncementsDataSource({
    required this.onList,
    required this.onDetail,
    required this.onMarkRead,
  });

  final Future<PaginatedResponseDto<AnnouncementSummary>> Function(int page)
  onList;
  final Future<AnnouncementDetail> Function(String id) onDetail;
  final Future<void> Function(String id) onMarkRead;

  @override
  Future<PaginatedResponseDto<AnnouncementSummary>> getStudentAnnouncements({
    int page = 1,
  }) => onList(page);

  @override
  Future<AnnouncementDetail> getStudentAnnouncement(String id) => onDetail(id);

  @override
  Future<void> markStudentAnnouncementRead(String id) => onMarkRead(id);
}

void main() {
  setUpAll(() async {
    await LocalizationProvider.initializeDateFormatting();
  });

  Widget buildTestApp({required DataSource dataSource}) {
    return ProviderScope(
      overrides: [dataSourceProvider.overrideWithValue(dataSource)],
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
                pageRouteBuilder:
                    <T>(RouteSettings settings, WidgetBuilder builder) =>
                        PageRouteBuilder<T>(
                          settings: settings,
                          pageBuilder: (_, _, _) => builder(context),
                        ),
                home: const AnnouncementsScreen(),
              );
            },
          ),
        ),
      ),
    );
  }

  group('AnnouncementsScreen', () {
    testWidgets('renders table columns, formatted date, and View action', (
      tester,
    ) async {
      final dataSource = _FakeAnnouncementsDataSource(
        onList: (page) async => PaginatedResponseDto<AnnouncementSummary>(
          count: 1,
          results: const [
            AnnouncementSummary(
              id: 'a1',
              subject: 'NIFT ENTRANCE EXAM 2027',
              createdAt: '2026-10-22 10:18:31',
              read: false,
            ),
          ],
        ),
        onDetail: (id) async => const AnnouncementDetail(
          id: 'a1',
          subject: 'NIFT ENTRANCE EXAM 2027',
          createdAt: '2026-10-22 10:18:31',
          read: true,
          message: 'VIEW',
        ),
        onMarkRead: (_) async {},
      );

      await tester.pumpWidget(buildTestApp(dataSource: dataSource));
      await tester.pumpAndSettle();

      expect(find.text('Announcements'), findsOneWidget);
      expect(find.text('S.No.'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Subject'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('22 Oct 2026'), findsOneWidget);
      expect(find.text('NIFT ENTRANCE EXAM 2027'), findsOneWidget);
      expect(find.text('View'), findsOneWidget);

      final viewTarget = tester.getSize(
        find.bySemanticsLabel('View NIFT ENTRANCE EXAM 2027'),
      );
      expect(viewTarget.width, greaterThanOrEqualTo(48));
      expect(viewTarget.height, greaterThanOrEqualTo(48));
    });

    testWidgets('renders No Announcement when results list is empty', (
      tester,
    ) async {
      final dataSource = _FakeAnnouncementsDataSource(
        onList: (_) async =>
            PaginatedResponseDto<AnnouncementSummary>(count: 0, results: []),
        onDetail: (_) async => throw UnimplementedError(),
        onMarkRead: (_) async {},
      );

      await tester.pumpWidget(buildTestApp(dataSource: dataSource));
      await tester.pumpAndSettle();

      expect(find.text('No Announcement'), findsOneWidget);
    });

    testWidgets('supports numbered pagination with 48dp touch targets', (
      tester,
    ) async {
      final requestedPages = <int>[];
      final dataSource = _FakeAnnouncementsDataSource(
        onList: (page) async {
          requestedPages.add(page);
          return PaginatedResponseDto<AnnouncementSummary>(
            count: 20,
            next: page == 1
                ? 'https://example.test/api/v3/student-announcements/?page=2'
                : null,
            results: List.generate(
              10,
              (index) => AnnouncementSummary(
                id: 'id-$page-$index',
                subject: 'Notice Page $page #$index',
                createdAt: '2026-10-22 10:18:31',
                read: false,
              ),
            ),
          );
        },
        onDetail: (_) async => throw UnimplementedError(),
        onMarkRead: (_) async {},
      );

      await tester.pumpWidget(buildTestApp(dataSource: dataSource));
      await tester.pumpAndSettle();

      expect(find.text('Notice Page 1 #0'), findsOneWidget);
      expect(
        tester.getSize(find.bySemanticsLabel('Page 2')).height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.bySemanticsLabel('Page 2'));
      await tester.pumpAndSettle();

      expect(requestedPages, [1, 2]);
      expect(find.text('Notice Page 2 #0'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
    });

    testWidgets(
      'opens detail modal with plain-text URL, retries markRead on reopen, and refreshes list',
      (tester) async {
        var listCalls = 0;
        var markReadCalls = 0;
        final dataSource = _FakeAnnouncementsDataSource(
          onList: (_) async {
            listCalls += 1;
            return PaginatedResponseDto<AnnouncementSummary>(
              count: 1,
              results: const [
                AnnouncementSummary(
                  id: 'a1',
                  subject: 'NIFT ENTRANCE EXAM 2027',
                  createdAt: '2026-10-22 10:18:31',
                  read: false,
                ),
              ],
            );
          },
          onDetail: (id) async => AnnouncementDetail(
            id: id,
            subject: 'NIFT ENTRANCE EXAM 2027',
            createdAt: '2026-10-22 10:18:31',
            read: false,
            message:
                '<p>VIEW :<br><a href="https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg">https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg</a></p>',
          ),
          onMarkRead: (_) async {
            markReadCalls += 1;
            if (markReadCalls == 1) {
              throw const ApiException('network_error');
            }
          },
        );

        await tester.pumpWidget(buildTestApp(dataSource: dataSource));
        await tester.pumpAndSettle();
        expect(listCalls, 1);

        await tester.tap(find.text('View'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'VIEW :\nhttps://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg',
          ),
          findsOneWidget,
        );
        expect(markReadCalls, 1);
        expect(listCalls, 1);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('View'));
        await tester.pumpAndSettle();
        expect(markReadCalls, 2);
        expect(listCalls, 2);
      },
    );

    testWidgets(
      'detail modal stays compact while loading before data arrives',
      (tester) async {
        final detailCompleter = Completer<AnnouncementDetail>();
        final dataSource = _FakeAnnouncementsDataSource(
          onList: (_) async => PaginatedResponseDto<AnnouncementSummary>(
            count: 1,
            results: const [
              AnnouncementSummary(
                id: 'a1',
                subject: 'VITEEE 2027',
                createdAt: '2026-10-22 10:18:31',
                read: true,
              ),
            ],
          ),
          onDetail: (_) => detailCompleter.future,
          onMarkRead: (_) async {},
        );

        await tester.pumpWidget(buildTestApp(dataSource: dataSource));
        await tester.pumpAndSettle();

        await tester.tap(find.text('View'));
        await tester.pump();
        await tester.pump();

        final dialogCard = find
            .ancestor(
              of: find.byType(AppLoadingIndicator),
              matching: find.byType(DecoratedBox),
            )
            .first;
        expect(tester.getSize(dialogCard).height, lessThan(220));

        detailCompleter.complete(
          const AnnouncementDetail(
            id: 'a1',
            subject: 'VITEEE 2027',
            createdAt: '2026-10-22 10:18:31',
            read: true,
            message: 'Test body',
          ),
        );
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'retries markRead on reopen via post-frame path when detail remains cached',
      (tester) async {
        var listCalls = 0;
        var detailCalls = 0;
        var markReadCalls = 0;
        final dataSource = _FakeAnnouncementsDataSource(
          onList: (_) async {
            listCalls += 1;
            return PaginatedResponseDto<AnnouncementSummary>(
              count: 1,
              results: const [
                AnnouncementSummary(
                  id: 'a1',
                  subject: 'NIFT ENTRANCE EXAM 2027',
                  createdAt: '2026-10-22 10:18:31',
                  read: false,
                ),
              ],
            );
          },
          onDetail: (id) async {
            detailCalls += 1;
            return AnnouncementDetail(
              id: id,
              subject: 'NIFT ENTRANCE EXAM 2027',
              createdAt: '2026-10-22 10:18:31',
              read: false,
              message: 'Cached body',
            );
          },
          onMarkRead: (_) async {
            markReadCalls += 1;
            if (markReadCalls == 1) {
              throw const ApiException('network_error');
            }
          },
        );

        final container = ProviderContainer(
          overrides: [dataSourceProvider.overrideWithValue(dataSource)],
        );
        addTearDown(container.dispose);

        // Keep detail provider alive across modal close/reopen.
        final sub = container.listen(
          announcementDetailProvider(id: 'a1'),
          (_, _) {},
        );
        addTearDown(sub.close);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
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
                      pageRouteBuilder:
                          <T>(RouteSettings settings, WidgetBuilder builder) =>
                              PageRouteBuilder<T>(
                                settings: settings,
                                pageBuilder: (_, _, _) => builder(context),
                              ),
                      home: const AnnouncementsScreen(),
                    );
                  },
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(listCalls, 1);

        await tester.tap(find.text('View'));
        await tester.pumpAndSettle();
        expect(detailCalls, 1);
        expect(markReadCalls, 1);
        expect(listCalls, 1);

        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('View'));
        await tester.pumpAndSettle();
        expect(detailCalls, 1);
        expect(markReadCalls, 2);
        expect(listCalls, 2);
      },
    );
  });
}
