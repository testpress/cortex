import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

Future<String?> showExamLanguagePicker(
  BuildContext context, {
  required Map<String, String> languages,
  String? selectedLanguage,
  String? confirmLabel,
}) async {
  if (languages.length < 2) return null;

  final design = Design.of(context);
  final l10n = L10n.of(context);
  final title = l10n.examChooseLanguage;
  var selected = languages.containsKey(selectedLanguage)
      ? selectedLanguage!
      : languages.keys.first;

  final duration = MotionPreferences.duration(context, design.motion.normal);
  var isOpen = true;
  String? result;

  // AppBottomSheet handles the sheet UI. Its dialog route makes Back apply
  // to the picker before the player can handle it as a pause request.
  return showGeneralDialog<String>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: l10n.labelCancel,
    barrierColor: design.colors.overlay.withValues(alpha: 0),
    transitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => DesignProvider(
      config: design,
      child: StatefulBuilder(
        builder: (context, setState) {
          final navigator = Navigator.of(context);

          void close([String? language]) {
            if (!isOpen) return;
            result = language;
            if (duration == Duration.zero) {
              isOpen = false;
              navigator.pop(result);
            } else {
              setState(() => isOpen = false);
            }
          }

          return AppBottomSheet(
            isOpen: isOpen,
            onClose: close,
            animationDuration: duration,
            onAnimationComplete: () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted &&
                    ModalRoute.of(context)?.isCurrent == true) {
                  navigator.pop(result);
                }
              });
            },
            child: AppBottomSurface.floating(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: design.spacing.sm),
                padding: EdgeInsets.all(design.spacing.lg),
                decoration: BoxDecoration(
                  color: design.colors.card,
                  borderRadius: BorderRadius.circular(design.radius.xxl),
                  boxShadow: design.shadows.floating,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppSemantics.header(
                      label: title,
                      child: AppText.title(title),
                    ),
                    SizedBox(height: design.spacing.md),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final entry in languages.entries)
                              _LanguageOption(
                                label: entry.value.trim().isEmpty
                                    ? englishLanguageDisplayName(entry.key) ??
                                          l10n.examLanguageWithCode(
                                            entry.key.toUpperCase(),
                                          )
                                    : entry.value,
                                selected: selected == entry.key,
                                onTap: () {
                                  if (confirmLabel == null) {
                                    close(entry.key);
                                  } else {
                                    setState(() => selected = entry.key);
                                  }
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (confirmLabel != null) ...[
                      SizedBox(height: design.spacing.md),
                      AppButton.primary(
                        label: confirmLabel,
                        fullWidth: true,
                        onPressed: () => close(selected),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return AppSemantics.button(
      label: label,
      selected: selected,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(
                selected ? LucideIcons.circleDot : LucideIcons.circle,
                color: selected
                    ? design.colors.primary
                    : design.colors.textSecondary,
              ),
              SizedBox(width: design.spacing.md),
              Expanded(child: AppText.body(label)),
            ],
          ),
        ),
      ),
    );
  }
}
