import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'bp_elearn_results/performance_focus_and_history.dart';
import 'bp_elearn_results/performance_leaderboard_and_subject_board.dart';
import 'bp_elearn_results/performance_stats_and_rank.dart';
import 'bp_elearn_results/performance_trend_card.dart';

class BPElearnMyResultsScreen extends ConsumerStatefulWidget {
  const BPElearnMyResultsScreen({super.key});

  @override
  ConsumerState<BPElearnMyResultsScreen> createState() =>
      _BPElearnMyResultsScreenState();
}

class _BPElearnMyResultsScreenState
    extends ConsumerState<BPElearnMyResultsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(bpElearnPerformanceProvider.notifier).loadInitial();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final state = ref.watch(bpElearnPerformanceProvider);
    final notifier = ref.read(bpElearnPerformanceProvider.notifier);

    final types = state.availableTypes;
    final candidateType = state.activeType?.trim();
    final activeType =
        (candidateType != null &&
            candidateType.isNotEmpty &&
            types.contains(candidateType))
        ? candidateType
        : types.firstOrNull;

    return Container(
      color: design.colors.canvas,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            AppHeader(
              title: l10n.drawerMyResults,
              leading: AppBackButton(onTap: () => context.pop()),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                design.spacing.md,
                design.spacing.sm,
                design.spacing.md,
                design.spacing.xs,
              ),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: design.colors.card,
                    borderRadius: design.radius.pill,
                    boxShadow: design.shadows.surfaceSoft,
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final type in types)
                          _ExamTypeTabChip(
                            label: type,
                            isSelected: type == activeType,
                            onTap: () => notifier.selectTab(type),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: _buildBody(context, state, notifier)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    BPElearnPerformanceState state,
    BpElearnPerformance notifier,
  ) {
    final design = Design.of(context);

    if (state.isInitialLoading) {
      return Skeletonizer(
        enabled: true,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(design.spacing.md),
          child: Column(
            children: [
              const PerformanceStatsGrid(
                summary: PerformanceSummary(
                  totalExams: 33,
                  bestScore: 570,
                  bestMax: 720,
                  bestDate: '18-Jun-2026',
                  avgScore: 429.3,
                  avgPercent: 59.6,
                  bestRank: 3278,
                  bestRankOutOf: 12000,
                ),
              ),
              SizedBox(height: design.spacing.md),
              const PerformanceRankCard(
                rank: PerformanceRank(
                  bestRank: 3278,
                  appeared: 12000,
                  percentile: 72.7,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (state.initialError != null) {
      return AppErrorView(
        message: _formatErrorMessage(state.initialError!),
        onRetry: notifier.refresh,
      );
    }

    return AppRefreshIndicator(
      onRefresh: notifier.refresh,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsets.all(design.spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!state.isScreeningTab) ...[
              PerformanceStatsGrid(
                summary: state.dashboard.valueOrNull?.summary,
              ),
              SizedBox(height: design.spacing.lg),
              PerformanceTrendCard(
                filters: state.filters,
                currentFilter: state.trendFilter,
                onFilterChanged: notifier.updateTrendFilter,
                dashboardAsync: state.dashboard,
              ),
              SizedBox(height: design.spacing.lg),
            ],
            PerformanceHistoryCard(
              filters: state.filters,
              currentFilter: state.historyFilter,
              onFilterChanged: (next) => notifier.updateHistoryFilter(next),
              onPageChanged: notifier.goToHistoryPage,
              historyAsync: state.history,
              isScreeningTab: state.isScreeningTab,
            ),
            if (!state.isScreeningTab) ...[
              SizedBox(height: design.spacing.lg),
              PerformanceRankCard(rank: state.dashboard.valueOrNull?.rank),
              SizedBox(height: design.spacing.lg),
              PerformanceLeaderboardCard(
                filters: state.filters,
                currentFilter: state.leaderboardFilter,
                onFilterChanged: notifier.updateLeaderboardFilter,
                leaderboardAsync: state.leaderboard,
              ),
              SizedBox(height: design.spacing.lg),
              PerformanceSubjectBoardCard(
                filters: state.filters,
                currentFilter: state.subjectBoardFilter,
                onFilterChanged: notifier.updateSubjectBoardFilter,
                subjectBoardAsync: state.subjectBoard,
              ),
              SizedBox(height: design.spacing.lg),
              PerformanceFocusSection(
                focusList: state.dashboard.valueOrNull?.focus ?? const [],
              ),
            ],
            SizedBox(height: design.spacing.xl),
          ],
        ),
      ),
    );
  }

  String _formatErrorMessage(Object error) {
    if (error is ApiException) {
      switch (error.type) {
        case ApiErrorType.notFound:
          return 'No performance results found for your student account.';
        case ApiErrorType.unauthorized:
          return 'Unable to authorize performance results. Please try signing in again.';
        case ApiErrorType.rateLimited:
          final retryAfter = error.data?['retry_after'];
          if (retryAfter != null) {
            return 'Too many requests. Please wait $retryAfter seconds and try again.';
          }
          return 'Too many requests. Please try again in a moment.';
        case ApiErrorType.noInternet:
        case ApiErrorType.timeout:
          return 'Network error while loading results. Pull down or tap retry.';
        default:
          return error.message.isNotEmpty
              ? error.message
              : 'Unable to load performance results.';
      }
    }
    return 'Unable to load performance results.';
  }
}

class _ExamTypeTabChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ExamTypeTabChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return AppSemantics.button(
      label: label,
      selected: isSelected,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              height: 32,
              padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
              decoration: BoxDecoration(
                color: isSelected
                    ? design.colors.primary
                    : design.colors.transparent,
                borderRadius: design.radius.pill,
              ),
              alignment: Alignment.center,
              child: AppText.xs(
                label,
                color: isSelected
                    ? design.colors.onPrimary
                    : design.colors.textSecondary,
                style: isSelected
                    ? const TextStyle(fontWeight: FontWeight.w600)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
