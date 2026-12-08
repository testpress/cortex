import 'dart:async';
import 'package:flutter/material.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/login_branding.dart';
import 'auth_redirect_helper.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({
    super.key,
    required this.phoneNumber,
    required this.countryCode,
    this.initialChannel = OtpDeliveryChannel.sms,
    this.showWhatsAppOtpOptionOverride,
  });

  final String phoneNumber;
  final String countryCode;
  final OtpDeliveryChannel initialChannel;

  @visibleForTesting
  final bool? showWhatsAppOtpOptionOverride;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _otpLength = 4;

  final _otpController = TextEditingController();
  late OtpDeliveryChannel _activeChannel;
  bool _isBusy = false;
  String? _errorMessage;
  String? _successMessage;

  Timer? _timer;
  int _timerSeconds = 30;
  late final OtpAutoReadService _otpAutoReadService;
  int _listenToken = 0;

  @override
  void initState() {
    super.initState();
    _otpAutoReadService = ref.read(otpAutoReadServiceProvider);
    _activeChannel = widget.initialChannel;
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _listenForOtp());
  }

  Future<void> _listenForOtp() async {
    if (!mounted) return;
    final token = ++_listenToken;
    if (token > 1) {
      await _otpAutoReadService.disposeListener();
      if (!mounted || token != _listenToken) return;
    }
    final code = await _otpAutoReadService.listenForOtp(length: _otpLength);
    if (!mounted ||
        token != _listenToken ||
        code == null ||
        _otpController.text.length >= _otpLength ||
        _isBusy) {
      return;
    }
    _otpController.text = code;
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
      _timerSeconds = 30;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() {
          _timerSeconds--;
        });
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_listenToken > 0) {
      _listenToken++;
      unawaited(_otpAutoReadService.disposeListener());
    }
    _otpController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final minutes = (_timerSeconds / 60).floor().toString().padLeft(2, '0');
    final seconds = (_timerSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get _maskedPhoneNumber {
    final num = widget.phoneNumber;
    if (num.length <= 5) return num;
    final stars = '*' * (num.length - 5);
    return '${num.substring(0, 2)}$stars${num.substring(num.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final showWhatsAppOtpOption =
        widget.showWhatsAppOtpOptionOverride ??
        (ref.watch(instituteSettingsProvider)?.isWhatsappOtpEnabled ?? false);
    final verificationSubtitle = _activeChannel == OtpDeliveryChannel.whatsapp
        ? l10n.loginOtpVerifyWhatsAppSubtitle(_maskedPhoneNumber)
        : l10n.loginOtpVerifySubtitle(_maskedPhoneNumber);

    return Scaffold(
      backgroundColor: design.colors.surface,
      body: SafeArea(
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
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppSemantics.header(
                            label: l10n.loginVerifyOtpTitle,
                            child: AppText.display(
                              l10n.loginVerifyOtpTitle,
                              textAlign: TextAlign.left,
                            ),
                          ),
                          SizedBox(height: design.spacing.sm),
                          AppText.cardTitle(
                            verificationSubtitle,
                            color: design.colors.textSecondary,
                          ),
                          SizedBox(height: design.spacing.xl),
                          Semantics(
                            label: l10n.loginOtpCodeLabel,
                            child: AppOtpInput(
                              controller: _otpController,
                              length: _otpLength,
                              autofillHints: const [AutofillHints.oneTimeCode],
                              onCompleted: (_) => _handleVerifyOtp(),
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            SizedBox(height: design.spacing.md),
                            AppText.bodySmall(
                              _errorMessage!,
                              color: design.colors.error,
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (_successMessage != null) ...[
                            SizedBox(height: design.spacing.md),
                            AppText.bodySmall(
                              _successMessage!,
                              color: design.colors.success,
                              textAlign: TextAlign.center,
                            ),
                          ],
                          SizedBox(height: design.spacing.xxl),
                          if (_isBusy)
                            const Center(child: AppLoadingIndicator())
                          else
                            AppButton.primary(
                              label: l10n.loginVerify,
                              fullWidth: true,
                              onPressed: _handleVerifyOtp,
                            ),
                          SizedBox(height: design.spacing.md),
                          Center(
                            child: _timerSeconds > 0
                                ? AppText.cardTitle(
                                    l10n.loginResendCodeIn(_formattedTime),
                                    color: design.colors.textSecondary,
                                  )
                                : showWhatsAppOtpOption
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      AppText.labelBold(
                                        l10n.loginDidntReceiveCode,
                                        color: design.colors.textSecondary,
                                        textAlign: TextAlign.center,
                                      ),
                                      SizedBox(height: design.spacing.sm),
                                      AppButton.secondary(
                                        label: l10n.loginResendViaSms,
                                        fullWidth: true,
                                        onPressed: _isBusy
                                            ? null
                                            : () => _handleResendOtp(
                                                OtpDeliveryChannel.sms,
                                              ),
                                      ),
                                      SizedBox(height: design.spacing.sm),
                                      AppButton.secondary(
                                        label: l10n.loginResendViaWhatsApp,
                                        fullWidth: true,
                                        onPressed: _isBusy
                                            ? null
                                            : () => _handleResendOtp(
                                                OtpDeliveryChannel.whatsapp,
                                              ),
                                      ),
                                    ],
                                  )
                                : FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        AppText.labelBold(
                                          l10n.loginDidntReceiveCode,
                                          color: design.colors.textSecondary,
                                        ),
                                        AppSemantics.button(
                                          label: l10n.loginResend,
                                          onTap: _isBusy
                                              ? null
                                              : () => _handleResendOtp(
                                                  OtpDeliveryChannel.sms,
                                                ),
                                          enabled: !_isBusy,
                                          child: ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              minWidth: 48,
                                              minHeight: 48,
                                            ),
                                            child: GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: _isBusy
                                                  ? null
                                                  : () => _handleResendOtp(
                                                      OtpDeliveryChannel.sms,
                                                    ),
                                              child: Center(
                                                child: AppText.labelBold(
                                                  l10n.loginResend,
                                                  color: design.colors.primary,
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ],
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
                child: AppSemantics.button(
                  label: l10n.loginGoBack,
                  onTap: () => context.pop(),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.pop(),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: Icon(
                          LucideIcons.arrowLeft,
                          color: design.colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleResendOtp(OtpDeliveryChannel channel) async {
    if (_isBusy) return;

    setState(() {
      _errorMessage = null;
      _successMessage = null;
      _isBusy = true;
    });

    try {
      await ref
          .read(authProvider.notifier)
          .generateOtp(
            phoneNumber: widget.phoneNumber,
            countryCode: widget.countryCode,
            channel: channel,
          );
      if (mounted) {
        final l10n = L10n.of(context);
        setState(() {
          _activeChannel = channel;
          _successMessage = channel == OtpDeliveryChannel.sms
              ? l10n.loginResendSmsSuccess
              : l10n.loginResendWhatsAppSuccess;
        });
        _startTimer();
        if (channel == OtpDeliveryChannel.sms) {
          unawaited(_listenForOtp());
        }
      }
    } catch (e, stack) {
      ref.read(sentryServiceProvider).captureException(e, stackTrace: stack);
      if (mounted) {
        setState(() => _errorMessage = L10n.of(context).loginResendFailed);
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _handleVerifyOtp() async {
    final l10n = L10n.of(context);
    final otp = _otpController.text.trim();

    if (otp.isEmpty || otp.length < _otpLength) {
      setState(() {
        _errorMessage = l10n.loginOtpError;
      });
      return;
    }

    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
      _successMessage = null;
    });

    final redirectTarget = resolveAuthRedirectTarget(context);
    try {
      await ref
          .read(authProvider.notifier)
          .verifyOtp(otp: otp, phoneNumber: widget.phoneNumber);
      if (mounted) context.go(redirectTarget);
    } on ParallelLoginException catch (e) {
      if (mounted) {
        final success = await context.push<bool>(
          '/login-activity',
          extra: {'message': e.message},
        );
        if (mounted) {
          if (success == true) {
            context.go(redirectTarget);
          } else {
            await ref.read(authProvider.notifier).logout();
          }
        }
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
