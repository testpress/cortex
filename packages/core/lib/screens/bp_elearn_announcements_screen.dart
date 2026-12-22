import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'bp_elearn_announcements/announcement_detail_dialog.dart';
import 'bp_elearn_announcements/announcement_error_resolver.dart';
import 'bp_elearn_announcements/announcement_pagination.dart';
import 'bp_elearn_announcements/announcement_table.dart';

export 'bp_elearn_announcements/bp_elearn_announcement_icon.dart';

/// Displays Brilliant Pala ERP announcements in a paginated table with a
/// plain-text detail modal.
class BPElearnAnnouncementsScreen extends ConsumerStatefulWidget {
  const BPElearnAnnouncementsScreen({super.key});

  @override
  ConsumerState<BPElearnAnnouncementsScreen> createState() =>
      _BPElearnAnnouncementsScreenState();
}

class _BPElearnAnnouncementsScreenState
    extends ConsumerState<BPElearnAnnouncementsScreen> {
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

  void _openAnnouncement(BPElearnAnnouncementItemDto item) {
    showBPElearnAnnouncementDetailDialog(
      context,
      item: item,
      onMarkedRead: () {
        if (!mounted) return;
        ref.invalidate(
          bPElearnAnnouncementsProvider(
            page: _currentPage,
            length: _pageLength,
            days: _defaultDays,
          ),
        );
      },
    );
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
              title: l10n.drawerErpAnnouncement,
              leading: AppBackButton(onTap: () => context.pop()),
            ),
            Expanded(
              child: announcementsAsync.when(
                data: (response) => Column(
                  children: [
                    Expanded(
                      child: AppRefreshIndicator(
                        onRefresh: _refresh,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: BPElearnAnnouncementTable(
                            response: response,
                            onViewTap: _openAnnouncement,
                          ),
                        ),
                      ),
                    ),
                    if (response.pages > 1)
                      BPElearnAnnouncementPagination(
                        currentPage: _currentPage,
                        totalPages: response.pages,
                        onPageChanged: (page) =>
                            setState(() => _currentPage = page),
                      ),
                  ],
                ),
                loading: () => Skeletonizer(
                  enabled: true,
                  ignoreContainers: true,
                  effect: ShimmerEffect(
                    baseColor: design.colors.skeleton,
                    highlightColor: design.colors.onSkeleton,
                  ),
                  child: SingleChildScrollView(
                    child: BPElearnAnnouncementTable(
                      response: _mockAnnouncementResponse(l10n),
                      onViewTap: (_) {},
                    ),
                  ),
                ),
                error: (error, _) => AppErrorView(
                  error: error,
                  message: resolveErpAnnouncementErrorMessage(l10n, error),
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

BPElearnAnnouncementListResponseDto _mockAnnouncementResponse(
  AppLocalizations l10n,
) {
  return BPElearnAnnouncementListResponseDto(
    page: 1,
    pages: 1,
    length: 6,
    total: 6,
    from: 1,
    to: 6,
    data: List.generate(
      6,
      (index) => BPElearnAnnouncementItemDto(
        id: 'mock-$index',
        subject: l10n.erpAnnouncementsSkeletonSubject,
        createdAt: '2026-10-22 10:18:31',
        read: false,
      ),
    ),
  );
}
