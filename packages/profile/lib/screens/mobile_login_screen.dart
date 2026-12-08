import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/login_branding.dart';
import 'auth_redirect_helper.dart';

class MobileLoginScreen extends ConsumerStatefulWidget {
  const MobileLoginScreen({super.key});

  @override
  ConsumerState<MobileLoginScreen> createState() => _MobileLoginScreenState();
}

class _MobileLoginScreenState extends ConsumerState<MobileLoginScreen> {
  final _phoneController = TextEditingController();
  final _countryCodeController = TextEditingController(text: '+91');

  bool _isBusy = false;
  bool _hasRequestedHint = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _requestPhoneNumberHint(),
    );
  }

  Future<void> _requestPhoneNumberHint() async {
    if (_hasRequestedHint || !mounted) return;
    _hasRequestedHint = true;

    final result = await ref
        .read(phoneNumberHintServiceProvider)
        .requestPhoneNumberHint();
    if (!mounted || result == null || _phoneController.text.isNotEmpty) return;

    if (result.countryCode != null && result.countryCode!.isNotEmpty) {
      _countryCodeController.text = result.countryCode!;
    }
    _phoneController.text = result.nationalNumber;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _countryCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final isInitialWhatsappOtpEnabled =
        ref.watch(instituteSettingsProvider)?.isInitialWhatsappOtpEnabled ??
        false;

    return AppShell(
      backgroundColor: design.colors.surface,
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Align(
              alignment: const Alignment(0, -0.2),
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const LoginBranding(),
                    SizedBox(height: design.spacing.xxl),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 400),
                      padding: EdgeInsets.all(design.spacing.lg),
                      decoration: BoxDecoration(
                        color: design.colors.card,
                        borderRadius: design.radius.card,
                      ),
                      child: AutofillGroup(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppSemantics.header(
                              label: l10n.loginMobileLoginTitle,
                              child: AppText.display(
                                l10n.loginMobileLoginTitle,
                                textAlign: TextAlign.left,
                              ),
                            ),
                            SizedBox(height: design.spacing.sm),
                            AppText.cardTitle(
                              l10n.loginMobileLoginSubtitle,
                              color: design.colors.textSecondary,
                            ),
                            SizedBox(height: design.spacing.xl),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 80,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText.cardTitle(
                                        l10n.loginCountryCodeShortLabel,
                                        color: design.colors.textSecondary,
                                      ),
                                      SizedBox(height: design.spacing.xs),
                                      AppTextField(
                                        label: '',
                                        hintText: l10n.loginCountryCodeHint,
                                        controller: _countryCodeController,
                                        textStyle: design.typography.labelBold,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: design.spacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      AppText.cardTitle(
                                        l10n.loginPhoneNumberLabel,
                                        color: design.colors.textSecondary,
                                      ),
                                      SizedBox(height: design.spacing.xs),
                                      AppTextField(
                                        label: '',
                                        hintText: l10n.loginPhoneNumberHint,
                                        controller: _phoneController,
                                        keyboardType: TextInputType.phone,
                                        autofillHints: const [
                                          AutofillHints.telephoneNumberNational,
                                        ],
                                        textStyle: design.typography.labelBold,
                                        textInputAction: TextInputAction.done,
                                        onSubmitted: (_) =>
                                            _handleContinueToOtp(
                                              channel:
                                                  isInitialWhatsappOtpEnabled
                                                  ? OtpDeliveryChannel.sms
                                                  : null,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (_errorMessage != null) ...[
                              SizedBox(height: design.spacing.md),
                              AppText.bodySmall(
                                _errorMessage!,
                                color: design.colors.error,
                              ),
                            ],
                            SizedBox(height: design.spacing.xxl),
                            if (_isBusy)
                              const Center(child: AppLoadingIndicator())
                            else if (isInitialWhatsappOtpEnabled) ...[
                              AppButton.primary(
                                label: l10n.loginSendViaSms,
                                fullWidth: true,
                                onPressed: () => _handleContinueToOtp(
                                  channel: OtpDeliveryChannel.sms,
                                ),
                              ),
                              SizedBox(height: design.spacing.sm),
                              AppButton.secondary(
                                label: l10n.loginSendViaWhatsApp,
                                fullWidth: true,
                                onPressed: () => _handleContinueToOtp(
                                  channel: OtpDeliveryChannel.whatsapp,
                                ),
                              ),
                            ] else
                              AppButton.primary(
                                label: l10n.loginContinue,
                                fullWidth: true,
                                onPressed: () => _handleContinueToOtp(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (context.canPop())
              Positioned(
                top: design.spacing.md,
                left: design.spacing.md,
                child: AppBackButton(
                  semanticLabel: l10n.loginGoBack,
                  onTap: () => context.pop(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleContinueToOtp({OtpDeliveryChannel? channel}) async {
    final l10n = L10n.of(context);
    final countryCode = _countryCodeController.text.trim();
    final phoneNumber = _phoneController.text.trim();

    if (countryCode.isEmpty || phoneNumber.isEmpty) {
      setState(() {
        _errorMessage = l10n.loginErrorOtpIdentityRequired;
      });
      return;
    }

    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(authProvider.notifier)
          .generateOtp(
            phoneNumber: phoneNumber,
            countryCode: countryCode,
            channel: channel,
          );
      if (mounted) {
        pushWithRedirect(
          context,
          '/otp',
          extra: {
            'phoneNumber': phoneNumber,
            'countryCode': countryCode.trim(),
            if (channel != null) 'channel': channel.name,
          },
        );
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } catch (e, stack) {
      ref.read(sentryServiceProvider).captureException(e, stackTrace: stack);
      if (mounted) {
        setState(() => _errorMessage = l10n.loginErrorGenericRequest);
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }
}
