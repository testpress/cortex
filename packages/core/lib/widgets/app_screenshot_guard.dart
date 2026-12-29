import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:no_screenshot/overlay_mode.dart';
import 'package:no_screenshot/secure_widget.dart';

import '../data/providers/screenshot_block_provider.dart';

/// Wraps [child] with [SecureWidget] when [screenshotBlockProvider] is enabled,
/// preventing screenshots and screen sharing across the entire app.
///
/// Uses a [GlobalKey] on [KeyedSubtree] so toggling protection reparents
/// [child] instead of disposing and recreating the app's widget subtree.
class AppScreenshotGuard extends ConsumerStatefulWidget {
  final Widget child;

  const AppScreenshotGuard({super.key, required this.child});

  @override
  ConsumerState<AppScreenshotGuard> createState() => _AppScreenshotGuardState();
}

class _AppScreenshotGuardState extends ConsumerState<AppScreenshotGuard> {
  final GlobalKey _childKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final isBlocked = ref.watch(screenshotBlockProvider);
    final keyedChild = KeyedSubtree(key: _childKey, child: widget.child);
    if (!isBlocked) return keyedChild;
    return SecureWidget(mode: OverlayMode.secure, child: keyedChild);
  }
}
