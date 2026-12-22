import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Bell icon with a small horizontal line beneath it, matching the Brilliant
/// Pala Announcement drawer icon.
class BPElearnAnnouncementIcon extends StatelessWidget {
  const BPElearnAnnouncementIcon({
    super.key,
    required this.color,
    this.size = 20,
  });

  final Color color;
  final double size;

  static const String _bellSvg = '''
<svg viewBox="0 0 24 24" fill="none" stroke="#000000" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
  <path d="M18,8a6,6 0,0 0,-12,0c0,7 -3,7 -3,9h18c0,-2 -3,-2 -3,-9"/>
  <path d="M10,21h4"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      _bellSvg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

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
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: item.subject,
      barrierColor: Design.of(context).colors.shadow.withValues(alpha: 0.6),
      pageBuilder: (dialogContext, _, _) => _AnnouncementDetailDialog(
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
      ),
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
                          child: _AnnouncementsTable(
                            response: response,
                            onViewTap: _openAnnouncement,
                          ),
                        ),
                      ),
                    ),
                    if (response.pages > 1)
                      _AnnouncementsPaginationControl(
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
                    child: _AnnouncementsTable(
                      response: _mockAnnouncementResponse(),
                      onViewTap: (_) {},
                    ),
                  ),
                ),
                error: (error, _) => AppErrorView(
                  title: l10n.errorGenericTitle,
                  error: error,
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

class _AnnouncementsTable extends StatelessWidget {
  final BPElearnAnnouncementListResponseDto response;
  final ValueChanged<BPElearnAnnouncementItemDto> onViewTap;

  const _AnnouncementsTable({required this.response, required this.onViewTap});

  static const double _serialWidth = 56;
  static const double _dateWidth = 112;
  static const double _actionWidth = 68;
  static const double _minTableWidth = 420;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final startSerial = response.from > 0
        ? response.from
        : ((response.page - 1) * response.length) + 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth - (design.spacing.md * 2);
        final tableWidth = math.max(availableWidth, _minTableWidth);

        return Container(
          margin: EdgeInsets.all(design.spacing.md),
          decoration: BoxDecoration(
            color: design.colors.card,
            borderRadius: BorderRadius.circular(design.radius.md),
            border: Border.all(color: design.colors.border),
            boxShadow: design.shadows.surfaceSoft,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(design.radius.md),
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(overscroll: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const ClampingScrollPhysics(),
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Skeleton.keep(child: _buildHeaderRow(design, l10n)),
                      if (response.data.isEmpty)
                        Container(
                          color: design.colors.card,
                          padding: EdgeInsets.symmetric(
                            vertical: design.spacing.xl * 2.5,
                            horizontal: design.spacing.md,
                          ),
                          child: Center(
                            child: AppText.body(
                              l10n.erpAnnouncementsEmpty,
                              color: design.colors.textSecondary,
                            ),
                          ),
                        )
                      else
                        ...response.data.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final serialNumber = startSerial + index;
                          return _buildDataRow(
                            design,
                            l10n,
                            item,
                            serialNumber,
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeaderRow(DesignConfig design, AppLocalizations l10n) {
    return Container(
      color: design.colors.surfaceVariant.withValues(alpha: 0.45),
      padding: EdgeInsets.symmetric(
        vertical: design.spacing.md,
        horizontal: design.spacing.md,
      ),
      child: Row(
        children: [
          SizedBox(
            width: _serialWidth,
            child: AppText.sm(
              l10n.erpAnnouncementsColumnSerial,
              style: const TextStyle(fontWeight: FontWeight.bold),
              color: design.colors.textPrimary,
            ),
          ),
          SizedBox(
            width: _dateWidth,
            child: AppText.sm(
              l10n.erpAnnouncementsColumnDate,
              style: const TextStyle(fontWeight: FontWeight.bold),
              color: design.colors.textPrimary,
            ),
          ),
          Expanded(
            child: AppText.sm(
              l10n.erpAnnouncementsColumnSubject,
              style: const TextStyle(fontWeight: FontWeight.bold),
              color: design.colors.textPrimary,
            ),
          ),
          SizedBox(
            width: _actionWidth,
            child: AppText.sm(
              l10n.erpAnnouncementsColumnAction,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
              color: design.colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDataRow(
    DesignConfig design,
    AppLocalizations l10n,
    BPElearnAnnouncementItemDto item,
    int serialNumber,
  ) {
    final formattedDate =
        DateFormatter.formatApiDate(item.createdAt) ?? item.createdAt;

    return Container(
      color: design.colors.card,
      padding: EdgeInsets.symmetric(
        vertical: design.spacing.sm,
        horizontal: design.spacing.md,
      ),
      child: Row(
        children: [
          SizedBox(
            width: _serialWidth,
            child: AppText.sm(
              serialNumber.toString(),
              color: design.colors.textPrimary,
            ),
          ),
          SizedBox(
            width: _dateWidth,
            child: AppText.sm(
              formattedDate,
              color: design.colors.textSecondary,
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: design.spacing.sm),
              child: AppText.sm(item.subject, color: design.colors.textPrimary),
            ),
          ),
          SizedBox(
            width: _actionWidth,
            child: AppSemantics.button(
              label: '${l10n.erpAnnouncementsViewAction} ${item.subject}',
              onTap: () => onViewTap(item),
              child: GestureDetector(
                onTap: () => onViewTap(item),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  alignment: Alignment.center,
                  child: AppText.sm(
                    l10n.erpAnnouncementsViewAction,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    color: design.colors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementDetailDialog extends ConsumerStatefulWidget {
  final BPElearnAnnouncementItemDto item;
  final VoidCallback onMarkedRead;

  const _AnnouncementDetailDialog({
    required this.item,
    required this.onMarkedRead,
  });

  @override
  ConsumerState<_AnnouncementDetailDialog> createState() =>
      _AnnouncementDetailDialogState();
}

class _AnnouncementDetailDialogState
    extends ConsumerState<_AnnouncementDetailDialog> {
  bool _hasMarkedRead = false;

  Future<void> _markReadIfNeeded(BPElearnAnnouncementDetailDto detail) async {
    if (_hasMarkedRead || detail.read) return;
    _hasMarkedRead = true;

    try {
      final user = await ref.read(userProvider.future);
      final username = user?.username ?? '';
      if (username.isEmpty) return;

      await ref
          .read(bPElearnAnnouncementRepositoryProvider)
          .markAsRead(studentNo: username, id: widget.item.id);
      widget.onMarkedRead();
    } catch (_) {
      // Failing to sync read state should never block viewing the announcement.
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final detailAsync = ref.watch(
      bPElearnAnnouncementDetailProvider(id: widget.item.id),
    );

    ref.listen<AsyncValue<BPElearnAnnouncementDetailDto>>(
      bPElearnAnnouncementDetailProvider(id: widget.item.id),
      (_, next) {
        final detail = next.valueOrNull;
        if (detail != null) {
          _markReadIfNeeded(detail);
        }
      },
    );

    // Handle case where detail is already cached synchronously on build.
    final cachedDetail = detailAsync.valueOrNull;
    if (cachedDetail != null && !_hasMarkedRead && !cachedDetail.read) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _markReadIfNeeded(cachedDetail);
      });
    }

    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 520),
        margin: EdgeInsets.all(design.spacing.xl),
        padding: EdgeInsets.all(design.spacing.lg),
        decoration: BoxDecoration(
          color: design.colors.card,
          borderRadius: design.radius.card,
          border: design.isDark
              ? Border.all(color: design.colors.border)
              : null,
          boxShadow: [
            BoxShadow(
              color: design.colors.shadow.withValues(
                alpha: design.isDark ? 0.4 : 0.12,
              ),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: detailAsync.when(
                data: (detail) {
                  final subject = detail.subject.isNotEmpty
                      ? detail.subject
                      : widget.item.subject;
                  final body = detail.plainTextMessage;

                  return SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSemantics.header(
                          label: subject,
                          child: AppText.title(
                            subject,
                            color: design.colors.textPrimary,
                          ),
                        ),
                        if (body.isNotEmpty) ...[
                          SizedBox(height: design.spacing.sm),
                          AppText.body(
                            body,
                            color: design.colors.textSecondary,
                          ),
                        ],
                      ],
                    ),
                  );
                },
                loading: () => Padding(
                  padding: EdgeInsets.symmetric(vertical: design.spacing.xl),
                  child: const Center(child: AppLoadingIndicator()),
                ),
                error: (error, _) => AppErrorView(
                  title: l10n.errorGenericTitle,
                  error: error,
                  onRetry: () => ref.invalidate(
                    bPElearnAnnouncementDetailProvider(id: widget.item.id),
                  ),
                ),
              ),
            ),
            SizedBox(height: design.spacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton.secondary(
                  label: l10n.erpAnnouncementsCloseAction,
                  backgroundColor: design.colors.transparent,
                  borderColor: design.colors.transparent,
                  foregroundColor: design.colors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: design.spacing.md,
                    vertical: design.spacing.sm,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementsPaginationControl extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const _AnnouncementsPaginationControl({
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  List<int> _getVisiblePages() {
    if (totalPages <= 5) {
      return List.generate(totalPages, (i) => i + 1);
    }
    if (currentPage <= 3) {
      return [1, 2, 3, -1, totalPages];
    }
    if (currentPage >= totalPages - 2) {
      return [1, -1, totalPages - 2, totalPages - 1, totalPages];
    }
    return [1, -1, currentPage, -1, totalPages];
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final visiblePages = _getVisiblePages();

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: design.spacing.sm,
        horizontal: design.spacing.md,
      ),
      decoration: BoxDecoration(
        color: design.colors.card,
        border: Border(top: BorderSide(color: design.colors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _PaginationButton(
            label: l10n.erpAnnouncementsPreviousAction,
            icon: LucideIcons.chevronLeft,
            isLeadingIcon: true,
            isEnabled: currentPage > 1,
            onTap: () => onPageChanged(currentPage - 1),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: visiblePages.map((page) {
                  if (page == -1) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: design.spacing.xs,
                      ),
                      child: AppText.xs(
                        '...',
                        color: design.colors.textSecondary,
                      ),
                    );
                  }
                  final isSelected = page == currentPage;
                  return AppSemantics.button(
                    label: isSelected ? 'Page $page, selected' : 'Page $page',
                    onTap: isSelected ? null : () => onPageChanged(page),
                    child: GestureDetector(
                      onTap: isSelected ? null : () => onPageChanged(page),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: design.spacing.xs,
                        ),
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? design.colors.primary
                              : design.colors.surface,
                          border: Border.all(
                            color: isSelected
                                ? design.colors.primary
                                : design.colors.border,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: AppText.sm(
                          page.toString(),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          color: isSelected
                              ? design.colors.onPrimary
                              : design.colors.textPrimary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          _PaginationButton(
            label: l10n.erpAnnouncementsNextAction,
            icon: LucideIcons.chevronRight,
            isLeadingIcon: false,
            isEnabled: currentPage < totalPages,
            onTap: () => onPageChanged(currentPage + 1),
          ),
        ],
      ),
    );
  }
}

class _PaginationButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isLeadingIcon;
  final bool isEnabled;
  final VoidCallback onTap;

  const _PaginationButton({
    required this.label,
    required this.icon,
    required this.isLeadingIcon,
    required this.isEnabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final color = isEnabled
        ? design.colors.primary
        : design.colors.textTertiary;

    return AppSemantics.button(
      label: label,
      onTap: isEnabled ? onTap : null,
      child: GestureDetector(
        onTap: isEnabled ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: design.spacing.sm,
            vertical: design.spacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLeadingIcon) ...[
                Icon(icon, size: 16, color: color),
                SizedBox(width: design.spacing.xs),
              ],
              AppText.sm(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
                color: color,
              ),
              if (!isLeadingIcon) ...[
                SizedBox(width: design.spacing.xs),
                Icon(icon, size: 16, color: color),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

BPElearnAnnouncementListResponseDto _mockAnnouncementResponse() {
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
        subject: 'Sample Announcement Subject Placeholder',
        createdAt: '2026-10-22 10:18:31',
        read: false,
      ),
    ),
  );
}
