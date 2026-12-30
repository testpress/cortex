import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/product_custom_form_provider.dart';
import '../../providers/store_providers.dart';
import 'product_custom_form_consent_section.dart';

/// Bottom sticky CTA bar for [ProductDetailScreen], coordinating Apple IAP
/// purchase status feedback, coupon/installment triggers, and checkout actions.
class ProductDetailPurchaseFooter extends ConsumerWidget {
  const ProductDetailPurchaseFooter({
    super.key,
    required this.product,
    required this.allPlanDetails,
    required this.requiredCourseIds,
    required this.hasValidAccess,
    required this.isAuthenticated,
    required this.hasChosenPlan,
    required this.isAppleIapActive,
    required this.iapSummary,
    required this.selectedPlanDetailId,
    required this.hasDiscountOrder,
    required this.onOpenDiscountSheet,
    required this.onOpenInstallmentsSheet,
    required this.onOpenSubscriptionSheet,
    required this.onInitiateStandardPurchase,
  });

  final ProductDto product;
  final List<PlanDetailDto> allPlanDetails;
  final List<int> requiredCourseIds;
  final bool hasValidAccess;
  final bool isAuthenticated;
  final bool hasChosenPlan;
  final bool isAppleIapActive;
  final AppleIapProductSummary iapSummary;
  final int? selectedPlanDetailId;
  final bool hasDiscountOrder;
  final VoidCallback onOpenDiscountSheet;
  final VoidCallback onOpenInstallmentsSheet;
  final VoidCallback onOpenSubscriptionSheet;
  final VoidCallback onInitiateStandardPurchase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final iapState =
        ref.watch(appleIapPurchaseControllerProvider(product.slug));

    ref.listen<AppleIapPurchaseState>(
      appleIapPurchaseControllerProvider(product.slug),
      (prev, next) {
        if (prev?.status != AppleIapPurchaseStatus.success &&
            next.status == AppleIapPurchaseStatus.success) {
          refreshStoreAfterPurchase(ref, productSlug: product.slug);
        }
        final isTransientOutcome =
            next.status == AppleIapPurchaseStatus.success ||
                next.status == AppleIapPurchaseStatus.cancelled ||
                next.status == AppleIapPurchaseStatus.error;
        if (isTransientOutcome &&
            (prev?.status != next.status ||
                prev?.message != next.message ||
                prev?.messageCode != next.messageCode)) {
          final msg = resolveAppleIapMessage(L10n.of(context), next);
          if (msg != null && msg.isNotEmpty) {
            final isError = next.status == AppleIapPurchaseStatus.error ||
                next.status == AppleIapPurchaseStatus.cancelled;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              AppToast.show(
                context,
                message: msg,
                isError: isError,
                bottomOffset: MediaQuery.paddingOf(context).bottom + 72,
              );
            });
          }
        }
      },
    );

    final showInlineBanner = isAppleIapActive &&
        !hasValidAccess &&
        (iapState.status == AppleIapPurchaseStatus.pending ||
            (!iapState.isStoreAvailable &&
                iapState.status == AppleIapPurchaseStatus.idle));

    final customForm = product.customForm;
    final showConsentInline = !isAppleIapActive &&
        !hasValidAccess &&
        customForm != null &&
        customForm.mode == ProductCustomFormMode.consent;
    final customFormState = showConsentInline
        ? ref.watch(productCustomFormControllerProvider(product.slug))
        : null;
    final consentReady =
        !showConsentInline || customFormState!.isConsentDone(customForm);
    final customFormSubmitting =
        showConsentInline && (customFormState?.isSubmitting ?? false);

    return AppBottomSurface.footer(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          design.spacing.md,
          design.spacing.md,
          design.spacing.md,
          0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showInlineBanner) _buildStatusBanner(context, design, iapState),
            if (showConsentInline) ...[
              ProductCustomFormConsentSection(
                form: customForm,
                state: customFormState!,
                onToggle: (slug, value) => ref
                    .read(productCustomFormControllerProvider(product.slug)
                        .notifier)
                    .setAnswer(slug, value),
              ),
              SizedBox(height: design.spacing.sm),
            ],
            if (!isAppleIapActive && !hasValidAccess) ...[
              _buildCheckoutExtrasRow(context, design),
              SizedBox(height: design.spacing.md),
            ],
            AppButton.primary(
              label: _resolvePrimaryLabel(context),
              fullWidth: true,
              backgroundColor: (consentReady || customFormSubmitting)
                  ? design.colors.accent2
                  : null,
              loading: customFormSubmitting ||
                  (isAppleIapActive &&
                      (iapState.status == AppleIapPurchaseStatus.loading ||
                          iapState.status == AppleIapPurchaseStatus.verifying)),
              onPressed: consentReady && !customFormSubmitting
                  ? () => _handlePrimaryPressed(context, ref)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner(
    BuildContext context,
    DesignConfig design,
    AppleIapPurchaseState iapState,
  ) {
    final inlineMessage = resolveAppleIapMessage(L10n.of(context), iapState);
    if (inlineMessage == null || inlineMessage.isEmpty) {
      return const SizedBox.shrink();
    }
    final isUnavailable = !iapState.isStoreAvailable &&
        iapState.status == AppleIapPurchaseStatus.idle;
    return Padding(
      padding: EdgeInsets.only(bottom: design.spacing.sm),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: design.spacing.sm,
          vertical: design.spacing.xs,
        ),
        decoration: BoxDecoration(
          color: isUnavailable
              ? design.colors.error.withValues(alpha: 0.12)
              : design.colors.surfaceVariant.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(design.radius.sm),
        ),
        child: AppText.caption(
          inlineMessage,
          color:
              isUnavailable ? design.colors.error : design.colors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildCheckoutExtrasRow(BuildContext context, DesignConfig design) {
    return Row(
      children: [
        if (!product.isFree && !hasDiscountOrder)
          AppSemantics.button(
            label: L10n.of(context).storeHaveDiscountCode,
            child: GestureDetector(
              onTap: onOpenDiscountSheet,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: design.spacing.xs),
                child: AppText.labelBold(
                  L10n.of(context).storeHaveDiscountCode,
                  color: design.colors.accent2,
                ),
              ),
            ),
          ),
        const Spacer(),
        if (allPlanDetails.isEmpty)
          AppSemantics.button(
            label: L10n.of(context).storePayInstallments,
            child: GestureDetector(
              onTap: onOpenInstallmentsSheet,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: design.spacing.xs),
                child: AppText.labelBold(
                  L10n.of(context).storePayInstallments,
                  color: design.colors.accent2,
                ),
              ),
            ),
          ),
      ],
    );
  }

  String _resolvePrimaryLabel(BuildContext context) {
    if (hasValidAccess) return 'Start Learning';
    if (allPlanDetails.isNotEmpty) {
      return hasChosenPlan
          ? L10n.of(context).storeProceedToBuy
          : L10n.of(context).storeSubscribe;
    }
    if (product.buyNowText?.isNotEmpty == true) {
      return product.buyNowText!;
    }
    return L10n.of(context).storeBuyNow;
  }

  void _handlePrimaryPressed(BuildContext context, WidgetRef ref) {
    if (hasValidAccess) {
      if (requiredCourseIds.isNotEmpty) {
        context.go('/courses/${requiredCourseIds.first}');
      }
      return;
    }
    if (isAppleIapActive) {
      if (!isAuthenticated) {
        final redirect = Uri.encodeComponent('/store/product/${product.slug}');
        context.push('/login?redirect=$redirect');
        return;
      }
      if (allPlanDetails.isNotEmpty && !hasChosenPlan) {
        onOpenSubscriptionSheet();
        return;
      }
      ref
          .read(appleIapPurchaseControllerProvider(product.slug).notifier)
          .purchase(
            productSlug: product.slug,
            appleProductId: iapSummary.activeAppleProductId,
            priceId: iapSummary.activePriceId,
            planDetailId: selectedPlanDetailId,
          );
      return;
    }
    onInitiateStandardPurchase();
  }
}
