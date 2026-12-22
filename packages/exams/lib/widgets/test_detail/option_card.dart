import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';

class OptionCard extends StatelessWidget {
  final QuestionOptionDto? option;
  final bool isSelected;
  final String type; // 'singleSelect' | 'multipleSelect'
  final VoidCallback? onTap;
  final String? textLabel;
  final bool isSkip;
  final bool showFeedback;
  final bool isCorrect;
  final bool isIncorrect;

  const OptionCard({
    super.key,
    required QuestionOptionDto this.option,
    required this.isSelected,
    required this.type,
    this.onTap,
    this.showFeedback = false,
    this.isCorrect = false,
    this.isIncorrect = false,
  }) : textLabel = null,
       isSkip = false;

  const OptionCard.skip({
    super.key,
    required String label,
    required this.isSelected,
    required bool isMultipleSelect,
    this.onTap,
  }) : option = null,
       textLabel = label,
       type = isMultipleSelect ? 'multipleSelect' : 'singleSelect',
       isSkip = true,
       showFeedback = false,
       isCorrect = false,
       isIncorrect = false;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    // Finalized styling logic for assessment feedback
    final Color selectionColor = isCorrect
        ? design.colors.success
        : (isIncorrect ? design.colors.error : design.colors.textPrimary);

    Color borderColor = (isSelected || isCorrect || isIncorrect)
        ? selectionColor
        : design.colors.border;

    Color bgColor = isCorrect
        ? design.colors.success.withValues(alpha: 0.05)
        : (isIncorrect
              ? design.colors.error.withValues(alpha: 0.05)
              : design.colors.card);

    final card = GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: design.spacing.md),
        constraints: isSkip ? const BoxConstraints(minHeight: 48) : null,
        padding: EdgeInsets.symmetric(
          horizontal: design.spacing.md,
          vertical: design.spacing.sm,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(design.radius.md),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          children: [
            _buildOptionIndicator(design, selectionColor),
            SizedBox(width: design.spacing.md),
            Expanded(
              child: isSkip
                  ? AppText.body(textLabel!)
                  : AbsorbPointer(
                      child: AppHtmlV2(
                        data: option!.text,
                        fontSize: design.typography.body.fontSize ?? 18.0,
                        textColor: isCorrect
                            ? design.colors.success
                            : (isIncorrect
                                  ? design.colors.error
                                  : design.colors.textPrimary),
                      ),
                    ),
            ),
            if (showFeedback && (isCorrect || isIncorrect))
              Icon(
                isCorrect ? LucideIcons.check : LucideIcons.x,
                color: selectionColor,
                size: design.iconSize.sm,
              ),
          ],
        ),
      ),
    );
    if (isSkip) {
      return AppSemantics.button(
        label: textLabel!,
        selected: isSelected,
        enabled: onTap != null,
        onTap: onTap,
        child: ExcludeSemantics(child: card),
      );
    }
    return card;
  }

  Widget _buildOptionIndicator(DesignConfig design, Color selectionColor) {
    final bool active = isSelected || isCorrect || isIncorrect;

    if (type == 'multipleSelect') {
      return Container(
        width: design.iconSize.md,
        height: design.iconSize.md,
        decoration: BoxDecoration(
          color: isSelected ? selectionColor : const Color(0x00000000),
          borderRadius: BorderRadius.circular(design.radius.sm),
          border: Border.all(
            color: active ? selectionColor : design.colors.border,
            width: 2.0,
          ),
        ),
        child: active
            ? Icon(
                isIncorrect ? LucideIcons.x : LucideIcons.check,
                color: design.colors.textInverse,
                size: design.iconSize.xs,
              )
            : null,
      );
    } else {
      return SizedBox(
        width: design.iconSize.md,
        height: design.iconSize.md,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              LucideIcons.circle,
              color: active ? selectionColor : design.colors.border,
              size: design.iconSize.md,
            ),
            if (active)
              Container(
                width: design.iconSize.xs,
                height: design.iconSize.xs,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selectionColor,
                ),
              ),
          ],
        ),
      );
    }
  }
}
