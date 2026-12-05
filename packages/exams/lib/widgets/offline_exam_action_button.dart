import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';

import '../providers/exam_providers.dart';

class OfflineExamActionButton extends ConsumerStatefulWidget {
  final String examId; // This is the contentId/lessonId
  final ExamDto examData;
  final String attemptsUrl;
  final VoidCallback onStartOfflineAttempt;

  /// When true, renders only the Sync action for pending/syncing downloads and
  /// hides download, start, and resume actions.
  final bool syncOnly;

  const OfflineExamActionButton({
    super.key,
    required this.examId,
    required this.examData,
    required this.attemptsUrl,
    required this.onStartOfflineAttempt,
    this.syncOnly = false,
  });

  @override
  ConsumerState<OfflineExamActionButton> createState() =>
      _OfflineExamActionButtonState();
}

class _OfflineExamActionButtonState
    extends ConsumerState<OfflineExamActionButton> {
  bool _isDownloading = false;
  bool _isSyncing = false;

  Future<void> _downloadExam() async {
    setState(() {
      _isDownloading = true;
    });

    try {
      final repo = await ref.read(
        offlineExamRepositoryFactoryProvider(widget.examId).future,
      );
      await repo.downloadExam(widget.examData);
    } catch (e, st) {
      ref.read(sentryServiceProvider).captureException(e, stackTrace: st);
      debugPrint("Failed to download offline exam: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  Future<void> _syncExam(BuildContext context, int downloadId) async {
    final l10n = L10n.of(context);
    setState(() {
      _isSyncing = true;
    });

    try {
      final success = await ref
          .read(offlineExamsProvider.notifier)
          .syncExam(downloadId);
      if (!context.mounted) return;
      if (success) {
        AppToast.show(context, message: l10n.examSyncSuccessToast);
      } else {
        AppToast.show(
          context,
          message: l10n.examSyncFailedToast,
          isError: true,
        );
      }
    } catch (_) {
      if (context.mounted) {
        AppToast.show(
          context,
          message: l10n.examSyncFailedToast,
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  static bool _needsSync(OfflineExamDownloadsTableData? download) {
    return download != null &&
        (download.status == 'PENDING_SYNC' || download.status == 'SYNCING');
  }

  Widget _buildSyncButton(
    BuildContext context,
    OfflineExamDownloadsTableData download,
  ) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final isSyncing = _isSyncing || download.status == 'SYNCING';

    return Padding(
      padding: EdgeInsets.only(bottom: design.spacing.md),
      child: AppButton.primary(
        label: l10n.syncExamAction,
        fullWidth: true,
        loading: isSyncing,
        leading: isSyncing ? null : const Icon(LucideIcons.refreshCw, size: 18),
        onPressed: isSyncing ? null : () => _syncExam(context, download.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final downloadAsync = ref.watch(offlineExamDownloadProvider(widget.examId));

    return downloadAsync.when(
      data: (download) {
        if (widget.syncOnly) {
          return _needsSync(download)
              ? _buildSyncButton(context, download!)
              : const SizedBox.shrink();
        }

        if (_isDownloading) {
          return Padding(
            padding: EdgeInsets.only(bottom: design.spacing.md),
            child: AppButton.secondary(
              label: l10n.downloadingExam,
              fullWidth: true,
              loading: true,
              onPressed: null,
            ),
          );
        }

        if (download != null) {
          if (download.status == 'SYNCED') {
            return const SizedBox.shrink();
          }

          if (_needsSync(download)) {
            return _buildSyncButton(context, download);
          }

          final isResuming = download.status == 'IN_PROGRESS';
          final label = isResuming
              ? l10n.resumeOfflineExam
              : l10n.startOfflineExam;

          return Padding(
            padding: EdgeInsets.only(bottom: design.spacing.md),
            child: AppButton.primary(
              label: label,
              onPressed: widget.onStartOfflineAttempt,
              fullWidth: true,
              backgroundColor:
                  design.colors.accent4, // Green/Teal accent for offline
            ),
          );
        }

        // Not downloaded yet, or was fully synced and cleared
        final downloadLabel = l10n.downloadExamOffline;
        return Padding(
          padding: EdgeInsets.only(bottom: design.spacing.md),
          child: AppButton.secondary(
            label: downloadLabel,
            onPressed: _downloadExam,
            fullWidth: true,
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (e, st) => const SizedBox.shrink(),
    );
  }
}
