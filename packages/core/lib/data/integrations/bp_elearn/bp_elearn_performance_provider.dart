import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../exceptions/api_exception.dart';
import '../../providers/user_provider.dart';
import 'bp_elearn_exam_repository.dart';
import 'bp_elearn_provider.dart';
import 'models/bp_elearn_performance_dto.dart';

class PerformanceCardFilter {
  final int? month;
  final int? year;
  final String? subject;
  final int limit;

  const PerformanceCardFilter({
    this.month,
    this.year,
    this.subject,
    this.limit = 5,
  });

  PerformanceCardFilter copyWith({
    int? month,
    bool clearMonth = false,
    int? year,
    bool clearYear = false,
    String? subject,
    bool clearSubject = false,
    int? limit,
  }) {
    return PerformanceCardFilter(
      month: clearMonth ? null : (month ?? this.month),
      year: clearYear ? null : (year ?? this.year),
      subject: clearSubject ? null : (subject ?? this.subject),
      limit: limit ?? this.limit,
    );
  }
}

class BPElearnPerformanceState {
  final bool isInitialLoading;
  final Object? initialError;
  final PerformanceFiltersData? filters;
  final String? activeType;
  final AsyncValue<PerformanceDashboardData?> dashboard;
  final AsyncValue<PerformanceLeaderboardData?> leaderboard;
  final AsyncValue<PerformanceSubjectBoardData?> subjectBoard;
  final AsyncValue<PerformanceHistoryData?> history;
  final PerformanceCardFilter trendFilter;
  final PerformanceCardFilter leaderboardFilter;
  final PerformanceCardFilter subjectBoardFilter;
  final PerformanceCardFilter historyFilter;
  final int historyPage;
  final int historyPageSize;

  const BPElearnPerformanceState({
    this.isInitialLoading = true,
    this.initialError,
    this.filters,
    this.activeType = 'Model',
    this.dashboard = const AsyncValue.loading(),
    this.leaderboard = const AsyncValue.loading(),
    this.subjectBoard = const AsyncValue.loading(),
    this.history = const AsyncValue.loading(),
    this.trendFilter = const PerformanceCardFilter(),
    this.leaderboardFilter = const PerformanceCardFilter(),
    this.subjectBoardFilter = const PerformanceCardFilter(),
    this.historyFilter = const PerformanceCardFilter(),
    this.historyPage = 1,
    this.historyPageSize = 5,
  });

  bool get isScreeningTab {
    final t = activeType?.toLowerCase() ?? '';
    return t.contains('screen');
  }

  List<String> get availableTypes {
    final types = filters?.types ?? const [];
    if (types.isNotEmpty) return types;
    return const ['Model', 'Weekly', 'Screening Test'];
  }

  BPElearnPerformanceState copyWith({
    bool? isInitialLoading,
    Object? initialError,
    bool clearInitialError = false,
    PerformanceFiltersData? filters,
    String? activeType,
    AsyncValue<PerformanceDashboardData?>? dashboard,
    AsyncValue<PerformanceLeaderboardData?>? leaderboard,
    AsyncValue<PerformanceSubjectBoardData?>? subjectBoard,
    AsyncValue<PerformanceHistoryData?>? history,
    PerformanceCardFilter? trendFilter,
    PerformanceCardFilter? leaderboardFilter,
    PerformanceCardFilter? subjectBoardFilter,
    PerformanceCardFilter? historyFilter,
    int? historyPage,
    int? historyPageSize,
  }) {
    return BPElearnPerformanceState(
      isInitialLoading: isInitialLoading ?? this.isInitialLoading,
      initialError: clearInitialError
          ? null
          : (initialError ?? this.initialError),
      filters: filters ?? this.filters,
      activeType: activeType ?? this.activeType,
      dashboard: dashboard ?? this.dashboard,
      leaderboard: leaderboard ?? this.leaderboard,
      subjectBoard: subjectBoard ?? this.subjectBoard,
      history: history ?? this.history,
      trendFilter: trendFilter ?? this.trendFilter,
      leaderboardFilter: leaderboardFilter ?? this.leaderboardFilter,
      subjectBoardFilter: subjectBoardFilter ?? this.subjectBoardFilter,
      historyFilter: historyFilter ?? this.historyFilter,
      historyPage: historyPage ?? this.historyPage,
      historyPageSize: historyPageSize ?? this.historyPageSize,
    );
  }
}

class BPElearnPerformanceNotifier
    extends StateNotifier<BPElearnPerformanceState> {
  final Ref _ref;
  final BPElearnExamRepository _repository;

  final Map<String, BPElearnPerformanceState> _tabCache = {};
  int _tabRequestId = 0;
  int _dashboardRequestId = 0;
  int _leaderboardRequestId = 0;
  int _subjectBoardRequestId = 0;
  int _historyRequestId = 0;

  BPElearnPerformanceNotifier(this._ref, this._repository)
    : super(const BPElearnPerformanceState());

  Future<String> _resolveStudentNo() async {
    final user = await _ref.read(userProvider.future);
    final username = (user?.username ?? '').trim();
    if (username.isEmpty) {
      throw const ApiException(
        'unauthenticated_student',
        type: ApiErrorType.unauthorized,
      );
    }
    return username;
  }

  Future<void> loadInitial() async {
    await _loadForType(state.activeType, useCache: false);
  }

  Future<void> selectTab(String type) async {
    if (type == state.activeType && !state.isInitialLoading) return;
    await _loadForType(type, useCache: true);
  }

  Future<void> refresh() async {
    final active = state.activeType;
    if (active != null) {
      _tabCache.remove(active);
    } else {
      _tabCache.clear();
    }
    await _loadForType(active, useCache: false);
  }

  Future<void> _loadForType(String? type, {required bool useCache}) async {
    if (useCache && type != null && _tabCache.containsKey(type)) {
      state = _tabCache[type]!;
      return;
    }

    final reqId = ++_tabRequestId;
    state = state.copyWith(
      isInitialLoading: true,
      clearInitialError: true,
      activeType: type,
      dashboard: const AsyncValue.loading(),
      leaderboard: const AsyncValue.loading(),
      subjectBoard: const AsyncValue.loading(),
      history: const AsyncValue.loading(),
      trendFilter: const PerformanceCardFilter(),
      leaderboardFilter: const PerformanceCardFilter(),
      subjectBoardFilter: const PerformanceCardFilter(),
      historyFilter: const PerformanceCardFilter(),
      historyPage: 1,
    );

    try {
      final studentNo = await _resolveStudentNo();
      final filters = await _repository.getPerformanceFilters(
        studentNo: studentNo,
        type: type,
      );
      if (reqId != _tabRequestId || !mounted) return;

      final filterType = filters.type?.trim();
      final resolvedType = (type != null && type.trim().isNotEmpty)
          ? type.trim()
          : (filterType != null && filterType.isNotEmpty)
          ? filterType
          : (filters.types.firstOrNull ?? 'Model');
      final pageSize = filters.pageSize > 0 ? filters.pageSize : 5;

      state = state.copyWith(
        filters: filters,
        activeType: resolvedType,
        historyPageSize: pageSize,
      );

      final overview = await _repository.getPerformanceOverview(
        studentNo: studentNo,
        type: resolvedType,
        year: filters.resolvedYear,
      );
      if (reqId != _tabRequestId || !mounted) return;

      final historyData = overview.history;
      final resolvedPageSize = (historyData != null && historyData.length > 0)
          ? historyData.length
          : pageSize;

      final loadedState = state.copyWith(
        isInitialLoading: false,
        dashboard: AsyncValue.data(overview.dashboard),
        leaderboard: AsyncValue.data(overview.leaderboard),
        subjectBoard: AsyncValue.data(overview.subjectboard),
        history: AsyncValue.data(historyData),
        trendFilter: PerformanceCardFilter(year: filters.resolvedYear),
        historyPage: historyData?.page ?? 1,
        historyPageSize: resolvedPageSize,
      );
      state = loadedState;
      _tabCache[resolvedType] = loadedState;
    } catch (e, st) {
      if (reqId != _tabRequestId || !mounted) return;
      state = state.copyWith(
        isInitialLoading: false,
        initialError: e,
        dashboard: AsyncValue.error(e, st),
        leaderboard: AsyncValue.error(e, st),
        subjectBoard: AsyncValue.error(e, st),
        history: AsyncValue.error(e, st),
      );
    }
  }

  Future<void> updateTrendFilter(PerformanceCardFilter filter) async {
    final reqId = ++_dashboardRequestId;
    state = state.copyWith(
      trendFilter: filter,
      dashboard: const AsyncValue.loading(),
    );
    try {
      final studentNo = await _resolveStudentNo();
      final data = await _repository.getPerformanceDashboard(
        studentNo: studentNo,
        type: state.activeType,
        year: filter.year,
        month: filter.month,
        subject: filter.subject,
      );
      if (reqId != _dashboardRequestId || !mounted) return;
      state = state.copyWith(dashboard: AsyncValue.data(data));
      _updateCache();
    } catch (e, st) {
      if (reqId != _dashboardRequestId || !mounted) return;
      state = state.copyWith(dashboard: AsyncValue.error(e, st));
    }
  }

  Future<void> updateLeaderboardFilter(PerformanceCardFilter filter) async {
    final reqId = ++_leaderboardRequestId;
    state = state.copyWith(
      leaderboardFilter: filter,
      leaderboard: const AsyncValue.loading(),
    );
    try {
      final studentNo = await _resolveStudentNo();
      final data = await _repository.getPerformanceLeaderboard(
        studentNo: studentNo,
        type: state.activeType,
        year: filter.year,
        month: filter.month,
        subject: filter.subject,
        limit: filter.limit > 0 ? filter.limit : null,
      );
      if (reqId != _leaderboardRequestId || !mounted) return;
      state = state.copyWith(leaderboard: AsyncValue.data(data));
      _updateCache();
    } catch (e, st) {
      if (reqId != _leaderboardRequestId || !mounted) return;
      state = state.copyWith(leaderboard: AsyncValue.error(e, st));
    }
  }

  Future<void> updateSubjectBoardFilter(PerformanceCardFilter filter) async {
    final reqId = ++_subjectBoardRequestId;
    state = state.copyWith(
      subjectBoardFilter: filter,
      subjectBoard: const AsyncValue.loading(),
    );
    try {
      final studentNo = await _resolveStudentNo();
      final data = await _repository.getPerformanceSubjectBoard(
        studentNo: studentNo,
        type: state.activeType,
        year: filter.year,
        month: filter.month,
        subject: filter.subject,
        limit: filter.limit > 0 ? filter.limit : null,
      );
      if (reqId != _subjectBoardRequestId || !mounted) return;
      state = state.copyWith(subjectBoard: AsyncValue.data(data));
      _updateCache();
    } catch (e, st) {
      if (reqId != _subjectBoardRequestId || !mounted) return;
      state = state.copyWith(subjectBoard: AsyncValue.error(e, st));
    }
  }

  Future<void> updateHistoryFilter(
    PerformanceCardFilter filter, {
    int page = 1,
  }) async {
    final reqId = ++_historyRequestId;
    state = state.copyWith(
      historyFilter: filter,
      historyPage: page,
      history: const AsyncValue.loading(),
    );
    try {
      final studentNo = await _resolveStudentNo();
      final data = await _repository.getPerformanceHistory(
        studentNo: studentNo,
        type: state.activeType,
        year: filter.year,
        month: filter.month,
        subject: filter.subject,
        page: page,
        length: state.historyPageSize,
      );
      if (reqId != _historyRequestId || !mounted) return;
      state = state.copyWith(
        history: AsyncValue.data(data),
        historyPage: data.page,
        historyPageSize: data.length > 0 ? data.length : state.historyPageSize,
      );
      _updateCache();
    } catch (e, st) {
      if (reqId != _historyRequestId || !mounted) return;
      state = state.copyWith(history: AsyncValue.error(e, st));
    }
  }

  Future<void> goToHistoryPage(int page) async {
    await updateHistoryFilter(state.historyFilter, page: page);
  }

  void _updateCache() {
    final active = state.activeType;
    if (active != null) {
      _tabCache[active] = state;
    }
  }
}

final bpElearnPerformanceProvider =
    StateNotifierProvider.autoDispose<
      BPElearnPerformanceNotifier,
      BPElearnPerformanceState
    >((ref) {
      final repository = ref.watch(bPElearnExamRepositoryProvider);
      return BPElearnPerformanceNotifier(ref, repository);
    });
