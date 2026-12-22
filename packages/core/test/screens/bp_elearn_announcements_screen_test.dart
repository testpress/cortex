import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_announcement_api_service.dart';
import 'package:core/data/integrations/bp_elearn/bp_elearn_announcement_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAnnouncementApiService extends BPElearnAnnouncementApiService {
  _FakeAnnouncementApiService({
    required this.onList,
    required this.onDetail,
    required this.onMarkRead,
  }) : super(Dio(), apiKey: 'test-key');

  final Future<BPElearnAnnouncementListResponseDto> Function(int page) onList;
  final Future<BPElearnAnnouncementDetailDto> Function(String id) onDetail;
  final Future<bool> Function(String id) onMarkRead;

  @override
  Future<BPElearnAnnouncementListResponseDto> fetchAnnouncements({
    required String studentNo,
    int page = 1,
    int length = 10,
    int days = 90,
    int unread = 0,
  }) => onList(page);

  @override
  Future<BPElearnAnnouncementDetailDto> fetchAnnouncementDetail({
    required String studentNo,
    required String id,
  }) => onDetail(id);

  @override
  Future<bool> markAnnouncementRead({
    required String studentNo,
    required String id,
  }) => onMarkRead(id);
}

void main() {
  setUpAll(() async {
    await LocalizationProvider.initializeDateFormatting();
  });

  Widget buildTestApp({required BPElearnAnnouncementApiService apiService}) {
    final repository = BPElearnAnnouncementRepository(apiService);
    return ProviderScope(
      overrides: [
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
        bPElearnAnnouncementRepositoryProvider.overrideWithValue(repository),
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
                pageRouteBuilder:
                    <T>(RouteSettings settings, WidgetBuilder builder) =>
                        PageRouteBuilder<T>(
                          settings: settings,
                          pageBuilder: (_, _, _) => builder(context),
                        ),
                home: const BPElearnAnnouncementsScreen(),
              );
            },
          ),
        ),
      ),
    );
  }

  group('BPElearnAnnouncementsScreen', () {
    testWidgets('renders table columns, formatted date, and View action', (
      tester,
    ) async {
      final apiService = _FakeAnnouncementApiService(
        onList: (page) async => const BPElearnAnnouncementListResponseDto(
          total: 1,
          unread: 1,
          page: 1,
          pages: 1,
          length: 10,
          from: 1,
          to: 1,
          data: [
            BPElearnAnnouncementItemDto(
              id: '6aa00c1cbb055',
              subject: 'NIFT ENTRANCE EXAM 2027',
              createdAt: '2026-10-22 10:18:31',
              read: false,
            ),
          ],
        ),
        onDetail: (id) async => const BPElearnAnnouncementDetailDto(
          id: '6aa00c1cbb055',
          subject: 'NIFT ENTRANCE EXAM 2027',
          createdAt: '2026-10-22 10:18:31',
          read: false,
          message: '',
        ),
        onMarkRead: (id) async => true,
      );

      await tester.pumpWidget(buildTestApp(apiService: apiService));
      await tester.pumpAndSettle();

      expect(find.text('Announcement'), findsOneWidget);
      expect(find.text('S.No.'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Subject'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('22 Oct 2026'), findsOneWidget);
      expect(find.text('NIFT ENTRANCE EXAM 2027'), findsOneWidget);
      expect(find.text('View'), findsOneWidget);
    });

    testWidgets('renders centered "No Announcement" when data is empty', (
      tester,
    ) async {
      final apiService = _FakeAnnouncementApiService(
        onList: (page) async => const BPElearnAnnouncementListResponseDto(
          total: 0,
          unread: 0,
          page: 1,
          pages: 0,
          length: 10,
          from: 0,
          to: 0,
          data: [],
        ),
        onDetail: (id) async => throw UnimplementedError(),
        onMarkRead: (id) async => true,
      );

      await tester.pumpWidget(buildTestApp(apiService: apiService));
      await tester.pumpAndSettle();

      expect(find.text('No Announcement'), findsOneWidget);
      expect(find.text('Next'), findsNothing);
    });

    testWidgets(
      'tapping View opens modal with plain-text URL, marks read once, and closes',
      (tester) async {
        final markedIds = <String>[];
        final apiService = _FakeAnnouncementApiService(
          onList: (page) async => const BPElearnAnnouncementListResponseDto(
            total: 1,
            unread: 1,
            page: 1,
            pages: 1,
            length: 10,
            from: 1,
            to: 1,
            data: [
              BPElearnAnnouncementItemDto(
                id: 'ann-1',
                subject: 'NIFT ENTRANCE EXAM 2027',
                createdAt: '2026-10-22 10:18:31',
                read: false,
              ),
            ],
          ),
          onDetail: (id) async => const BPElearnAnnouncementDetailDto(
            id: 'ann-1',
            subject: 'NIFT ENTRANCE EXAM 2027',
            createdAt: '2026-10-22 10:18:31',
            read: false,
            message:
                '<p>VIEW :<br><a href="https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg">https://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg</a></p>',
          ),
          onMarkRead: (id) async {
            markedIds.add(id);
            return true;
          },
        );

        await tester.pumpWidget(buildTestApp(apiService: apiService));
        await tester.pumpAndSettle();

        await tester.tap(find.text('View'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'VIEW :\nhttps://brilliantpala.org/wp-content/uploads/2026/10/nift-2110.jpeg',
          ),
          findsOneWidget,
        );
        expect(find.text('CLOSE'), findsOneWidget);
        expect(markedIds, ['ann-1']);

        await tester.tap(find.text('CLOSE'));
        await tester.pumpAndSettle();

        expect(find.text('CLOSE'), findsNothing);
      },
    );

    testWidgets('supports pagination across pages', (tester) async {
      final requestedPages = <int>[];
      final apiService = _FakeAnnouncementApiService(
        onList: (page) async {
          requestedPages.add(page);
          return BPElearnAnnouncementListResponseDto(
            total: 15,
            unread: 0,
            page: page,
            pages: 2,
            length: 10,
            from: page == 1 ? 1 : 11,
            to: page == 1 ? 10 : 15,
            data: [
              BPElearnAnnouncementItemDto(
                id: 'id-$page',
                subject: 'Page $page Subject',
                createdAt: '2026-10-22 10:18:31',
                read: true,
              ),
            ],
          );
        },
        onDetail: (id) async => throw UnimplementedError(),
        onMarkRead: (id) async => true,
      );

      await tester.pumpWidget(buildTestApp(apiService: apiService));
      await tester.pumpAndSettle();

      expect(find.text('Page 1 Subject'), findsOneWidget);

      final prevTarget = find.ancestor(
        of: find.text('Previous'),
        matching: find.byType(ConstrainedBox),
      );
      expect(tester.getSize(prevTarget.first).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(prevTarget.first).width, greaterThanOrEqualTo(48));

      final nextTarget = find.ancestor(
        of: find.text('Next'),
        matching: find.byType(ConstrainedBox),
      );
      expect(tester.getSize(nextTarget.first).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(nextTarget.first).width, greaterThanOrEqualTo(48));

      final pageOneBox = find.ancestor(
        of: find.text('1'),
        matching: find.byType(Container),
      );
      expect(tester.getSize(pageOneBox.first).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(pageOneBox.first).width, greaterThanOrEqualTo(48));

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(requestedPages, [1, 2]);
      expect(find.text('Page 2 Subject'), findsOneWidget);
      expect(find.text('11'), findsOneWidget);
    });

    testWidgets('enforces 48x48dp minimum touch targets on View button', (
      tester,
    ) async {
      final apiService = _FakeAnnouncementApiService(
        onList: (page) async => const BPElearnAnnouncementListResponseDto(
          total: 1,
          unread: 1,
          page: 1,
          pages: 1,
          length: 10,
          from: 1,
          to: 1,
          data: [
            BPElearnAnnouncementItemDto(
              id: 'ann-1',
              subject: 'NIFT ENTRANCE EXAM 2027',
              createdAt: '2026-10-22 10:18:31',
              read: false,
            ),
          ],
        ),
        onDetail: (id) async => throw UnimplementedError(),
        onMarkRead: (id) async => true,
      );

      await tester.pumpWidget(buildTestApp(apiService: apiService));
      await tester.pumpAndSettle();

      final viewTarget = find.ancestor(
        of: find.text('View'),
        matching: find.byType(ConstrainedBox),
      );
      final size = tester.getSize(viewTarget.first);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('shows localized error message when user is unauthenticated', (
      tester,
    ) async {
      final apiService = _FakeAnnouncementApiService(
        onList: (page) async => const BPElearnAnnouncementListResponseDto(),
        onDetail: (id) async => throw UnimplementedError(),
        onMarkRead: (id) async => true,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            userProvider.overrideWith((ref) => Stream.value(null)),
            bPElearnAnnouncementRepositoryProvider.overrideWithValue(
              BPElearnAnnouncementRepository(apiService),
            ),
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
                    pageRouteBuilder:
                        <T>(RouteSettings settings, WidgetBuilder builder) =>
                            PageRouteBuilder<T>(
                              settings: settings,
                              pageBuilder: (_, _, _) => builder(context),
                            ),
                    home: const BPElearnAnnouncementsScreen(),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Student account is unavailable. Please sign in again.'),
        findsOneWidget,
      );
    });
  });
}
