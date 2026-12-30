import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/product_custom_form_provider.dart';
import 'product_custom_form_field_input.dart';
import 'store_content_tile.dart';

/// Pre-payment bottom sheet displayed for `mode == ProductCustomFormMode.questions`.
/// Collects all visible fields, validates locally, displays server-side errors
/// inline while preserving user answers, and gates submission on required consents.
class ProductCustomFormSheet extends ConsumerWidget {
  const ProductCustomFormSheet({
    super.key,
    required this.productSlug,
    required this.form,
    required this.onSubmit,
    required this.onClose,
  });

  final String productSlug;
  final ProductCustomFormDto form;
  final Future<void> Function() onSubmit;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final state = ref.watch(productCustomFormControllerProvider(productSlug));
    final notifier =
        ref.read(productCustomFormControllerProvider(productSlug).notifier);
    final consentDone = state.isConsentDone(form);
    final visibleQuestions = form.visibleQuestions;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.82;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: design.spacing.sm),
      child: AppBottomSurface.floating(
        avoidKeyboard: true,
        child: Container(
          constraints: BoxConstraints(maxHeight: maxSheetHeight),
          padding: EdgeInsets.fromLTRB(
            0,
            design.spacing.md,
            0,
            design.spacing.lg,
          ),
          decoration: BoxDecoration(
            color: design.colors.card,
            borderRadius: BorderRadius.all(Radius.circular(design.radius.xxl)),
            boxShadow: design.shadows.floating,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: design.spacing.xl * 1.5,
                  height: design.spacing.xs,
                  decoration: BoxDecoration(
                    color: design.colors.border,
                    borderRadius: BorderRadius.circular(design.radius.full),
                  ),
                ),
              ),
              SizedBox(height: design.spacing.lg),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: design.spacing.lg),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppSemantics.header(
                            label: l10n.storeCustomFormTitle,
                            child: AppText.title(
                              l10n.storeCustomFormTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(height: design.spacing.xs),
                          AppText.bodySmall(
                            l10n.storeCustomFormSubtitle,
                            color: design.colors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                    AppSemantics.button(
                      label: l10n.labelClose,
                      onTap: onClose,
                      child: AppFocusable(
                        onTap: onClose,
                        borderRadius: BorderRadius.circular(design.radius.sm),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: kMinTouchTargetSize,
                            minHeight: kMinTouchTargetSize,
                          ),
                          child: Center(
                            child: Icon(
                              LucideIcons.x,
                              size: design.iconSize.md,
                              color: design.colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: design.spacing.md),
              if (state.generalError != null) ...[
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: design.spacing.lg),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: design.spacing.sm,
                      vertical: design.spacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: design.colors.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(design.radius.sm),
                    ),
                    child: AppText.bodySmall(
                      state.generalError!,
                      color: design.colors.error,
                    ),
                  ),
                ),
                SizedBox(height: design.spacing.md),
              ],
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: design.spacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final field in visibleQuestions) ...[
                        ProductCustomFormFieldInput(
                          field: field,
                          value: state.answers[field.slug],
                          file: state.files[field.slug],
                          error: state.errors[field.slug],
                          onAnswerChanged: (value) =>
                              notifier.setAnswer(field.slug, value),
                          onFileChanged: (upload) =>
                              notifier.setFile(field.slug, upload),
                          onLocalError: (message) =>
                              notifier.setFieldError(field.slug, message),
                        ),
                        SizedBox(height: design.spacing.md),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: design.spacing.sm),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: design.spacing.lg),
                child: AppButton.primary(
                  label: l10n.storeCustomFormContinue,
                  fullWidth: true,
                  backgroundColor: (consentDone || state.isSubmitting)
                      ? design.colors.accent2
                      : null,
                  loading: state.isSubmitting,
                  onPressed: consentDone && !state.isSubmitting
                      ? () async {
                          if (!notifier.validateLocal(form, l10n)) return;
                          await onSubmit();
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
