import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ExamPrescreenActionButton extends StatelessWidget {
  final bool isButtonEnabled;

  /// Shows "Resume Exam Online" — user has an active running attempt.
  final bool isResuming;

  /// Shows "Retake Exam Online" — user has completed attempts but no running one.
  /// [isResuming] takes precedence over [isRetaking].
  final bool isRetaking;

  /// Keeps retake actions styled as enabled while language selection blocks taps.
  final bool isChoosingLanguage;

  final VoidCallback? onTap;

  /// Triggered only when the "Retake Incorrect" button is tapped in the retake scenario.
  final VoidCallback? onRetakeIncorrectTap;

  const ExamPrescreenActionButton({
    super.key,
    required this.isButtonEnabled,
    required this.isResuming,
    this.isRetaking = false,
    this.isChoosingLanguage = false,
    this.onTap,
    this.onRetakeIncorrectTap,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);

    if (isResuming || !isRetaking) {
      final label = isResuming ? l10n.resumeExamOnline : l10n.startExamOnline;
      return Skeleton.ignore(
        child: AppButton.primary(
          label: label,
          onPressed: isButtonEnabled ? onTap : null,
          fullWidth: true,
        ),
      );
    }

    // Keep both retake actions visually steady while language selection blocks taps.
    final retake = AppButton.secondary(
      label: l10n.retakeExamOnline,
      onPressed: isButtonEnabled ? onTap : null,
      foregroundColor: isChoosingLanguage ? design.colors.textPrimary : null,
      fullWidth: true,
    );
    final retakeIncorrect = AppButton.primary(
      label: l10n.retakeIncorrectExamOnline,
      onPressed: isButtonEnabled ? onRetakeIncorrectTap : null,
      backgroundColor: isChoosingLanguage ? design.colors.primary : null,
      foregroundColor: isChoosingLanguage ? design.colors.onPrimary : null,
      fullWidth: true,
    );
    return Skeleton.ignore(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 360;
          if (isCompact) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                retakeIncorrect,
                SizedBox(height: design.spacing.sm),
                retake,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: retake),
              SizedBox(width: design.spacing.md),
              Expanded(child: retakeIncorrect),
            ],
          );
        },
      ),
    );
  }
}
