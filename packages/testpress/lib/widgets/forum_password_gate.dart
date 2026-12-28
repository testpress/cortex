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
}) async {
  if (!AppConfig.requireForumPasswordReentry) {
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

  bool get _hasAccess {
    if (!AppConfig.requireForumPasswordReentry) return true;
    return ref.read(stepUpAuthProvider.notifier).isVerified;
  }

  @override
  void initState() {
    super.initState();
    _schedulePromptIfNeeded();
  }

  void _schedulePromptIfNeeded() {
    if (_hasAccess || _promptScheduled) return;
    _promptScheduled = true;
    final stepUpAuth = ref.read(stepUpAuthProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final verified = await ensureForumAccess(context, stepUpAuth: stepUpAuth);
      if (!verified && mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(stepUpAuthProvider);
    if (_hasAccess) {
      return widget.child;
    }
    return ColoredBox(
      color: Design.of(context).colors.surface,
      child: const Center(child: AppLoadingIndicator()),
    );
  }
}
