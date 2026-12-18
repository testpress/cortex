import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

Future<String?> showExamLanguagePicker(
  BuildContext context, {
  required Map<String, String> languages,
  String? selectedLanguage,
  String? confirmLabel,
}) {
  final design = Design.of(context);
  final title = L10n.of(context).examChooseLanguage;
  var selected = languages.containsKey(selectedLanguage)
      ? selectedLanguage!
      : languages.keys.first;

  return showGeneralDialog<String>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: L10n.of(context).labelCancel,
    barrierColor: design.colors.overlay,
    transitionDuration: MotionPreferences.shouldAnimate(context)
        ? design.motion.normal
        : Duration.zero,
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: animation.drive(
        Tween(begin: const Offset(0, 1), end: Offset.zero),
      ),
      child: child,
    ),
    pageBuilder: (context, _, _) => DesignProvider(
      config: design,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: AppBottomSurface.floating(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: design.spacing.sm),
            padding: EdgeInsets.all(design.spacing.lg),
            decoration: BoxDecoration(
              color: design.colors.card,
              borderRadius: BorderRadius.circular(design.radius.xxl),
              boxShadow: design.shadows.floating,
            ),
            child: StatefulBuilder(
              builder: (context, setState) => Column(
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
                              label: switch (entry.key) {
                                'en' => 'English',
                                'hi' => 'हिन्दी',
                                _ =>
                                  entry.value.isEmpty
                                      ? entry.key.toUpperCase()
                                      : entry.value,
                              },
                              selected: selected == entry.key,
                              onTap: () {
                                if (confirmLabel == null) {
                                  Navigator.of(context).pop(entry.key);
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
                      onPressed: () => Navigator.of(context).pop(selected),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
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
