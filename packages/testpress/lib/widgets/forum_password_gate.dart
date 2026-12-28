import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Prompts for password verification when forum step-up auth is required.
///
/// Returns `true` when the feature is disabled, the 2-minute window is still
/// active, or the user successfully enters their password.
Future<bool> ensureForumAccess(BuildContext context, WidgetRef ref) async {
  if (!AppConfig.requireForumPasswordReentry) {
    return true;
  }
  final notifier = ref.read(stepUpAuthProvider.notifier);
  if (notifier.isVerified) {
    return true;
  }
  return showVerifyPasswordDialog(
    context,
    onVerify: (password) => notifier.verifyPassword(password),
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final verified = await ensureForumAccess(context, ref);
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
    return Container(color: Design.of(context).colors.surface);
  }
}
