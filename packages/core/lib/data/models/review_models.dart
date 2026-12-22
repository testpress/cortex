import 'question_dto.dart';
import 'answer_dto.dart';
import 'paginated_response_dto.dart';

class SubjectAnalyticsDto {
  final int id;
  final String name;
  final int totalQuestionCount;
  final int correctAnswerCount;
  final int incorrectAnswerCount;
  final int unansweredCount;
  final double correctPercentage;
  final int? parentId;
  final bool isLeaf;

  const SubjectAnalyticsDto({
    required this.id,
    required this.name,
    required this.totalQuestionCount,
    required this.correctAnswerCount,
    required this.incorrectAnswerCount,
    required this.unansweredCount,
    required this.correctPercentage,
    this.parentId,
    this.isLeaf = true,
  });

  double get incorrectPercentage => totalQuestionCount == 0
      ? 0.0
      : (incorrectAnswerCount / totalQuestionCount * 100);
  double get unansweredPercentage => totalQuestionCount == 0
      ? 0.0
      : (unansweredCount / totalQuestionCount * 100);

  double get accuracy {
    final totalAnswered = correctAnswerCount + incorrectAnswerCount;
    if (totalAnswered == 0) return 0.0;
    return (correctAnswerCount / totalAnswered) * 100;
  }

  factory SubjectAnalyticsDto.fromJson(Map<String, dynamic> json) {
    final int totalQuestionCount =
        json['total'] as int? ?? json['total_count'] as int? ?? 0;
    final int correctAnswerCount =
        json['correct'] as int? ?? json['correct_answers_count'] as int? ?? 0;
    final int incorrectAnswerCount =
        json['incorrect'] as int? ??
        json['incorrect_answers_count'] as int? ??
        0;
    // API doesn't always return correct_percentage — derive it when absent
    final double correctPct =
        (json['correct_percentage'] as num?)?.toDouble() ??
        (json['percentage'] as num?)?.toDouble() ??
        (totalQuestionCount > 0
            ? (correctAnswerCount / totalQuestionCount * 100)
            : 0.0);
    return SubjectAnalyticsDto(
      id: json['id'] as int? ?? 0,
      name: (json['name'] ?? '').toString(),
      totalQuestionCount: totalQuestionCount,
      correctAnswerCount: correctAnswerCount,
      incorrectAnswerCount: incorrectAnswerCount,
      unansweredCount:
          json['unanswered'] as int? ?? json['unanswered_count'] as int? ?? 0,
      correctPercentage: correctPct,
      parentId: json['parent'] as int? ?? json['parent_id'] as int?,
      isLeaf: json['leaf'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'total': totalQuestionCount,
      'correct': correctAnswerCount,
      'incorrect': incorrectAnswerCount,
      'unanswered': unansweredCount,
      'correct_percentage': correctPercentage,
      'parent': parentId,
      'leaf': isLeaf,
    };
  }

  static PaginatedResponseDto<SubjectAnalyticsDto> paginatedFromJson(
    Map<String, dynamic> data,
  ) {
    final results = data['results'] as Map<String, dynamic>? ?? {};
    final subjectsData = results['subjects'] as List<dynamic>? ?? [];
    final statsData = results['subject_stats'] as List<dynamic>? ?? [];

    final statsMap = {
      for (final stat in statsData)
        if (stat['subject_id'] != null) stat['subject_id'].toString(): stat,
    };

    final mergedList = <SubjectAnalyticsDto>[];
    for (final subject in subjectsData) {
      final id = subject['id']?.toString();
      if (id != null) {
        final stat = statsMap[id] as Map<String, dynamic>? ?? {};
        final mergedJson = {...subject as Map<String, dynamic>, ...stat};
        mergedList.add(SubjectAnalyticsDto.fromJson(mergedJson));
      }
    }

    return PaginatedResponseDto<SubjectAnalyticsDto>(
      count: data['count'] as int? ?? mergedList.length,
      next: data['next']?.toString(),
      previous: data['previous']?.toString(),
      results: mergedList,
    );
  }
}

class ReviewAnswerDto {
  final int id;
  final String textHtml;
  final bool isCorrect;

  const ReviewAnswerDto({
    required this.id,
    required this.textHtml,
    required this.isCorrect,
  });

  factory ReviewAnswerDto.fromJson(Map<String, dynamic> json) {
    return ReviewAnswerDto(
      id: json['id'] as int? ?? 0,
      textHtml: (json['text_html'] ?? json['text'] ?? '').toString(),
      isCorrect: json['is_correct'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'text_html': textHtml, 'is_correct': isCorrect};
  }
}

class ReviewQuestionDto {
  final int id;
  final String questionHtml;
  final String? direction;
  final String? explanationHtml;
  final String type;
  final String? subject;
  final List<ReviewAnswerDto> answers;
  final String? language;
  final double? percentageGotCorrect;
  final List<QuestionDto> translations;

  const ReviewQuestionDto({
    required this.id,
    required this.questionHtml,
    this.direction,
    this.explanationHtml,
    required this.type,
    this.subject,
    required this.answers,
    this.language,
    this.percentageGotCorrect,
    this.translations = const [],
  });

  factory ReviewQuestionDto.fromJson(Map<String, dynamic> json) {
    final answersList = json['answers'] as List<dynamic>? ?? [];
    return ReviewQuestionDto(
      id: json['id'] as int? ?? 0,
      questionHtml: (json['question_html'] ?? '').toString(),
      direction: json['direction']?.toString(),
      explanationHtml: (json['explanation_html'] ?? json['explanation'] ?? '')
          .toString(),
      type: (json['type'] ?? 'R').toString(),
      subject: json['subject']?.toString(),
      language: (json['language'] as String?)?.trim().toLowerCase(),
      percentageGotCorrect: double.tryParse(
        json['percentage_got_correct']?.toString() ?? '',
      ),
      translations: [
        for (final value in json['translations'] as List? ?? const [])
          if (value is Map<String, dynamic>) QuestionDto.fromJson(value),
      ],
      answers: answersList
          .map((a) => ReviewAnswerDto.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_html': questionHtml,
      'direction': direction,
      'explanation_html': explanationHtml,
      'type': type,
      'subject': subject,
      'answers': answers.map((a) => a.toJson()).toList(),
      if (language != null) 'language': language,
      if (percentageGotCorrect != null)
        'percentage_got_correct': percentageGotCorrect,
      if (translations.isNotEmpty)
        'translations': translations.map((value) => value.toJson()).toList(),
    };
  }
}

class ReviewItemDto {
  final String id;
  final int index;
  final List<int> selectedAnswers;
  final bool explicitlySkipped;
  final String? result;
  final String? marks;
  final String? duration;
  final String? averageDuration;
  final String? bestDuration;
  final int? bookmarkId;
  final int? correctPercentage;
  final String? shortText;
  final String? essayText;
  final List<String> fileUrls;
  final ReviewQuestionDto question;

  const ReviewItemDto({
    required this.id,
    required this.index,
    required this.selectedAnswers,
    this.explicitlySkipped = false,
    this.result,
    this.marks,
    this.duration,
    this.averageDuration,
    this.bestDuration,
    this.bookmarkId,
    this.correctPercentage,
    this.shortText,
    this.essayText,
    this.fileUrls = const [],
    required this.question,
  });

  factory ReviewItemDto.fromJson(Map<String, dynamic> json) {
    final selectedList = json['selected_answers'] as List<dynamic>? ?? [];
    return ReviewItemDto(
      id: (json['id'] ?? '').toString(),
      index: (json['order'] ?? json['index']) as int? ?? 0,
      selectedAnswers: selectedList
          .map((s) => int.parse(s.toString()))
          .toList(),
      result: json['result']?.toString(),
      explicitlySkipped: json['explicitly_skipped'] == true,
      marks: json['marks']?.toString(),
      duration: json['duration']?.toString(),
      averageDuration: json['average_duration']?.toString(),
      bestDuration: json['best_duration']?.toString(),
      bookmarkId: (json['bookmark_id'] as num?)?.toInt(),
      correctPercentage: (json['correct_percentage'] as num?)?.toInt(),
      shortText: json['short_text']?.toString(),
      essayText: json['essay_text']?.toString(),
      fileUrls: [
        for (final file in json['files'] as List<dynamic>? ?? const [])
          if (file is Map)
            if (file['url'] case final String url when url.isNotEmpty) url,
      ],
      question: ReviewQuestionDto.fromJson(
        json['question'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'index': index,
      'selected_answers': selectedAnswers,
      'explicitly_skipped': explicitlySkipped,
      'result': result,
      'marks': marks,
      'duration': duration,
      'average_duration': averageDuration,
      'best_duration': bestDuration,
      'bookmark_id': bookmarkId,
      'correct_percentage': correctPercentage,
      if (shortText != null) 'short_text': shortText,
      if (essayText != null) 'essay_text': essayText,
      if (fileUrls.isNotEmpty)
        'files': [
          for (final url in fileUrls) {'url': url},
        ],
      'question': question.toJson(),
    };
  }

  QuestionDto toQuestionDto() {
    return QuestionDto(
      id: question.id.toString(),
      text: question.questionHtml,
      directionHtml: question.direction,
      type: QuestionDto.normalizeType(question.type),
      explanation: question.explanationHtml,
      language: question.language,
      translations: question.translations,
      options: question.answers
          .map(
            (ans) =>
                QuestionOptionDto(id: ans.id.toString(), text: ans.textHtml),
          )
          .toList(),
      correctOptionIds: question.answers
          .where((ans) => ans.isCorrect)
          .map((ans) => ans.id.toString())
          .toList(),
      subject: question.subject ?? 'General',
      answerUrl: '',
      order: index,
      bookmarkId: bookmarkId?.toString(),
      userSelectedAnswerId: id,
      shortText: shortText,
      essayText: essayText,
    );
  }

  AnswerDto toAnswerDto() {
    return AnswerDto(
      questionId: question.id.toString(),
      selectedOptions: selectedAnswers,
      explicitlySkipped: explicitlySkipped,
      result: result,
      shortText: shortText,
      essayText: essayText,
      files: fileUrls.isEmpty ? null : fileUrls,
    );
  }
}
