import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'bp_elearn_announcements/announcement_detail_dialog.dart';
import 'bp_elearn_announcements/announcement_error_message.dart';
import 'bp_elearn_announcements/announcement_pagination.dart';
import 'bp_elearn_announcements/announcement_table.dart';

/// Displays Brilliant Pala student announcements in a paginated table with a
/// plain-text detail modal.
class AnnouncementsScreen extends ConsumerStatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  ConsumerState<AnnouncementsScreen> createState() =>
      _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends ConsumerState<AnnouncementsScreen> {
  static const int _pageLength = 10;
  static const int _defaultDays = 90;

  int _currentPage = 1;

  Future<void> _refresh() async {
    ref.invalidate(
      bPElearnAnnouncementsProvider(
        page: _currentPage,
        length: _pageLength,
        days: _defaultDays,
      ),
    );
    await ref.read(
      bPElearnAnnouncementsProvider(
        page: _currentPage,
        length: _pageLength,
        days: _defaultDays,
      ).future,
    );
  }

  void _openAnnouncement(AnnouncementSummary item) {
    showAnnouncementDetailDialog(context, item: item);
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final announcementsAsync = ref.watch(
      bPElearnAnnouncementsProvider(
        page: _currentPage,
        length: _pageLength,
        days: _defaultDays,
      ),
    );

    return Container(
      color: design.colors.canvas,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            AppHeader(
              title: l10n.drawerPosts,
              leading: AppBackButton(onTap: () => context.pop()),
            ),
            Expanded(
              child: announcementsAsync.when(
                data: (pageData) {
                  final startSerial = pageData.from > 0
                      ? pageData.from
                      : ((_currentPage - 1) * _pageLength) + 1;

                  return Column(
                    children: [
                      Expanded(
                        child: AppRefreshIndicator(
                          onRefresh: _refresh,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: AnnouncementTable(
                              items: pageData.items,
                              startSerial: startSerial,
                              onViewTap: _openAnnouncement,
                            ),
                          ),
                        ),
                      ),
                      if (pageData.pages > 1)
                        AnnouncementPagination(
                          currentPage: _currentPage,
                          totalPages: pageData.pages,
                          onPageChanged: (page) =>
                              setState(() => _currentPage = page),
                        ),
                    ],
                  );
                },
                loading: () => Skeletonizer(
                  enabled: true,
                  ignoreContainers: true,
                  effect: ShimmerEffect(
                    baseColor: design.colors.skeleton,
                    highlightColor: design.colors.onSkeleton,
                  ),
                  child: SingleChildScrollView(
                    child: AnnouncementTable(
                      items: _skeletonItems(l10n),
                      startSerial: 1,
                      onViewTap: (_) {},
                    ),
                  ),
                ),
                error: (error, _) => AppErrorView(
                  error: error,
                  message: localizedAnnouncementErrorMessage(l10n, error),
                  onRetry: _refresh,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<AnnouncementSummary> _skeletonItems(AppLocalizations l10n) {
  return List.generate(
    6,
    (index) => AnnouncementSummary(
      id: 'mock-$index',
      subject: l10n.announcementsSkeletonSubject,
      createdAt: '2026-10-22 10:18:31',
      read: false,
    ),
  );
}
