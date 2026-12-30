import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

import '../../providers/product_custom_form_provider.dart';

/// Inline Decision Box consent section displayed above the payment CTA
/// when a product's custom form has `mode == ProductCustomFormMode.consent`.
class ProductCustomFormConsentSection extends StatelessWidget {
  const ProductCustomFormConsentSection({
    super.key,
    required this.form,
    required this.state,
    required this.onToggle,
  });

  final ProductCustomFormDto form;
  final ProductCustomFormState state;
  final void Function(String slug, bool value) onToggle;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final questions = form.visibleQuestions;

    return AppSemantics.container(
      label: form.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final field in questions) ...[
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kCustomFormMinTouchTarget,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomFormToggle(
                    label: field.label,
                    selected: state.answers[field.slug] == true,
                    onTap: () => onToggle(
                      field.slug,
                      state.answers[field.slug] != true,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: design.spacing.sm),
                      child: CustomFormConsentLabel(
                        markup: field.consentMarkup,
                        requiredField: field.required,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (state.errors[field.slug] != null)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: design.spacing.md,
                  bottom: design.spacing.xs,
                ),
                child: AppText.caption(
                  state.errors[field.slug]!,
                  color: design.colors.error,
                ),
              ),
          ],
          if (state.generalError != null)
            Padding(
              padding: EdgeInsets.only(bottom: design.spacing.xs),
              child: AppText.caption(
                state.generalError!,
                color: design.colors.error,
              ),
            ),
        ],
      ),
    );
  }
}
