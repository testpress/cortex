/// Exam DTO — represents a single exam's metadata.
class ExamDto {
  final String id;
  final String? slug;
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
  final bool? enforceContinuousTimer;
  final bool allowRetake;
  final int maxRetakes;
  final bool enableQuizMode;
  final String? startDate;
  final String? endDate;
  final String? gracePeriod;
  final bool allowPreemptiveSectionEnding;

  bool get pausesTimer =>
      enforceContinuousTimer == false && !disableAttemptResume;

  const ExamDto({
    required this.id,
    this.slug,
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
    this.enforceContinuousTimer,
    this.allowRetake = true,
    this.maxRetakes = -1,
    this.enableQuizMode = false,
    this.startDate,
    this.endDate,
    this.gracePeriod,
    this.allowPreemptiveSectionEnding = false,
  });

  factory ExamDto.fromJson(Map<String, dynamic> json) {
    return ExamDto(
      id: (json['id'] ?? '').toString(),
      slug: json['slug'] as String?,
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
      enforceContinuousTimer: json.containsKey('enforce_continuous_timer')
          ? (json['enforce_continuous_timer'] as bool? ?? false)
          : null,
      allowRetake: json['allow_retake'] as bool? ?? true,
      maxRetakes: json['max_retakes'] as int? ?? -1,
      enableQuizMode: json['enable_quiz_mode'] as bool? ?? false,
      startDate: json['start_date'] as String?,
      endDate: json['end_date'] as String?,
      gracePeriod: json['grace_period']?.toString(),
      allowPreemptiveSectionEnding:
          json['allow_preemptive_section_ending'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'slug': slug,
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
      if (enforceContinuousTimer != null)
        'enforce_continuous_timer': enforceContinuousTimer,
      'allow_retake': allowRetake,
      'max_retakes': maxRetakes,
      'enable_quiz_mode': enableQuizMode,
      'start_date': startDate,
      'end_date': endDate,
      'grace_period': gracePeriod,
      'allow_preemptive_section_ending': allowPreemptiveSectionEnding,
    };
  }
}
