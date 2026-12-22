import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_api_service.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_exam_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeBPElearnRepository extends BPElearnExamRepository {
  _FakeBPElearnRepository({
    required this.onList,
    required this.onDetail,
    required this.onMarkRead,
  }) : super(BPElearnExamApiService(Dio(), apiKey: 'test-key'));

  final Future<AnnouncementPage> Function(int page) onList;
  final Future<AnnouncementDetail> Function(String id) onDetail;
  final Future<void> Function(String id) onMarkRead;

  @override
  Future<AnnouncementPage> getAnnouncements({
    required String studentNo,
    int page = 1,
    int length = 10,
    int days = 90,
  }) => onList(page);

  @override
  Future<AnnouncementDetail> getAnnouncementDetail({
    required String studentNo,
    required String id,
  }) => onDetail(id);

  @override
  Future<void> markAnnouncementRead({
    required String studentNo,
    required String id,
  }) => onMarkRead(id);
}

void main() {
  setUpAll(() async {
    await LocalizationProvider.initializeDateFormatting();
  });

  List<Override> baseOverrides(BPElearnExamRepository repository) => [
    userProvider.overrideWith(
      (ref) => Stream.value(
        const UsersTableData(
          id: '1',
          name: 'Student',
          username: '698547',
          email: 'student@example.com',
        ),
      ),
    ),
    bPElearnExamRepositoryProvider.overrideWithValue(repository),
  ];

  Widget buildTestApp({required BPElearnExamRepository repository}) {
    return ProviderScope(
      overrides: baseOverrides(repository),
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
      final repository = _FakeBPElearnRepository(
        onList: (page) async => const AnnouncementPage(
          total: 1,
          unread: 1,
          page: 1,
          pages: 1,
          length: 10,
          from: 1,
          to: 1,
          items: [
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

      await tester.pumpWidget(buildTestApp(repository: repository));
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

    testWidgets('renders No Announcement when items list is empty', (
      tester,
    ) async {
      final repository = _FakeBPElearnRepository(
        onList: (_) async => const AnnouncementPage(items: [], pages: 0),
        onDetail: (_) async => throw UnimplementedError(),
        onMarkRead: (_) async {},
      );

      await tester.pumpWidget(buildTestApp(repository: repository));
      await tester.pumpAndSettle();

      expect(find.text('No Announcement'), findsOneWidget);
    });

    testWidgets('supports numbered pagination with 48dp touch targets', (
      tester,
    ) async {
      final requestedPages = <int>[];
      final repository = _FakeBPElearnRepository(
        onList: (page) async {
          requestedPages.add(page);
          return AnnouncementPage(
            total: 20,
            page: page,
            pages: 2,
            length: 10,
            from: ((page - 1) * 10) + 1,
            to: page * 10,
            items: List.generate(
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

      await tester.pumpWidget(buildTestApp(repository: repository));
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
        final repository = _FakeBPElearnRepository(
          onList: (_) async {
            listCalls += 1;
            return const AnnouncementPage(
              total: 1,
              page: 1,
              pages: 1,
              length: 10,
              from: 1,
              to: 1,
              items: [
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

        await tester.pumpWidget(buildTestApp(repository: repository));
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
        final repository = _FakeBPElearnRepository(
          onList: (_) async => const AnnouncementPage(
            total: 1,
            page: 1,
            pages: 1,
            length: 10,
            from: 1,
            to: 1,
            items: [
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

        await tester.pumpWidget(buildTestApp(repository: repository));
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
        final repository = _FakeBPElearnRepository(
          onList: (_) async {
            listCalls += 1;
            return const AnnouncementPage(
              total: 1,
              page: 1,
              pages: 1,
              length: 10,
              from: 1,
              to: 1,
              items: [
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
          overrides: baseOverrides(repository),
        );
        addTearDown(container.dispose);

        final sub = container.listen(
          bPElearnAnnouncementDetailProvider(id: 'a1'),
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

    testWidgets(
      'renders localized error message instead of raw exception text',
      (tester) async {
        final cases = <(ApiException error, String expectedMessage)>[
          (
            const ApiException(
              'missing_api_key',
              type: ApiErrorType.unauthorized,
            ),
            'Your session has expired. Please sign in again.',
          ),
          (
            const ApiException('Forbidden', type: ApiErrorType.forbidden),
            'Your session has expired. Please sign in again.',
          ),
          (
            const ApiException('Server down', type: ApiErrorType.serverError),
            'The server is having trouble. Please try again later.',
          ),
          (
            const ApiException('Missing', type: ApiErrorType.notFound),
            'Failed to load data. Please check your connection and try again.',
          ),
        ];

        for (final testCase in cases) {
          final repository = _FakeBPElearnRepository(
            onList: (_) async => throw testCase.$1,
            onDetail: (_) async => throw UnimplementedError(),
            onMarkRead: (_) async {},
          );

          await tester.pumpWidget(buildTestApp(repository: repository));
          await tester.pumpAndSettle();

          expect(find.text(testCase.$1.message), findsNothing);
          expect(find.text(testCase.$2), findsOneWidget);
        }
      },
    );
  });
}
