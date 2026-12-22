import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'review_question_html_builder.dart';

/// Card displayed for each question in the post-exam review screen.
///
/// Shows a colour-coded header (correct / incorrect / unanswered), an
/// optional direction passage, and then the question with all options
/// colour-coded to show what was correct and what was selected.
///
/// HTML generation is delegated to [ReviewQuestionHtmlBuilder] so this
/// widget stays focused on layout only.
class ReviewQuestionCard extends StatelessWidget {
  final QuestionDto question;
  final AnswerDto? attemptState;
  final AppLocalizations l10n;
  final bool isCorrect;
  final bool isUnanswered;
  final String questionNumber;
  final bool enableExplicitSkipOption;
  final VoidCallback? onBookmarkToggle;

  const ReviewQuestionCard({
    super.key,
    required this.question,
    required this.attemptState,
    required this.l10n,
    required this.isCorrect,
    required this.isUnanswered,
    required this.questionNumber,
    this.enableExplicitSkipOption = false,
    this.onBookmarkToggle,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final attachments = [
      for (final url in attemptState?.files ?? const <String>[])
        if (Uri.tryParse(url) case final Uri uri)
          if ((uri.scheme == 'https' || uri.scheme == 'http') &&
              uri.host.isNotEmpty)
            uri,
    ];

    return SingleChildScrollView(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: design.spacing.md),
        padding: EdgeInsets.all(design.spacing.lg),
        decoration: BoxDecoration(
          color: design.colors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: design.colors.border),
          boxShadow: design.isDark
              ? []
              : [
                  BoxShadow(
                    color: design.colors.shadow.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Correct / Incorrect / Unanswered badge row
            _QuestionHeader(
              questionNumber: questionNumber,
              isCorrect: isCorrect,
              isUnanswered: isUnanswered,
              explicitlySkipped: attemptState?.explicitlySkipped == true,
              l10n: l10n,
              bookmarkId: question.bookmarkId,
              onBookmarkToggle: onBookmarkToggle,
            ),
            const SizedBox(height: 16),

            // Direction / passage shown above the question when present
            if (question.directionHtml != null &&
                question.directionHtml!.isNotEmpty) ...[
              AppHtml(data: question.directionHtml!, fontSize: 15),
              const SizedBox(height: 16),
              Container(height: 1, color: design.colors.border),
              const SizedBox(height: 16),
            ],

            // Unified question + colour-coded options + explanation
            AppHtml(
              data: ReviewQuestionHtmlBuilder.build(
                question: question,
                attemptState: attemptState,
                enableExplicitSkipOption: enableExplicitSkipOption,
                design: design,
                l10n: l10n,
              ),
              fontSize: 15,
            ),
            for (final (index, uri) in attachments.indexed) ...[
              SizedBox(height: design.spacing.sm),
              Stack(
                children: [
                  Positioned.fill(
                    top: design.spacing.xs,
                    bottom: design.spacing.xs,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: design.colors.surface,
                        borderRadius: design.radius.button,
                        border: Border.all(color: design.colors.border),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: design.spacing.md),
                      Icon(
                        LucideIcons.paperclip,
                        size: design.iconSize.sm,
                        color: design.colors.textPrimary,
                      ),
                      SizedBox(width: design.spacing.sm),
                      Flexible(
                        child: AppText.label(
                          l10n.examFileAttachment(index + 1),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      AppButton.secondary(
                        label: l10n.examFilePreview,
                        foregroundColor: design.colors.primary,
                        backgroundColor: design.colors.transparent,
                        borderColor: design.colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: design.spacing.md,
                        ),
                        onPressed: () => _openAttachment(
                          context,
                          uri,
                          l10n.examFileAttachment(index + 1),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _openAttachment(BuildContext context, Uri uri, String title) {
    final navigator = Navigator.of(context);
    final url = uri.toString();
    navigator.push(
      AppRoute<void>(
        page: LessonDetailShell(
          title: title,
          onBack: () => navigator.pop(),
          child: SafeArea(
            top: false,
            child: uri.path.toLowerCase().endsWith('.pdf')
                ? AppPdfViewer.network(url: url)
                : InteractiveViewer(
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      loadingBuilder: (_, child, progress) => progress == null
                          ? child
                          : const Center(child: AppLoadingIndicator()),
                      errorBuilder: (_, _, _) =>
                          const Center(child: AppErrorView()),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// ── Private sub-widget ────────────────────────────────────────────────────────

class _QuestionHeader extends StatelessWidget {
  final bool explicitlySkipped;
  final String questionNumber;
  final bool isCorrect;
  final bool isUnanswered;
  final AppLocalizations l10n;
  final String? bookmarkId;
  final VoidCallback? onBookmarkToggle;

  const _QuestionHeader({
    required this.questionNumber,
    required this.explicitlySkipped,
    required this.isCorrect,
    required this.isUnanswered,
    required this.l10n,
    this.bookmarkId,
    this.onBookmarkToggle,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final Color bg;
    final Color text;
    final String label;
    final IconData icon;

    if (isUnanswered) {
      bg = design.colors.accent3.withValues(alpha: design.isDark ? 0.2 : 0.1);
      text = design.colors.accent3;
      label = explicitlySkipped
          ? l10n.testExplicitlySkipped
          : l10n.examReviewFilterUnanswered;
      icon = LucideIcons.alertCircle;
    } else if (isCorrect) {
      bg = design.colors.accent4.withValues(alpha: design.isDark ? 0.2 : 0.1);
      text = design.colors.accent4;
      label = l10n.examReviewFilterCorrect;
      icon = LucideIcons.checkCircle2;
    } else {
      bg = design.colors.accent5.withValues(alpha: design.isDark ? 0.2 : 0.1);
      text = design.colors.accent5;
      label = l10n.assessmentIncorrect;
      icon = LucideIcons.xCircle;
    }

    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: design.colors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: text, size: 20),
              const SizedBox(width: 8),
              AppText.title(
                l10n.reviewQuestionLabel(questionNumber),
                color: design.colors.textPrimary,
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: AppText.caption(label, color: text),
              ),
              const SizedBox(width: 8),
              if (onBookmarkToggle != null)
                AppSemantics.button(
                  label: bookmarkId != null
                      ? l10n.bookmarkActionRemoveBookmark
                      : l10n.bookmarkSaveTo,
                  onTap: onBookmarkToggle,
                  child: GestureDetector(
                    onTap: onBookmarkToggle,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        bookmarkId != null
                            ? LucideIcons.bookmarkOff
                            : LucideIcons.bookmark,
                        size: 20,
                        color: bookmarkId != null
                            ? design.colors.primary
                            : design.colors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
