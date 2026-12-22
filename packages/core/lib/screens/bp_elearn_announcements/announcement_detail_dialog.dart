import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'announcement_error_resolver.dart';

/// Opens a platform-neutral modal showing the announcement detail with URLs
/// rendered strictly as plain text and syncs the read state on load.
void showBPElearnAnnouncementDetailDialog(
  BuildContext context, {
  required BPElearnAnnouncementItemDto item,
  required VoidCallback onMarkedRead,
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
    pageBuilder: (dialogContext, _, _) => _BPElearnAnnouncementDetailDialog(
      item: item,
      onMarkedRead: onMarkedRead,
      // showGeneralDialog pushes a raw modal overlay route rather than a
      // GoRouter page, so dismissing via dialogContext Navigator is required.
      onClose: () => Navigator.of(dialogContext).pop(),
    ),
  );
}

class _BPElearnAnnouncementDetailDialog extends ConsumerStatefulWidget {
  const _BPElearnAnnouncementDetailDialog({
    required this.item,
    required this.onMarkedRead,
    required this.onClose,
  });

  final BPElearnAnnouncementItemDto item;
  final VoidCallback onMarkedRead;
  final VoidCallback onClose;

  @override
  ConsumerState<_BPElearnAnnouncementDetailDialog> createState() =>
      _BPElearnAnnouncementDetailDialogState();
}

class _BPElearnAnnouncementDetailDialogState
    extends ConsumerState<_BPElearnAnnouncementDetailDialog> {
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
      // Syncing read state in the background should not block reading content.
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

    // Handle cached detail already available during the first frame build.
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
                  error: error,
                  message: resolveErpAnnouncementErrorMessage(l10n, error),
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
