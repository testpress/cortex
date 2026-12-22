import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

typedef _RouteVisibility = ({ValueKey<String>? pageKey, Object appearance});

final _visibleRouteProvider = StreamProvider.autoDispose
    .family<_RouteVisibility, GoRouter>((ref, router) {
      final delegate = router.routerDelegate;
      final changes = StreamController<_RouteVisibility>();
      ValueKey<String>? lastPageKey;
      var appearance = Object();

      void update() {
        final isForeground =
            WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
        final pageKey = isForeground
            ? delegate.currentConfiguration.lastOrNull?.pageKey
            : null;
        if (pageKey != lastPageKey) appearance = Object();
        lastPageKey = pageKey;
        changes.add((pageKey: pageKey, appearance: appearance));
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

/// Identifies the current foreground visit to this route, if visible.
Object? appRouteAppearance(BuildContext context, WidgetRef ref) {
  final router = GoRouter.maybeOf(context);
  if (router == null) return null;

  final pageKey = GoRouterState.of(context).pageKey;
  final visibility = ref.watch(_visibleRouteProvider(router)).valueOrNull;
  return visibility?.pageKey == pageKey ? visibility?.appearance : null;
}

/// Reads the initial route synchronously while the router resolves its pages.
String appRoutePath(WidgetRef ref, GoRouter router) {
  ref.watch(_visibleRouteProvider(router));
  final current = router.routerDelegate.currentConfiguration;
  return current.isEmpty
      ? router.routeInformationProvider.value.uri.path
      : current.uri.path;
}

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
    final wasVisible = previous?.valueOrNull?.pageKey == pageKey;
    final isVisible = next.valueOrNull?.pageKey == pageKey;
    if (previous?.hasValue == true && wasVisible != isVisible) {
      onChanged(isVisible);
    }
  });
}
