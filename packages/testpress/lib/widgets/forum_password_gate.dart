import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Prompts for password verification when forum step-up auth is required.
///
/// Pass a pre-read [stepUpAuth] notifier so callers that close overlays (like
/// the drawer) never read `WidgetRef` across an async or unmount boundary.
Future<bool> ensureForumAccess(
  BuildContext context, {
  required StepUpAuth stepUpAuth,
  required bool isStepUpAuthEnabled,
}) async {
  if (!isStepUpAuthEnabled) {
    return true;
  }
  if (stepUpAuth.isVerified) {
    return true;
  }
  if (!context.mounted) {
    return false;
  }
  return showVerifyPasswordDialog(
    context,
    onVerify: (password) => stepUpAuth.verifyPassword(password),
  );
}

/// Guards direct forum routes (e.g. deep links or bookmarks) until the user
/// completes password re-entry.
class ForumPasswordGate extends ConsumerStatefulWidget {
  final Widget child;

  const ForumPasswordGate({super.key, required this.child});

  @override
  ConsumerState<ForumPasswordGate> createState() => _ForumPasswordGateState();
}

class _ForumPasswordGateState extends ConsumerState<ForumPasswordGate> {
  bool _promptScheduled = false;
  bool _granted = false;
  bool _dismissed = false;

  bool get _hasAccess {
    final isStepUpAuthEnabled =
        ref.read(instituteSettingsProvider)?.isStepUpAuthenticationEnabled ??
        false;
    if (!isStepUpAuthEnabled) return true;
    if (_granted) return true;
    return ref.read(stepUpAuthProvider.notifier).isVerified;
  }

  @override
  void initState() {
    super.initState();
    _syncGrantState();
    _schedulePromptIfNeeded();
  }

  void _syncGrantState() {
    if (ref.read(stepUpAuthProvider.notifier).isVerified) {
      _granted = true;
    }
  }

  void _schedulePromptIfNeeded() {
    if (_hasAccess || _promptScheduled || _dismissed) return;
    _promptScheduled = true;
    final stepUpAuth = ref.read(stepUpAuthProvider.notifier);
    final isStepUpAuthEnabled =
        ref.read(instituteSettingsProvider)?.isStepUpAuthenticationEnabled ??
        false;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (!mounted) return;
        final verified = await ensureForumAccess(
          context,
          stepUpAuth: stepUpAuth,
          isStepUpAuthEnabled: isStepUpAuthEnabled,
        );
        if (!mounted) return;
        if (verified) {
          setState(() => _granted = true);
        } else {
          _dismissed = true;
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        }
      } finally {
        _promptScheduled = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(
      instituteSettingsProvider.select(
        (s) => s?.isStepUpAuthenticationEnabled ?? false,
      ),
    );
    final verifiedUntil = ref.watch(stepUpAuthProvider);
    if (verifiedUntil == null) {
      _granted = false;
    } else {
      _syncGrantState();
    }
    if (_hasAccess) {
      return widget.child;
    }
    _schedulePromptIfNeeded();
    return ColoredBox(
      color: Design.of(context).colors.surface,
      child: const Center(child: AppLoadingIndicator()),
    );
  }
}
