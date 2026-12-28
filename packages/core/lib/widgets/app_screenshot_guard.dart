import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:no_screenshot/overlay_mode.dart';
import 'package:no_screenshot/secure_widget.dart';

import '../data/providers/screenshot_block_provider.dart';

/// Wraps [child] with [SecureWidget] when [screenshotBlockProvider] is enabled,
/// preventing screenshots and screen sharing across the entire app.
class AppScreenshotGuard extends ConsumerWidget {
  final Widget child;

  const AppScreenshotGuard({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBlocked = ref.watch(screenshotBlockProvider);
    if (!isBlocked) return child;
    return SecureWidget(mode: OverlayMode.secure, child: child);
  }
}
