import 'package:flutter/widgets.dart';
import 'package:core/core.dart';

/// Displays a modal dialog allowing the user to rename a custom exam attempt.
Future<String?> showCustomExamRenameDialog(
  BuildContext context, {
  required String currentTitle,
}) {
  final l10n = context.l10n;
  final design = Design.of(context);

  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: false,
    barrierLabel: l10n.customExamHistoryRenameDialogTitle,
    barrierColor: design.colors.shadow.withValues(alpha: 0.6),
    pageBuilder: (dialogContext, anim1, anim2) {
      return _CustomExamRenameDialogContent(
        currentTitle: currentTitle,
        onCancel: () => Navigator.of(dialogContext).pop(),
        onSave: (title) => Navigator.of(dialogContext).pop(title),
      );
    },
  );
}

class _CustomExamRenameDialogContent extends StatefulWidget {
  const _CustomExamRenameDialogContent({
    required this.currentTitle,
    required this.onCancel,
    required this.onSave,
  });

  final String currentTitle;
  final VoidCallback onCancel;
  final ValueChanged<String> onSave;

  @override
  State<_CustomExamRenameDialogContent> createState() =>
      _CustomExamRenameDialogContentState();
}

class _CustomExamRenameDialogContentState
    extends State<_CustomExamRenameDialogContent> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentTitle);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = context.l10n;
    final isValid = _controller.text.trim().isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 480),
          margin: EdgeInsets.all(design.spacing.xl),
          padding: EdgeInsets.all(design.spacing.lg),
          decoration: BoxDecoration(
            color: design.colors.card,
            borderRadius: design.radius.card,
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
              AppSemantics.header(
                label: l10n.customExamHistoryRenameDialogTitle,
                child: AppText.title(
                  l10n.customExamHistoryRenameDialogTitle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              SizedBox(height: design.spacing.md),
              AppTextField(
                label: '',
                hintText: l10n.customExamHistoryRenameHint,
                controller: _controller,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                onSubmitted: isValid
                    ? (_) => widget.onSave(_controller.text.trim())
                    : null,
              ),
              SizedBox(height: design.spacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppButton.secondary(
                    label: l10n.labelCancel,
                    borderColor: design.isDark
                        ? design.colors.border
                        : design.colors.textTertiary.withValues(alpha: 0.5),
                    padding: EdgeInsets.symmetric(
                      horizontal: design.spacing.md,
                      vertical: design.spacing.sm,
                    ),
                    onPressed: widget.onCancel,
                  ),
                  SizedBox(width: design.spacing.sm),
                  AppButton.primary(
                    label: l10n.labelSave,
                    padding: EdgeInsets.symmetric(
                      horizontal: design.spacing.md,
                      vertical: design.spacing.sm,
                    ),
                    onPressed: isValid
                        ? () => widget.onSave(_controller.text.trim())
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
