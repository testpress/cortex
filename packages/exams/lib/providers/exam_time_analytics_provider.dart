import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'exam_providers.dart';

part 'exam_time_analytics_provider.g.dart';

/// Returns the attempt ID when [exam] enables time analytics and [attempt] is
/// completed.
int? eligibleTimeAnalyticsAttemptId(ExamDto? exam, AttemptDto? attempt) {
  if (exam?.showAnalytics != true ||
      attempt?.state?.toLowerCase() != 'completed') {
    return null;
  }
  return attempt?.activeId;
}

/// Loads the report after verifying eligibility when a restored route has no
/// review payload.
@Riverpod(dependencies: [examRepository])
Future<List<ReviewItemDto>?> examTimeAnalytics(
  Ref ref,
  int attemptId, {
  String? restoreContentId,
}) async {
  final repository = ref.watch(examRepositoryProvider);

  if (restoreContentId != null) {
    final (showAnalytics, attempts) = await (
      repository.getExamShowAnalytics(restoreContentId),
      repository.getAttempts(ApiEndpoints.lessonAttempts(restoreContentId)),
    ).wait;
    if (!showAnalytics) return null;

    if (!attempts.any(
      (attempt) =>
          attempt.activeId == attemptId &&
          attempt.state?.toLowerCase() == 'completed',
    )) {
      return null;
    }
  }

  return repository.getReviewItems(
    ApiEndpoints.solutionsReview(attemptId.toString()),
  );
}
