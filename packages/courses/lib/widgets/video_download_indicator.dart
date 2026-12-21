import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VideoDownloadIndicator extends StatelessWidget {
  const VideoDownloadIndicator({
    super.key,
    required this.lesson,
    required this.isSkeleton,
  });

  final LessonDto lesson;
  final bool isSkeleton;

  @override
  Widget build(BuildContext context) {
    final assetId = lesson.uuid;
    if (isSkeleton ||
        lesson.type != LessonType.video ||
        assetId == null ||
        assetId.isEmpty) {
      return const SizedBox.shrink();
    }

    return Consumer(
      builder: (context, ref, child) {
        final isDownloaded = ref.watch(
          watchDownloadItemProvider(assetId).select((state) {
            final download = state.valueOrNull;
            return download?.type == DownloadType.video &&
                download?.status == DownloadStatus.completed;
          }),
        );
        if (!isDownloaded) return const SizedBox.shrink();

        final design = Design.of(context);
        return Padding(
          padding: EdgeInsets.only(top: design.spacing.xs),
          child: Row(
            children: [
              Icon(
                LucideIcons.download,
                size: design.iconSize.xs,
                color: design.colors.textSecondary,
              ),
              SizedBox(width: design.spacing.xs),
              Flexible(
                child: AppText.cardSubtitle(
                  L10n.of(context).downloadedStatus,
                  color: design.colors.textSecondary,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
