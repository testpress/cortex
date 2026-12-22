import 'dart:math' as math;

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// Paginated white card table rendering Brilliant Pala ERP announcements or a
/// centered empty-state message.
class BPElearnAnnouncementTable extends StatelessWidget {
  const BPElearnAnnouncementTable({
    super.key,
    required this.response,
    required this.onViewTap,
  });

  final BPElearnAnnouncementListResponseDto response;
  final ValueChanged<BPElearnAnnouncementItemDto> onViewTap;

  static const double _serialWidth = 56;
  static const double _dateWidth = 112;
  static const double _actionWidth = 68;
  static const double _minTableWidth = 420;
  static const double _minTouchTarget = 48;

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
                          final serialNumber = startSerial + entry.key;
                          return _buildDataRow(
                            design,
                            l10n,
                            entry.value,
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
        vertical: design.spacing.xs,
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
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: _minTouchTarget,
                    minHeight: _minTouchTarget,
                  ),
                  child: Center(
                    child: AppText.sm(
                      l10n.erpAnnouncementsViewAction,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                      color: design.colors.primary,
                    ),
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
