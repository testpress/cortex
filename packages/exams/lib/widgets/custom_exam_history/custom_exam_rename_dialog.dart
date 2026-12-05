import 'package:flutter/widgets.dart';
import 'package:core/core.dart';

/// Displays a modal dialog allowing the user to rename a custom exam attempt.
Future<String?> showCustomExamRenameDialog(
  BuildContext context, {
  required String currentTitle,
}) {
  final design = Design.of(context);
  final l10n = context.l10n;
  final controller = TextEditingController(text: currentTitle);

  return showGeneralDialog<String>(
    context: context,
    barrierDismissible: false,
    barrierLabel: l10n.customExamHistoryRenameDialogTitle,
    barrierColor: design.colors.shadow.withValues(alpha: 0.6),
    pageBuilder: (dialogContext, anim1, anim2) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          final isValid = controller.text.trim().isNotEmpty;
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
                      controller: controller,
                      autofocus: true,
                      onChanged: (_) => setDialogState(() {}),
                    ),
                    SizedBox(height: design.spacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AppButton.secondary(
                          label: l10n.labelCancel,
                          borderColor: design.isDark
                              ? design.colors.border
                              : design.colors.textTertiary.withValues(
                                  alpha: 0.5,
                                ),
                          padding: EdgeInsets.symmetric(
                            horizontal: design.spacing.md,
                            vertical: design.spacing.sm,
                          ),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                        SizedBox(width: design.spacing.sm),
                        AppButton.primary(
                          label: l10n.labelSave,
                          padding: EdgeInsets.symmetric(
                            horizontal: design.spacing.md,
                            vertical: design.spacing.sm,
                          ),
                          onPressed: isValid
                              ? () => Navigator.of(
                                  dialogContext,
                                ).pop(controller.text.trim())
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
