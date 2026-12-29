import 'bp_elearn_exam_api_service.dart';
import 'models/bp_elearn_announcement_dto.dart';
import 'models/bp_elearn_paginated_response_dto.dart';
import 'models/bp_elearn_performance_dto.dart';

/// Repository for Brilliant Pala online-only exam results, performance analysis,
/// and announcements.
///
/// Offline caching is intentionally omitted so scores, announcement visibility,
/// and read status always reflect the latest server state.
class BPElearnExamRepository {
  final BPElearnExamApiService _apiService;

  BPElearnExamRepository(this._apiService);

  Future<PerformanceFiltersData> getPerformanceFilters({
    required String studentNo,
    String? type,
    dynamic year,
  }) {
    return _apiService.fetchPerformanceFilters(
      studentNo: studentNo,
      type: type,
      year: year,
    );
  }

  Future<PerformanceOverviewData> getPerformanceOverview({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
  }) {
    return _apiService.fetchPerformanceOverview(
      studentNo: studentNo,
      type: type,
      year: year,
      month: month,
      subject: subject,
    );
  }

  Future<PerformanceDashboardData> getPerformanceDashboard({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
  }) {
    return _apiService.fetchPerformanceDashboard(
      studentNo: studentNo,
      type: type,
      year: year,
      month: month,
      subject: subject,
    );
  }

  Future<PerformanceLeaderboardData> getPerformanceLeaderboard({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
    int? limit,
  }) {
    return _apiService.fetchPerformanceLeaderboard(
      studentNo: studentNo,
      type: type,
      year: year,
      month: month,
      subject: subject,
      limit: limit,
    );
  }

  Future<PerformanceSubjectBoardData> getPerformanceSubjectBoard({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
    int? limit,
  }) {
    return _apiService.fetchPerformanceSubjectBoard(
      studentNo: studentNo,
      type: type,
      year: year,
      month: month,
      subject: subject,
      limit: limit,
    );
  }

  Future<PerformanceHistoryData> getPerformanceHistory({
    required String studentNo,
    String? type,
    int? year,
    int? month,
    String? subject,
    int page = 1,
    int length = 5,
  }) {
    return _apiService.fetchPerformanceHistory(
      studentNo: studentNo,
      type: type,
      year: year,
      month: month,
      subject: subject,
      page: page,
      length: length,
    );
  }

  Future<BPElearnPaginatedResponseDto> getModelExamResults({
    required String studentNo,
    required int page,
    required int limit,
  }) {
    return _apiService.fetchExamResults(
      studentNo: studentNo,
      pageNo: page,
      limit: limit,
      examType: 'Model',
    );
  }

  Future<BPElearnPaginatedResponseDto> getWeeklyExamResults({
    required String studentNo,
    required int page,
    required int limit,
  }) {
    return _apiService.fetchExamResults(
      studentNo: studentNo,
      pageNo: page,
      limit: limit,
      examType: 'Weekly',
    );
  }

  Future<AnnouncementPage> getAnnouncements({
    required String studentNo,
    int page = 1,
    int length = 10,
    int days = 90,
  }) {
    return _apiService.fetchAnnouncements(
      studentNo: studentNo,
      page: page,
      length: length,
      days: days,
    );
  }

  Future<AnnouncementDetail> getAnnouncementDetail({
    required String studentNo,
    required String id,
  }) {
    return _apiService.fetchAnnouncementDetail(studentNo: studentNo, id: id);
  }

  Future<void> markAnnouncementRead({
    required String studentNo,
    required String id,
  }) {
    return _apiService.markAnnouncementRead(studentNo: studentNo, id: id);
  }
}
