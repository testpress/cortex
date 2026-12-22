import 'package:core/data/data.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'announcements_provider.g.dart';

/// Fetches paginated Brilliant Pala student announcements for [page].
@riverpod
Future<PaginatedResponseDto<AnnouncementSummary>> announcements(
  AnnouncementsRef ref, {
  int page = 1,
}) {
  return ref.watch(dataSourceProvider).getStudentAnnouncements(page: page);
}

/// Fetches a single student announcement detail by [id].
@riverpod
Future<AnnouncementDetail> announcementDetail(
  AnnouncementDetailRef ref, {
  required String id,
}) {
  return ref.watch(dataSourceProvider).getStudentAnnouncement(id);
}
