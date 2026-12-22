import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'announcements_provider.dart';

/// Opens a platform-neutral modal showing the announcement detail with plain-text
/// body and marks the item read once valid detail loads.
void showAnnouncementDetailDialog(
  BuildContext context, {
  required AnnouncementSummary item,
  VoidCallback? onMarkedRead,
}) {
  final design = Design.of(context);
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: item.subject,
    barrierColor: design.colors.shadow.withValues(alpha: 0.6),
    transitionDuration: MotionPreferences.duration(context, design.motion.fast),
    transitionBuilder: (transitionContext, animation, _, child) {
      if (!MotionPreferences.shouldAnimate(transitionContext)) {
        return child;
      }
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: MotionPreferences.curve(
            transitionContext,
            design.motion.easeOut,
          ),
        ),
        child: child,
      );
    },
    pageBuilder: (dialogContext, _, _) => _AnnouncementDetailDialog(
      item: item,
      onMarkedRead: onMarkedRead,
      // showGeneralDialog pushes a raw modal overlay route rather than a
      // GoRouter page, so dismissing via dialogContext Navigator is required.
      onClose: () => Navigator.of(dialogContext).pop(),
    ),
  );
}

class _AnnouncementDetailDialog extends ConsumerStatefulWidget {
  const _AnnouncementDetailDialog({
    required this.item,
    this.onMarkedRead,
    required this.onClose,
  });

  final AnnouncementSummary item;
  final VoidCallback? onMarkedRead;
  final VoidCallback onClose;

  @override
  ConsumerState<_AnnouncementDetailDialog> createState() =>
      _AnnouncementDetailDialogState();
}

class _AnnouncementDetailDialogState
    extends ConsumerState<_AnnouncementDetailDialog> {
  bool _hasMarkedRead = false;

  Future<void> _markReadIfNeeded(AnnouncementDetail detail) async {
    if (_hasMarkedRead || detail.read) return;
    _hasMarkedRead = true;

    try {
      await ref.read(dataSourceProvider).markStudentAnnouncementRead(detail.id);
      widget.onMarkedRead?.call();
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint(
          'Failed to mark announcement ${detail.id} as read: '
          '$error\n$stackTrace',
        );
      }
      // Leave the announcement readable; reopening the modal retries read sync.
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final detailAsync = ref.watch(
      announcementDetailProvider(id: widget.item.id),
    );

    ref.listen<AsyncValue<AnnouncementDetail>>(
      announcementDetailProvider(id: widget.item.id),
      (_, next) {
        final detail = next.valueOrNull;
        if (detail != null) {
          _markReadIfNeeded(detail);
        }
      },
    );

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
                  padding: EdgeInsets.symmetric(vertical: design.spacing.lg),
                  child: const Center(
                    heightFactor: 1,
                    child: AppLoadingIndicator(),
                  ),
                ),
                error: (error, _) => AppErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(
                    announcementDetailProvider(id: widget.item.id),
                  ),
                ),
              ),
            ),
            SizedBox(height: design.spacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton.secondary(
                  label: l10n.commonCloseButton,
                  backgroundColor: design.colors.transparent,
                  borderColor: design.colors.transparent,
                  foregroundColor: design.colors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: design.spacing.md,
                    vertical: design.spacing.sm,
                  ),
                  onPressed: widget.onClose,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
