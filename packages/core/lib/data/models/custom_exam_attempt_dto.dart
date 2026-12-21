import 'dart:developer' as dev;

import 'package:flutter/foundation.dart' show kDebugMode;

import '../../utils/time_formatter.dart';
import 'attempt_dto.dart';

/// DTO representing a questionnaire block in custom exam attempt history.
class CustomExamQuestionnaireDto {
  final List<int> subjects;
  final int noOfQuestions;
  final List<String> difficultyLevel;
  final List<String> questionTypes;

  const CustomExamQuestionnaireDto({
    this.subjects = const [],
    this.noOfQuestions = 0,
    this.difficultyLevel = const [],
    this.questionTypes = const [],
  });

  static const Map<String, String> _difficultyMap = {
    'VE': 'Very Easy',
    'E': 'Easy',
    'M': 'Medium',
    'H': 'Hard',
    'VH': 'Very Hard',
  };

  static int? _parseSubjectId(Object? item) {
    if (item is num) return item.toInt();
    if (item is String) return int.tryParse(item.trim());
    // Legacy custom-test records serialize subjects as Django objects ({pk, ...}).
    if (item is Map) {
      final rawId = item['pk'] ?? item['id'];
      if (rawId is num) return rawId.toInt();
      if (rawId is String) return int.tryParse(rawId.trim());
    }
    return null;
  }

  static List<String> _toStringList(Object? raw) {
    if (raw is List) {
      return raw.map((e) => e.toString()).toList();
    }
    if (raw is String && raw.trim().isNotEmpty) {
      return [raw.trim()];
    }
    return const [];
  }

  factory CustomExamQuestionnaireDto.fromJson(Map<String, dynamic> json) {
    final rawSubjects = json['subjects'];
    final parsedSubjects = rawSubjects is List
        ? rawSubjects.map(_parseSubjectId).whereType<int>().toList()
        : const <int>[];

    final rawDifficulties = _toStringList(
      json['difficulty_levels'] ?? json['difficulty_level'],
    );
    final mappedDifficulties = rawDifficulties
        .map((str) => _difficultyMap[str] ?? str)
        .toList();

    final parsedTypes = _toStringList(
      json['question_types'] ?? json['question_type'],
    );

    return CustomExamQuestionnaireDto(
      subjects: parsedSubjects,
      noOfQuestions: (json['no_of_questions'] as num?)?.toInt() ?? 0,
      difficultyLevel: mappedDifficulties,
      questionTypes: parsedTypes,
    );
  }

  Map<String, dynamic> toJson() => {
    'subjects': subjects,
    'no_of_questions': noOfQuestions,
    'difficulty_level': difficultyLevel,
    'question_types': questionTypes,
  };
}

/// DTO representing an attempt item returned by `GET /api/v3/courses/<course_id>/custom-test/`
class CustomExamAttemptDto {
  static const String examModeQuiz = 'quiz';
  static const String examModeRegular = 'regular';

  final int id;
  final String title;
  final String state;
  final String? examMode;
  final String? remainingTime;
  final String? score;
  final int? correctCount;
  final int? incorrectCount;
  final int? totalQuestions;
  final String? date;
  final String? group;
  final List<CustomExamQuestionnaireDto> questionnaires;
  final int? userExamId;
  final int? examId;

  const CustomExamAttemptDto({
    required this.id,
    required this.title,
    required this.state,
    this.examMode,
    this.remainingTime,
    this.score,
    this.correctCount,
    this.incorrectCount,
    this.totalQuestions,
    this.date,
    this.group,
    this.questionnaires = const [],
    this.userExamId,
    this.examId,
  });

  bool get isRunning => state.toLowerCase() == 'running';
  bool get isCompleted => state.toLowerCase() == 'completed';

  /// Effective mode for Resume and Retake flows.
  ///
  /// When `exam_mode` is missing/empty, infers [examModeRegular] only while a
  /// positive `remainingTime` is present; legacy attempts with expired/zero
  /// (`'00:00:00'`) or null `remainingTime` fall back to [examModeQuiz].
  String get effectiveExamMode {
    if (examMode != null && examMode!.trim().isNotEmpty) {
      return examMode!.trim();
    }
    if (remainingTime != null &&
        TimeFormatter.parseDuration(remainingTime!).inSeconds > 0) {
      return examModeRegular;
    }
    return examModeQuiz;
  }

  bool get isQuizMode => effectiveExamMode.toLowerCase() == examModeQuiz;

  /// Primary attempt identifier used for player/resume flows.
  int get activeId => userExamId ?? id;

  /// Identifier used when navigating to review analytics/solutions.
  int get reviewId => userExamId ?? examId ?? id;

  int get calculatedTotalQuestions {
    if (totalQuestions != null && totalQuestions! > 0) return totalQuestions!;
    return questionnaires.fold<int>(0, (sum, q) => sum + q.noOfQuestions);
  }

  String get accuracy {
    final correct = correctCount ?? 0;
    final incorrect = incorrectCount ?? 0;
    final attempted = correct + incorrect;
    if (attempted == 0) return '–';
    final pct = (correct / attempted * 100).round();
    return '$pct%';
  }

  /// Maps this history item into an [AttemptDto] for resume/review flows.
  AttemptDto toAttemptDto() => AttemptDto(
    id: activeId,
    userExamId: userExamId,
    date: date,
    state: state,
    remainingTime: remainingTime,
    score: score,
    correctCount: correctCount,
    incorrectCount: incorrectCount,
    totalQuestions: calculatedTotalQuestions,
    attemptType: isQuizMode
        ? AttemptDto.attemptTypeQuiz
        : AttemptDto.attemptTypeRegular,
  );

  CustomExamAttemptDto copyWith({
    int? id,
    String? title,
    String? state,
    String? examMode,
    String? remainingTime,
    String? score,
    int? correctCount,
    int? incorrectCount,
    int? totalQuestions,
    String? date,
    String? group,
    List<CustomExamQuestionnaireDto>? questionnaires,
    int? userExamId,
    int? examId,
  }) {
    return CustomExamAttemptDto(
      id: id ?? this.id,
      title: title ?? this.title,
      state: state ?? this.state,
      examMode: examMode ?? this.examMode,
      remainingTime: remainingTime ?? this.remainingTime,
      score: score ?? this.score,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      date: date ?? this.date,
      group: group ?? this.group,
      questionnaires: questionnaires ?? this.questionnaires,
      userExamId: userExamId ?? this.userExamId,
      examId: examId ?? this.examId,
    );
  }

  static List<CustomExamQuestionnaireDto> _parseQuestionnaires(Object? raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map(
            (e) => CustomExamQuestionnaireDto.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();
    }
    // Legacy/empty attempts may send '{}' or a single questionnaire object.
    if (raw is Map) {
      if (raw.isEmpty) return const [];
      final map = Map<String, dynamic>.from(raw);
      final hasQuestionnaireFields =
          map.containsKey('no_of_questions') ||
          map.containsKey('subjects') ||
          map.containsKey('difficulty_levels') ||
          map.containsKey('difficulty_level') ||
          map.containsKey('question_types') ||
          map.containsKey('question_type');
      if (hasQuestionnaireFields) {
        return [CustomExamQuestionnaireDto.fromJson(map)];
      }
      if (kDebugMode) {
        dev.log(
          'Ignoring questionnaires map without known fields: ${map.keys.toList()}',
          name: 'CustomExamAttemptDto',
        );
      }
      return const [];
    }
    if (raw != null && kDebugMode) {
      dev.log(
        'Unexpected questionnaires type: ${raw.runtimeType}',
        name: 'CustomExamAttemptDto',
      );
    }
    return const [];
  }

  factory CustomExamAttemptDto.fromJson(Map<String, dynamic> json) {
    return CustomExamAttemptDto(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      state: (json['state'] as String?) ?? 'Completed',
      examMode: (json['exam_mode'] ?? json['test_mode'])?.toString(),
      remainingTime: json['remaining_time'] as String?,
      score: json['score']?.toString(),
      correctCount: (json['correct_count'] as num?)?.toInt(),
      incorrectCount: (json['incorrect_count'] as num?)?.toInt(),
      totalQuestions: (json['total_questions'] as num?)?.toInt(),
      date: json['date'] as String?,
      group: json['group'] as String?,
      questionnaires: _parseQuestionnaires(json['questionnaires']),
      userExamId: ((json['userexam_id'] ?? json['user_exam_id']) as num?)
          ?.toInt(),
      examId: (json['exam_id'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'state': state,
    if (examMode != null) 'exam_mode': examMode,
    if (remainingTime != null) 'remaining_time': remainingTime,
    if (score != null) 'score': score,
    if (correctCount != null) 'correct_count': correctCount,
    if (incorrectCount != null) 'incorrect_count': incorrectCount,
    if (totalQuestions != null) 'total_questions': totalQuestions,
    if (date != null) 'date': date,
    if (group != null) 'group': group,
    'questionnaires': questionnaires.map((q) => q.toJson()).toList(),
    if (userExamId != null) 'userexam_id': userExamId,
    if (examId != null) 'exam_id': examId,
  };
}
