import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _visibleRouteProvider = StreamProvider.autoDispose
    .family<ValueKey<String>?, GoRouter>((ref, router) {
      final delegate = router.routerDelegate;
      final changes = StreamController<ValueKey<String>?>();

      void update() {
        final isForeground =
            WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
        changes.add(
          isForeground
              ? delegate.currentConfiguration.lastOrNull?.pageKey
              : null,
        );
      }

      final lifecycle = AppLifecycleListener(onStateChange: (_) => update());
      delegate.addListener(update);
      update();
      ref.onDispose(() {
        delegate.removeListener(update);
        lifecycle.dispose();
        unawaited(changes.close());
      });
      return changes.stream.distinct();
    });

/// Reports when the current route becomes visible or stops being visible.
/// Ignores the initial value and does nothing without a GoRouter in scope.
void listenForAppRouteVisibility(
  BuildContext context,
  WidgetRef ref,
  ValueChanged<bool> onChanged,
) {
  final router = GoRouter.maybeOf(context);
  if (router == null) return;

  final pageKey = GoRouterState.of(context).pageKey;
  ref.listen(_visibleRouteProvider(router), (previous, next) {
    final wasVisible = previous?.valueOrNull == pageKey;
    final isVisible = next.valueOrNull == pageKey;
    if (previous?.hasValue == true && wasVisible != isVisible) {
      onChanged(isVisible);
    }
  });
}
