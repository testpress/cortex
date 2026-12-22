/// Exam DTO — represents a single exam's metadata.
class ExamDto {
  final String id;
  final String? slug;
  final Map<String, String> languages;
  final String title;
  final String duration;
  final int questionCount;
  final bool hasInstructions;
  final String attemptsUrl;
  final String? state;
  final String? markPerQuestion;
  final String? negativeMarks;
  final int pausedAttemptsCount;
  final bool disableAttemptResume;
  final bool enforceContinuousTimer;
  final bool allowRetake;
  final int maxRetakes;
  final bool enableQuizMode;
  final bool enableExplicitSkipOption;
  final bool showAnalytics;
  final String? startDate;
  final String? endDate;
  final String? gracePeriod;
  final bool allowPreemptiveSectionEnding;

  /// Older payloads without the continuous timer setting allow pausing time.
  bool get pausesTimer => !enforceContinuousTimer && !disableAttemptResume;

  const ExamDto({
    required this.id,
    this.slug,
    this.languages = const {},
    required this.title,
    required this.duration,
    required this.questionCount,
    this.hasInstructions = false,
    required this.attemptsUrl,
    this.state,
    this.markPerQuestion,
    this.negativeMarks,
    this.pausedAttemptsCount = 0,
    this.disableAttemptResume = false,
    this.enforceContinuousTimer = false,
    this.allowRetake = true,
    this.maxRetakes = -1,
    this.enableQuizMode = false,
    this.enableExplicitSkipOption = false,
    this.showAnalytics = false,
    this.startDate,
    this.endDate,
    this.gracePeriod,
    this.allowPreemptiveSectionEnding = false,
  });

  ExamDto copyWith({
    String? id,
    String? slug,
    Map<String, String>? languages,
    String? title,
    String? duration,
    int? questionCount,
    bool? hasInstructions,
    String? attemptsUrl,
    String? state,
    String? markPerQuestion,
    String? negativeMarks,
    int? pausedAttemptsCount,
    bool? disableAttemptResume,
    bool? enforceContinuousTimer,
    bool? allowRetake,
    int? maxRetakes,
    bool? enableQuizMode,
    bool? enableExplicitSkipOption,
    bool? showAnalytics,
    String? startDate,
    String? endDate,
    String? gracePeriod,
    bool? allowPreemptiveSectionEnding,
  }) {
    return ExamDto(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      languages: languages ?? this.languages,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      questionCount: questionCount ?? this.questionCount,
      hasInstructions: hasInstructions ?? this.hasInstructions,
      attemptsUrl: attemptsUrl ?? this.attemptsUrl,
      state: state ?? this.state,
      markPerQuestion: markPerQuestion ?? this.markPerQuestion,
      negativeMarks: negativeMarks ?? this.negativeMarks,
      pausedAttemptsCount: pausedAttemptsCount ?? this.pausedAttemptsCount,
      disableAttemptResume: disableAttemptResume ?? this.disableAttemptResume,
      enforceContinuousTimer:
          enforceContinuousTimer ?? this.enforceContinuousTimer,
      allowRetake: allowRetake ?? this.allowRetake,
      maxRetakes: maxRetakes ?? this.maxRetakes,
      enableQuizMode: enableQuizMode ?? this.enableQuizMode,
      enableExplicitSkipOption:
          enableExplicitSkipOption ?? this.enableExplicitSkipOption,
      showAnalytics: showAnalytics ?? this.showAnalytics,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      gracePeriod: gracePeriod ?? this.gracePeriod,
      allowPreemptiveSectionEnding:
          allowPreemptiveSectionEnding ?? this.allowPreemptiveSectionEnding,
    );
  }

  factory ExamDto.fromJson(Map<String, dynamic> json) {
    return ExamDto(
      id: (json['id'] ?? '').toString(),
      slug: json['slug'] as String?,
      languages: parseLanguages(json['languages']),
      title: json['title'] as String? ?? '',
      duration: json['duration'] as String? ?? '01:00:00',
      questionCount:
          (json['questions_count'] ?? json['number_of_questions']) as int? ?? 0,
      hasInstructions: json['has_instructions'] as bool? ?? false,
      attemptsUrl: json['attempts_url'] as String? ?? '',
      state: json['state'] as String?,
      markPerQuestion: json['mark_per_question'] as String?,
      negativeMarks: json['negative_marks'] as String?,
      pausedAttemptsCount: json['paused_attempts_count'] as int? ?? 0,
      disableAttemptResume: json['disable_attempt_resume'] as bool? ?? false,
      enforceContinuousTimer:
          json['enforce_continuous_timer'] as bool? ?? false,
      allowRetake: json['allow_retake'] as bool? ?? true,
      maxRetakes: json['max_retakes'] as int? ?? -1,
      enableQuizMode: json['enable_quiz_mode'] as bool? ?? false,
      enableExplicitSkipOption: json['enable_explicit_skip_option'] == true,
      showAnalytics: json['show_analytics'] == true,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      gracePeriod: json['grace_period']?.toString(),
      allowPreemptiveSectionEnding:
          json['allow_preemptive_section_ending'] as bool? ?? false,
    );
  }

  static Map<String, String> parseLanguages(Object? value) {
    final languages = <String, String>{};
    if (value is! List) return languages;
    for (final item in value) {
      final rawCode = item is Map ? item['code'] : item;
      if (rawCode is! String || rawCode.trim().isEmpty) continue;
      final code = rawCode.trim().toLowerCase();
      final title = item is Map ? item['title'] : null;
      languages[code] = title is String ? title : '';
    }
    return languages;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
      if (languages.isNotEmpty)
        'languages': [
          for (final entry in languages.entries)
            {'code': entry.key, 'title': entry.value},
        ],
      'title': title,
      'duration': duration,
      'questions_count': questionCount,
      'has_instructions': hasInstructions,
      'attempts_url': attemptsUrl,
      'state': state,
      'mark_per_question': markPerQuestion,
      'negative_marks': negativeMarks,
      'paused_attempts_count': pausedAttemptsCount,
      'disable_attempt_resume': disableAttemptResume,
      'enforce_continuous_timer': enforceContinuousTimer,
      'allow_retake': allowRetake,
      'max_retakes': maxRetakes,
      'enable_quiz_mode': enableQuizMode,
      'enable_explicit_skip_option': enableExplicitSkipOption,
      'show_analytics': showAnalytics,
      'start_date': startDate,
      'end_date': endDate,
      'grace_period': gracePeriod,
      'allow_preemptive_section_ending': allowPreemptiveSectionEnding,
    };
  }
}
