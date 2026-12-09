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

void listenForAppRouteReturn(
  BuildContext context,
  WidgetRef ref,
  VoidCallback onReturn,
) {
  final router = GoRouter.maybeOf(context);
  if (router == null) return;

  final pageKey = GoRouterState.of(context).pageKey;
  ref.listen(_visibleRouteProvider(router), (previous, next) {
    if (previous?.hasValue == true &&
        previous?.valueOrNull != pageKey &&
        next.valueOrNull == pageKey) {
      onReturn();
    }
  });
}
