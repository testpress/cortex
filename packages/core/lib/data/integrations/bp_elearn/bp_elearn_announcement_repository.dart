import 'bp_elearn_announcement_api_service.dart';
import 'models/bp_elearn_announcement_dto.dart';

/// Repository for Brilliant Pala ERP announcements.
///
/// Online-only by design (matching [BPElearnExamRepository]) so announcement
/// visibility and read status always reflect the latest ERP server state.
class BPElearnAnnouncementRepository {
  final BPElearnAnnouncementApiService _apiService;

  const BPElearnAnnouncementRepository(this._apiService);

  Future<BPElearnAnnouncementListResponseDto> getAnnouncements({
    required String studentNo,
    int page = 1,
    int length = 10,
    int days = 90,
    int unread = 0,
  }) {
    return _apiService.fetchAnnouncements(
      studentNo: studentNo,
      page: page,
      length: length,
      days: days,
      unread: unread,
    );
  }

  Future<BPElearnAnnouncementDetailDto> getAnnouncementDetail({
    required String studentNo,
    required String id,
  }) {
    return _apiService.fetchAnnouncementDetail(studentNo: studentNo, id: id);
  }

  Future<bool> markAsRead({required String studentNo, required String id}) {
    return _apiService.markAnnouncementRead(studentNo: studentNo, id: id);
  }
}
