import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/exam_providers.dart';

class BaseReviewDialog extends StatefulWidget {
  final String title;
  final Widget Function(TextEditingController) contentBuilder;
  final String submitLabel;
  final Color submitColor;
  final VoidCallback onCancel;
  final Function(String) onSubmit;
  final DesignConfig design;

  const BaseReviewDialog({
    super.key,
    required this.title,
    required this.contentBuilder,
    required this.submitLabel,
    required this.submitColor,
    required this.onCancel,
    required this.onSubmit,
    required this.design,
  });

  @override
  State<BaseReviewDialog> createState() => _BaseReviewDialogState();
}

class _BaseReviewDialogState extends State<BaseReviewDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: widget.design.spacing.md,
          vertical: widget.design.spacing.xl,
        ),
        decoration: BoxDecoration(
          color: widget.design.colors.card,
          borderRadius: BorderRadius.circular(16),
          border: widget.design.isDark
              ? Border.all(color: widget.design.colors.border)
              : null,
          boxShadow: [
            BoxShadow(
              color: widget.design.colors.shadow.withValues(
                alpha: widget.design.isDark ? 0.4 : 0.1,
              ),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: 0,
              ),
              child: AppText.headline(
                widget.title,
                color: widget.design.colors.textPrimary,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: widget.contentBuilder(_controller),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton(
                    label: L10n.of(context).labelCancel,
                    onPressed: widget.onCancel,
                    variant: AppButtonVariant.secondary,
                    borderColor: widget.design.colors.border,
                    foregroundColor: widget.design.colors.textPrimary,
                  ),
                  const SizedBox(width: 12),
                  AppButton(
                    label: widget.submitLabel,
                    onPressed: () => widget.onSubmit(_controller.text),
                    backgroundColor: widget.submitColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportReviewDialog extends ConsumerStatefulWidget {
  final String questionId;
  final int questionNumber;
  final AppLocalizations l10n;
  final BuildContext parentContext;

  const ReportReviewDialog({
    super.key,
    required this.questionId,
    required this.questionNumber,
    required this.l10n,
    required this.parentContext,
  });

  @override
  ConsumerState<ReportReviewDialog> createState() => _ReportReviewDialogState();
}

enum QuestionReportType {
  errorInQuestion(1),
  incorrectAnswer(2),
  noExplanation(3),
  incompleteExplanation(4),
  others(5);

  final int id;
  const QuestionReportType(this.id);
}

class _ReportReviewDialogState extends ConsumerState<ReportReviewDialog> {
  int _selectedIndex = -1;
  bool _isSubmitting = false;
  bool _showReasonError = false;
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_isSubmitting) return;
    if (_selectedIndex == -1) {
      setState(() => _showReasonError = true);
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
      return;
    }

    setState(() => _isSubmitting = true);

    final questionId = widget.questionId;
    final examIdStr = ref.read(examAttemptProvider).exam?.id;
    final examId = examIdStr != null ? int.tryParse(examIdStr) : null;

    String? errorText;

    try {
      await ref
          .read(examRepositoryProvider)
          .reportQuestion(
            questionId: questionId,
            type: QuestionReportType.values[_selectedIndex].id,
            description: _controller.text.trim(),
            examId: examId,
          );
    } catch (e) {
      errorText = e is ApiException
          ? e.message
          : widget.l10n.reviewReportFailed;
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Navigator.pop(context);

    if (!widget.parentContext.mounted) return;

    if (errorText == null) {
      AppToast.show(
        widget.parentContext,
        message: widget.l10n.reviewReportSuccess,
      );
    } else {
      AppToast.show(widget.parentContext, message: errorText, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final spacing = design.spacing;
    final title = widget.l10n.reviewReportIssueTitle;
    final reportColor = design.colors.error;
    final onReportColor = design.colors.onError;
    final reportTint = reportColor.withValues(
      alpha: design.isDark ? 0.2 : 0.08,
    );
    final buttonPadding = EdgeInsets.symmetric(
      horizontal: spacing.md,
      vertical: spacing.sm,
    );
    final options = [
      widget.l10n.reviewReportOptionErrorInQuestion,
      widget.l10n.reviewReportOptionIncorrectAnswer,
      widget.l10n.reviewReportOptionNoExplanation,
      widget.l10n.reviewReportOptionIncompleteExplanation,
      widget.l10n.reviewReportOptionOthers,
    ];

    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.xl,
        ),
        decoration: BoxDecoration(
          color: design.colors.card,
          borderRadius: design.radius.dialog,
          border: design.isDark
              ? Border.all(color: design.colors.border)
              : null,
          boxShadow: [
            BoxShadow(
              color: design.colors.shadow.withValues(
                alpha: design.isDark ? 0.4 : 0.1,
              ),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(
                left: spacing.lg,
                right: spacing.lg,
                top: spacing.lg,
              ),
              child: AppSemantics.header(
                label: title,
                child: AppText.title(title),
              ),
            ),
            SizedBox(height: spacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: RawScrollbar(
                controller: _scrollController,
                thumbVisibility: true,
                thumbColor: design.colors.textSecondary.withValues(
                  alpha: design.isDark ? 0.6 : 0.4,
                ),
                radius: Radius.circular(design.radius.md),
                thickness: 6,
                crossAxisMargin: 6,
                mainAxisMargin: 6,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(horizontal: spacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.bodySmall(
                        widget.l10n.reviewReportIssueWithQuestion(
                          widget.questionNumber,
                        ),
                        color: design.colors.textSecondary,
                      ),
                      if (_showReasonError) ...[
                        SizedBox(height: spacing.sm),
                        // AppSemantics has no live-region helper to announce this error.
                        Semantics(
                          liveRegion: true,
                          child: AppText.labelSmall(
                            widget.l10n.reviewReportReasonRequired,
                            color: reportColor,
                          ),
                        ),
                      ],
                      SizedBox(height: spacing.md),
                      ...List.generate(options.length, (index) {
                        final isSelected = _selectedIndex == index;
                        void selectReason() {
                          setState(() {
                            _selectedIndex = index;
                            _showReasonError = false;
                          });
                        }

                        return Padding(
                          padding: EdgeInsets.only(bottom: spacing.sm),
                          child: AppSemantics.button(
                            label: options[index],
                            selected: isSelected,
                            onTap: selectReason,
                            child: GestureDetector(
                              onTap: selectReason,
                              child: Container(
                                constraints: const BoxConstraints(
                                  minHeight: 48,
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: spacing.md,
                                  vertical: spacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? reportTint
                                      : design.colors.card,
                                  border: Border.all(
                                    color: isSelected
                                        ? reportColor
                                        : design.colors.border,
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: design.iconSize.md,
                                      height: design.iconSize.md,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? reportColor
                                              : design.colors.textTertiary,
                                          width: 2,
                                        ),
                                        color: isSelected
                                            ? reportColor
                                            : design.colors.card,
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: spacing.sm,
                                                height: spacing.sm,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: onReportColor,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    SizedBox(width: spacing.sm),
                                    Expanded(
                                      child: AppText.bodySmall(options[index]),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      ReviewTextField(
                        hint: widget.l10n.reviewReportDetailsHint,
                        design: design,
                        maxLines: 3,
                        controller: _controller,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(spacing.lg),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: spacing.sm,
                  runSpacing: spacing.sm,
                  children: [
                    AppButton.secondary(
                      label: widget.l10n.labelCancel,
                      onPressed: () => Navigator.pop(context),
                      padding: buttonPadding,
                    ),
                    AppButton.primary(
                      label: widget.l10n.reviewSubmitReport,
                      onPressed: _isSubmitting ? null : _submitReport,
                      backgroundColor: reportColor,
                      foregroundColor: onReportColor,
                      padding: buttonPadding,
                      loading: _isSubmitting,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewTextField extends StatefulWidget {
  final String hint;
  final DesignConfig design;
  final int maxLines;
  final TextEditingController? controller;

  const ReviewTextField({
    super.key,
    required this.hint,
    required this.design,
    this.maxLines = 4,
    this.controller,
  });

  @override
  State<ReviewTextField> createState() => _ReviewTextFieldState();
}

class _ReviewTextFieldState extends State<ReviewTextField> {
  late final TextEditingController _controller;
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final design = widget.design;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: design.spacing.md,
        vertical: design.spacing.sm,
      ),
      decoration: BoxDecoration(
        color: design.colors.card,
        border: Border.all(color: design.colors.border),
        borderRadius: BorderRadius.circular(design.radius.md),
      ),
      child: Stack(
        children: [
          if (_controller.text.isEmpty)
            AppText.bodySmall(widget.hint, color: design.colors.textTertiary),
          EditableText(
            controller: _controller,
            focusNode: _focusNode,
            style: design.typography.bodySmall,
            cursorColor: design.colors.primary,
            backgroundCursorColor: design.colors.surfaceVariant,
            maxLines: widget.maxLines,
            minLines: widget.maxLines,
            selectionColor: design.colors.primary.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }
}
