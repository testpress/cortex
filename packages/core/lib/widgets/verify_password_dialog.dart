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
}) async {
  final l10n = L10n.of(context);
  final design = Design.of(context);

  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierLabel: l10n.stepUpAuthTitle,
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
              child: VerifyPasswordDialog(onVerify: onVerify),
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

  const VerifyPasswordDialog({super.key, required this.onVerify});

  @override
  State<VerifyPasswordDialog> createState() => _VerifyPasswordDialogState();
}

class _VerifyPasswordDialogState extends State<VerifyPasswordDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _obscureText = true;
  bool _isVerifying = false;
  int _cooldownSeconds = 0;
  String? _errorMessage;
  Timer? _cooldownTimer;

  bool get _canSubmit =>
      _controller.text.isNotEmpty && !_isVerifying && _cooldownSeconds == 0;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;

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
      final isInvalidPassword =
          e.statusCode == 403 || e.statusCode == 401 || e.statusCode == 400;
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

    final confirmLabel = _cooldownSeconds > 0
        ? l10n.stepUpAuthTryAgainIn(_cooldownSeconds)
        : (_isVerifying ? l10n.stepUpAuthConfirming : l10n.stepUpAuthConfirm);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 440),
      margin: EdgeInsets.symmetric(
        horizontal: design.spacing.xl,
        vertical: design.spacing.sm,
      ),
      padding: EdgeInsets.all(design.spacing.lg),
      decoration: BoxDecoration(
        color: design.colors.surface,
        borderRadius: design.radius.card,
        border: design.isDark ? Border.all(color: design.colors.border) : null,
        boxShadow: design.shadows.floating,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSemantics.header(
              label: l10n.stepUpAuthTitle,
              child: AppText.title(l10n.stepUpAuthTitle),
            ),
            SizedBox(height: design.spacing.xs),
            AppText.body(
              l10n.stepUpAuthSubtitle,
              color: design.colors.textSecondary,
            ),
            SizedBox(height: design.spacing.md),
            AppTextField(
              label: l10n.loginPasswordLabel,
              hintText: l10n.stepUpAuthPasswordHint,
              controller: _controller,
              obscureText: _obscureText,
              autofocus: true,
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
              suffixIcon: AppSemantics.button(
                label: _obscureText
                    ? l10n.loginShowPassword
                    : l10n.loginHidePassword,
                onTap: () => setState(() => _obscureText = !_obscureText),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _obscureText = !_obscureText),
                  child: Icon(
                    _obscureText ? LucideIcons.eye : LucideIcons.eyeOff,
                    color: design.colors.textSecondary,
                    size: design.iconSize.md,
                  ),
                ),
              ),
            ),
            SizedBox(height: design.spacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton.secondary(
                  label: l10n.labelCancel,
                  padding: EdgeInsets.symmetric(
                    horizontal: design.spacing.md,
                    vertical: design.spacing.sm,
                  ),
                  onPressed: _isVerifying ? null : _cancel,
                ),
                SizedBox(width: design.spacing.sm),
                AppButton.primary(
                  label: confirmLabel,
                  padding: EdgeInsets.symmetric(
                    horizontal: design.spacing.md,
                    vertical: design.spacing.sm,
                  ),
                  onPressed: _canSubmit ? _submit : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
