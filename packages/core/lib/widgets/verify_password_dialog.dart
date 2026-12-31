import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../accessibility/app_semantics.dart';
import '../data/auth/types/auth_exception.dart';
import '../data/exceptions/api_exception.dart';
import '../data/services/sentry_service.dart';
import '../design/design_provider.dart';
import '../localization/l10n_helper.dart';
import '../motion/accessibility_motion.dart';
import 'app_button.dart';
import 'app_text.dart';
import 'app_text_field.dart';

/// Prompts the user to re-enter their password before sensitive actions.
///
/// Calls [onVerify] with the entered password and returns `true` when
/// verified, or `false` if cancelled.
Future<bool> showVerifyPasswordDialog(
  BuildContext context, {
  required Future<void> Function(String password) onVerify,
  String? title,
  String? subtitle,
  String? passwordLabel,
  String? passwordHint,
  String? confirmLabel,
  String? emptyPasswordError,
  bool allowEmptySubmit = false,
  bool isDestructive = false,
  bool showPasswordToggle = false,
  bool showFocusBorder = true,
}) async {
  final l10n = L10n.of(context);
  final design = Design.of(context);

  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title ?? l10n.stepUpAuthTitle,
    barrierColor: design.colors.shadow.withValues(alpha: 0.6),
    pageBuilder: (dialogContext, anim1, anim2) {
      final viewInsets = MediaQuery.viewInsetsOf(dialogContext);
      final dialogDesign = Design.of(dialogContext);
      return AnimatedPadding(
        padding: viewInsets,
        duration: MotionPreferences.duration(
          dialogContext,
          dialogDesign.motion.fast,
        ),
        curve: MotionPreferences.curve(
          dialogContext,
          dialogDesign.motion.easeOut,
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: VerifyPasswordDialog(
                onVerify: onVerify,
                title: title,
                subtitle: subtitle,
                passwordLabel: passwordLabel,
                passwordHint: passwordHint,
                confirmLabel: confirmLabel,
                emptyPasswordError: emptyPasswordError,
                allowEmptySubmit: allowEmptySubmit,
                isDestructive: isDestructive,
                showPasswordToggle: showPasswordToggle,
                showFocusBorder: showFocusBorder,
              ),
            ),
          ),
        ),
      );
    },
  );
  return result ?? false;
}

class VerifyPasswordDialog extends StatefulWidget {
  final Future<void> Function(String password) onVerify;
  final String? title;
  final String? subtitle;
  final String? passwordLabel;
  final String? passwordHint;
  final String? confirmLabel;
  final String? emptyPasswordError;
  final bool allowEmptySubmit;
  final bool isDestructive;
  final bool showPasswordToggle;
  final bool showFocusBorder;

  const VerifyPasswordDialog({
    super.key,
    required this.onVerify,
    this.title,
    this.subtitle,
    this.passwordLabel,
    this.passwordHint,
    this.confirmLabel,
    this.emptyPasswordError,
    this.allowEmptySubmit = false,
    this.isDestructive = false,
    this.showPasswordToggle = false,
    this.showFocusBorder = true,
  });

  @override
  State<VerifyPasswordDialog> createState() => _VerifyPasswordDialogState();
}

class _VerifyPasswordDialogState extends State<VerifyPasswordDialog> {
  static const double _dialogMaxWidth = 440;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isVerifying = false;
  bool _obscurePassword = true;
  int _cooldownSeconds = 0;
  String? _errorMessage;
  Timer? _cooldownTimer;

  bool get _canSubmit =>
      (_controller.text.isNotEmpty || widget.allowEmptySubmit) &&
      !_isVerifying &&
      _cooldownSeconds == 0;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    if (_controller.text.isEmpty) {
      if (widget.emptyPasswordError != null) {
        setState(() {
          _errorMessage = widget.emptyPasswordError;
        });
      }
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      await widget.onVerify(_controller.text);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on VerifyPasswordRateLimitedException catch (e) {
      if (mounted) {
        _startCooldown(e.retryAfterSeconds);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      final l10n = L10n.of(context);
      final isInvalidPassword = e.statusCode == 403 || e.statusCode == 401;
      setState(() {
        _errorMessage = isInvalidPassword
            ? l10n.stepUpAuthIncorrectPassword
            : e.message;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    } catch (error, stackTrace) {
      unawaited(
        SentryService().captureException(
          error,
          stackTrace: stackTrace,
          tags: const {'feature': 'verify_password_dialog'},
        ),
      );
      if (mounted) {
        setState(() {
          _errorMessage = L10n.of(context).loginErrorGenericRequest;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isVerifying = false);
      }
    }
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() {
      _cooldownSeconds = seconds;
      _errorMessage = L10n.of(context).stepUpAuthRateLimited(seconds);
    });
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() {
          _cooldownSeconds = 0;
          _errorMessage = null;
        });
      } else {
        setState(() => _cooldownSeconds -= 1);
      }
    });
  }

  void _cancel() {
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final design = Design.of(context);

    final title = widget.title ?? l10n.stepUpAuthTitle;
    final subtitle = widget.subtitle ?? l10n.stepUpAuthSubtitle;
    final confirmLabel = _cooldownSeconds > 0
        ? l10n.stepUpAuthTryAgainIn(_cooldownSeconds)
        : (widget.confirmLabel ?? l10n.stepUpAuthConfirm);

    return AppSemantics.routeName(
      label: title,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: _dialogMaxWidth),
        margin: EdgeInsets.symmetric(
          horizontal: design.spacing.xl,
          vertical: design.spacing.sm,
        ),
        decoration: BoxDecoration(
          color: design.colors.card,
          borderRadius: design.radius.card,
          border: design.isDark
              ? Border.all(color: design.colors.border)
              : null,
          boxShadow: design.shadows.floating,
        ),
        child: ClipRRect(
          borderRadius: design.radius.card,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    design.spacing.lg,
                    design.spacing.md,
                    design.spacing.lg,
                    design.spacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppSemantics.header(
                        label: title,
                        child: AppText.title(title),
                      ),
                      SizedBox(height: design.spacing.xs),
                      AppText.bodySmall(
                        subtitle,
                        color: design.colors.textSecondary,
                      ),
                      SizedBox(height: design.spacing.sm),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    design.spacing.lg,
                    design.spacing.xs,
                    design.spacing.lg,
                    design.spacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.passwordLabel != null &&
                          widget.passwordLabel!.isNotEmpty) ...[
                        AppText.cardTitle(
                          widget.passwordLabel!,
                          color: design.colors.textSecondary,
                        ),
                        SizedBox(height: design.spacing.sm),
                      ],
                      AppTextField(
                        label: '',
                        hintText:
                            widget.passwordHint ??
                            (widget.passwordLabel != null
                                ? null
                                : l10n.stepUpAuthPasswordHint),
                        controller: _controller,
                        focusNode: _focusNode,
                        obscureText: widget.showPasswordToggle
                            ? _obscurePassword
                            : true,
                        autofocus: true,
                        textStyle: widget.passwordLabel != null
                            ? design.typography.labelBold
                            : null,
                        suffixIcon: widget.showPasswordToggle
                            ? AppSemantics.button(
                                label: _obscurePassword
                                    ? l10n.loginShowPassword
                                    : l10n.loginHidePassword,
                                onTap: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  child: Icon(
                                    _obscurePassword
                                        ? LucideIcons.eye
                                        : LucideIcons.eyeOff,
                                    color: design.colors.textSecondary,
                                    size: design.iconSize.md,
                                  ),
                                ),
                              )
                            : null,
                        borderColor:
                            (widget.showFocusBorder && _focusNode.hasFocus)
                            ? design.colors.primary
                            : null,
                        errorText: _errorMessage,
                        keyboardType: TextInputType.visiblePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        onChanged: (_) {
                          setState(() {
                            if (_cooldownSeconds == 0) {
                              _errorMessage = null;
                            }
                          });
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    design.spacing.lg,
                    design.spacing.xs,
                    design.spacing.lg,
                    design.spacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppButton.secondary(
                        label: l10n.labelCancel,
                        backgroundColor: design.colors.surfaceVariant
                            .withValues(alpha: 0.5),
                        foregroundColor: design.colors.textPrimary,
                        borderColor: design.colors.transparent,
                        padding: EdgeInsets.symmetric(
                          horizontal: design.spacing.md,
                          vertical: design.spacing.sm,
                        ),
                        onPressed: _isVerifying ? null : _cancel,
                      ),
                      SizedBox(width: design.spacing.sm),
                      AppButton.primary(
                        label: confirmLabel,
                        loading: _isVerifying,
                        backgroundColor: widget.isDestructive
                            ? design.colors.error
                            : null,
                        padding: EdgeInsets.symmetric(
                          horizontal: design.spacing.md,
                          vertical: design.spacing.sm,
                        ),
                        onPressed: _canSubmit ? _submit : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
