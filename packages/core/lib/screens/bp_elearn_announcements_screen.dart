import 'package:core/core.dart';
import 'package:core/data/data.dart' hide announcementsProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'bp_elearn_announcements/announcement_detail_dialog.dart';
import 'bp_elearn_announcements/announcement_pagination.dart';
import 'bp_elearn_announcements/announcement_table.dart';
import 'bp_elearn_announcements/announcements_provider.dart';

/// Displays Brilliant Pala student announcements in a paginated table with a
/// plain-text detail modal.
class AnnouncementsScreen extends ConsumerStatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  ConsumerState<AnnouncementsScreen> createState() =>
      _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends ConsumerState<AnnouncementsScreen> {
  static const int _defaultPageSize = 10;

  int _currentPage = 1;
  int _pageSize = _defaultPageSize;

  Future<void> _refresh() async {
    ref.invalidate(announcementsProvider(page: _currentPage));
    await ref.read(announcementsProvider(page: _currentPage).future);
  }

  void _openAnnouncement(AnnouncementSummary item) {
    showAnnouncementDetailDialog(
      context,
      item: item,
      onMarkedRead: () {
        if (mounted) {
          ref.invalidate(announcementsProvider);
        }
      },
    );
  }

  int _totalPagesFor(PaginatedResponseDto<AnnouncementSummary> response) {
    if (_currentPage == 1 && response.next == null) {
      return 1;
    }
    if (response.count <= 0) {
      return 1;
    }
    return ((response.count + _pageSize - 1) ~/ _pageSize).clamp(1, 9999);
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final announcementsAsync = ref.watch(
      announcementsProvider(page: _currentPage),
    );

    ref.listen<AsyncValue<PaginatedResponseDto<AnnouncementSummary>>>(
      announcementsProvider(page: _currentPage),
      (_, next) {
        final response = next.valueOrNull;
        if (response != null &&
            _currentPage == 1 &&
            response.next != null &&
            response.results.isNotEmpty &&
            response.results.length != _pageSize) {
          setState(() => _pageSize = response.results.length);
        }
      },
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
                data: (response) {
                  final totalPages = _totalPagesFor(response);
                  final startSerial = ((_currentPage - 1) * _pageSize) + 1;

                  return Column(
                    children: [
                      Expanded(
                        child: AppRefreshIndicator(
                          onRefresh: _refresh,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: AnnouncementTable(
                              items: response.results,
                              startSerial: startSerial,
                              onViewTap: _openAnnouncement,
                            ),
                          ),
                        ),
                      ),
                      if (totalPages > 1)
                        AnnouncementPagination(
                          currentPage: _currentPage,
                          totalPages: totalPages,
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
                error: (error, _) =>
                    AppErrorView(error: error, onRetry: _refresh),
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
