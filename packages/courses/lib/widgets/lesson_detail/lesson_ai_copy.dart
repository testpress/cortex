import 'package:core/core.dart';
import 'package:core/data/data.dart';

/// Lesson-type-aware copy lookup for LearnLens AI Chat and AI Practice Quiz.
class LessonAiCopy {
  const LessonAiCopy._();

  static String greeting(AppLocalizations l10n, LessonType type) =>
      switch (type) {
        LessonType.pdf => l10n.pdfAiGreeting,
        _ => l10n.videoAiGreeting,
      };

  static String mcqSubtitle(AppLocalizations l10n, LessonType type) =>
      switch (type) {
        LessonType.pdf => l10n.pdfMcqPracticeQuizSubtitle,
        _ => l10n.videoMcqPracticeQuizSubtitle,
      };

  static String mcqEmptyDescription(AppLocalizations l10n, LessonType type) =>
      switch (type) {
        LessonType.pdf => l10n.pdfMcqNoQuestionsDesc,
        _ => l10n.videoMcqNoQuestionsDesc,
      };
}
