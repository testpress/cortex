import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

/// Pagination footer for Brilliant Pala ERP announcements with 48x48dp touch
/// targets and localized semantics.
class BPElearnAnnouncementPagination extends StatelessWidget {
  const BPElearnAnnouncementPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  static const double _minTouchTarget = 48;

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
        vertical: design.spacing.xs,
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
                    label: isSelected
                        ? l10n.erpAnnouncementsPageSelectedSemantics(page)
                        : l10n.erpAnnouncementsPageSemantics(page),
                    onTap: isSelected ? null : () => onPageChanged(page),
                    child: GestureDetector(
                      onTap: isSelected ? null : () => onPageChanged(page),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: design.spacing.xs,
                        ),
                        width: _minTouchTarget,
                        height: _minTouchTarget,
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
  const _PaginationButton({
    required this.label,
    required this.icon,
    required this.isLeadingIcon,
    required this.isEnabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isLeadingIcon;
  final bool isEnabled;
  final VoidCallback onTap;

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
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: BPElearnAnnouncementPagination._minTouchTarget,
            minHeight: BPElearnAnnouncementPagination._minTouchTarget,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: design.spacing.sm),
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
      ),
    );
  }
}
