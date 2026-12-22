class AnswerDto {
  final String questionId;
  final List<String> selectedOptionIds;
  final List<int> selectedAnswers;
  final bool review;
  final bool? explicitlySkipped;
  final String? result;
  final String? shortText;
  final String? essayText;
  final List<String>? files;

  bool get isMarked => review;
  List<String> get selectedOptions => selectedOptionIds;
  bool get hasAnswer =>
      selectedOptionIds.isNotEmpty ||
      (shortText != null && shortText!.trim().isNotEmpty) ||
      (essayText != null && essayText!.trim().isNotEmpty) ||
      (files?.isNotEmpty ?? false);

  AnswerDto({
    required this.questionId,
    required List<dynamic> selectedOptions,
    bool? isMarked,
    bool review = false,
    this.explicitlySkipped,
    this.result,
    this.shortText,
    this.essayText,
    this.files,
  }) : review = review || (isMarked ?? false),
       selectedOptionIds = selectedOptions.map((e) => e.toString()).toList(),
       selectedAnswers = selectedOptions
           .map((e) => int.tryParse(e.toString()) ?? 0)
           .where((id) => id != 0)
           .toList();

  Map<String, dynamic> toJson({bool? review}) {
    return {
      'selected_answers': selectedAnswers,
      'review': review ?? this.review,
      'result': result,
      if (explicitlySkipped != null) 'explicitly_skipped': explicitlySkipped,
      if (shortText != null) 'short_text': shortText,
      if (essayText != null) 'essay_text': essayText,
      if (files != null) 'files': files,
    };
  }

  static String fileStoragePath(String url) {
    final segments = Uri.parse(url).pathSegments;
    final root = segments.indexOf('institute');
    if (root < 0 || root == segments.length - 1) {
      throw const FormatException('Invalid exam file storage path.');
    }
    return segments.skip(root).join('/');
  }
}
