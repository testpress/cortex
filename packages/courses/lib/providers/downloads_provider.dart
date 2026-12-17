import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:core/data/data.dart';
import 'course_list_provider.dart';

part 'downloads_provider.g.dart';

/// Single entry point for all download state and actions.
/// Mirrors the [Auth] notifier pattern from auth_provider.dart.
///
/// Usage:
///   - Watch state: `ref.watch(downloadsProvider)`
///   - Dispatch actions: `ref.read(downloadsProvider.notifier).startAttachmentDownload(...)`
@Riverpod(keepAlive: true)
class Downloads extends _$Downloads {
  @override
  Stream<List<DownloadItem>> build() async* {
    final repo = await ref.watch(downloadsRepositoryProvider.future);
    yield* repo.watchAllDownloads();
  }

  /// Synchronizes the local database with active SDK state.
  /// Removes orphaned records for files deleted outside the app.
  Future<void> synchronize() async {
    final repo = await ref.read(downloadsRepositoryProvider.future);
    await repo.synchronize();
  }

  /// Starts an attachment download. The repository owns the full lifecycle.
  Future<void> startAttachmentDownload(DownloadItem item, String url) async {
    final repo = await ref.read(downloadsRepositoryProvider.future);
    await repo.startAttachmentDownload(item, url);
  }

  /// Starts a watermarked PDF lesson download.
  Future<void> startPdfLessonDownload(LessonDto lesson) async {
    final downloadsRepo = await ref.read(downloadsRepositoryProvider.future);
    final courseRepo = await ref.read(courseRepositoryProvider.future);
    final details = await courseRepo.getLessonDetails(lesson.id);

    final downloadItem = DownloadItem(
      id: lesson.id,
      title: lesson.title,
      course: details?.courseTitle ?? 'Course',
      chapter: details?.chapterTitle ?? 'Chapter',
      sizeInBytes: 0,
      type: DownloadType.attachment,
      status: DownloadStatus.downloading,
      progress: 0,
      downloadedDate: DateTime.now().toIso8601String(),
      fileType: 'PDF',
      contentUrl: lesson.contentUrl!,
      thumbnailUrl: details?.image ?? lesson.image,
    );

    await downloadsRepo.startWatermarkedPdfDownload(
      downloadItem,
      lesson.contentUrl!,
      applyWatermark: lesson.watermarkBeforeDownload,
    );
  }

  /// Starts an offline video download via the TPStreams SDK.
  Future<void> startVideoLessonDownload(LessonDto lesson) async {
    final assetId = lesson.uuid;
    if (assetId == null || assetId.isEmpty) {
      throw StateError('Video lesson ${lesson.id} has no asset UUID');
    }

    final downloadsRepo = await ref.read(downloadsRepositoryProvider.future);
    final courseRepo = await ref.read(courseRepositoryProvider.future);
    final details = await courseRepo.getLessonDetails(lesson.id);

    if (details == null) {
      ref.read(sentryServiceProvider).captureMessage(
        'Video download metadata missing for lesson ${lesson.id}',
        level: AppErrorLevel.warning,
        tags: {'action': 'startVideoLessonDownload', 'lessonId': lesson.id},
      );
    }

    final courseTitle = details?.courseTitle ?? '';
    final chapterTitle = details?.chapterTitle ?? '';
    final thumbnailUrl = details?.image ?? lesson.image;

    await downloadsRepo.startVideoDownload(
      assetId,
      metadata: {
        'lesson_id': lesson.id,
        if (courseTitle.isNotEmpty) 'course': courseTitle,
        if (chapterTitle.isNotEmpty) 'chapter': chapterTitle,
        if (thumbnailUrl != null && thumbnailUrl.isNotEmpty)
          'thumbnail_url': thumbnailUrl,
      },
    );
  }

  /// Pauses an active download.
  Future<void> pause(String id) async {
    final repo = await ref.read(downloadsRepositoryProvider.future);
    await repo.pauseDownload(id);
  }

  /// Resumes a paused download.
  Future<void> resume(String id) async {
    final repo = await ref.read(downloadsRepositoryProvider.future);
    await repo.resumeDownload(id);
  }

  /// Deletes a download record and its associated file.
  Future<void> delete(DownloadItem item) async {
    final repo = await ref.read(downloadsRepositoryProvider.future);
    await repo.deleteDownload(item);
  }
}
