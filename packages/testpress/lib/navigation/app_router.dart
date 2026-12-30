import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'routes.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:profile/profile.dart';
import '../widgets/christmas_decorations.dart';
import '../widgets/dashboard_drawer.dart';
import 'bootstrap_provider.dart';
import 'deep_link_handler.dart';

const _signedInBootstrapStates = {
  BootstrapState.authenticated,
  BootstrapState.enforceStudentData,
  BootstrapState.parallelLoginRequired,
};

/// The root navigator key for the whole app
final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Provider that exposes the application router.
final goRouterProvider = Provider<GoRouter>((ref) {
  const allTabs = NavTab.values;

  // Start on /home when already logged in or guest browsing is enabled;
  // otherwise launch unauthenticated users directly on /login.
  final isLoggedIn = ref.read(cachedAuthFlagProvider);
  final initialLocation = (isLoggedIn || AppConfig.allowGuestBrowsing)
      ? '/home'
      : '/login';

  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: initialLocation,
    observers: [SentryService.createNavigatorObserver()],
    redirect: (context, state) => AuthRoutes.redirect(context, state),
    onException: (context, state, router) {
      if (state.error != null) {
        ref
            .read(sentryServiceProvider)
            .captureException(state.error!, stackTrace: StackTrace.current);
      }
      router.go(DeepLinkHandler.defaultRoute);
    },
    routes: [
      ...AuthRoutes.routes,
      ...DeepLinkRoutes.routes,
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => _AppShellBuilder(
          navigationShell: navigationShell,
          allTabs: allTabs,
        ),
        branches: allTabs.map((tab) {
          final routes = switch (tab) {
            NavTab.home => HomeRoutes.routes(_rootNavigatorKey),
            NavTab.study => StudyRoutes.routes(_rootNavigatorKey),
            NavTab.exams => ExamsRoutes.routes(_rootNavigatorKey),
            NavTab.ai => AiRoutes.routes(_rootNavigatorKey),
            NavTab.store => GlobalRoutes.storeRoutes(_rootNavigatorKey),
            NavTab.info => GlobalRoutes.infoRoutes(_rootNavigatorKey),
            NavTab.profile => ProfileRoutes.routes(_rootNavigatorKey),
          };
          return StatefulShellBranch(routes: routes);
        }).toList(),
      ),
      ...GlobalRoutes.immersiveRoutes(_rootNavigatorKey),
    ],
  );

  ref.listen(bootstrapProvider, (previous, next) {
    if (next == BootstrapState.unauthenticated &&
        _signedInBootstrapStates.contains(previous)) {
      router.go('/login');
      return;
    }
    router.refresh();
  });

  return router;
});

enum NavTab {
  home('/home', 'Home', LucideIcons.home),
  study('/study', 'Study', LucideIcons.bookOpen),
  exams('/exams', 'Exam', LucideIcons.fileText),
  ai('/ai', 'AI', LucideIcons.bot),
  store('/store', 'Store', LucideIcons.store),
  info('/info', 'Info', LucideIcons.squarePlay),
  profile('/profile', 'Profile', LucideIcons.user);

  final String id;
  final String label;
  final IconData icon;

  const NavTab(this.id, this.label, this.icon);

  AppTabItem toTabItem([
    InstituteSettings? settings,
    bool? christmasDecorations,
  ]) {
    String currentLabel = label;
    if (this == NavTab.store &&
        settings != null &&
        settings.storeLabel.isNotEmpty) {
      currentLabel = settings.storeLabel;
    }
    final showChristmas = christmasDecorations ?? christmasDecorationsEnabled;
    return AppTabItem(
      id: id,
      label: currentLabel,
      icon: icon,
      iconBuilder: showChristmas
          ? (context, isActive, color, size) => ChristmasTabIcon(
              icon: icon,
              isActive: isActive,
              color: color,
              size: size,
            )
          : null,
    );
  }

  static List<NavTab> active([InstituteSettings? settings]) {
    return values.where((tab) {
      return switch (tab) {
        NavTab.exams => AppConfig.showExamTab,
        NavTab.info => AppConfig.showInfoTab,
        NavTab.store => settings?.storeEnabled ?? false,
        NavTab.profile => AppConfig.showProfileTab,
        NavTab.ai => settings?.enableAiChatbot ?? false,
        _ => true,
      };
    }).toList();
  }
}

List<AppTabItem> buildPrimaryNavigationItems([InstituteSettings? settings]) {
  return NavTab.active(settings).map((tab) => tab.toTabItem(settings)).toList();
}

class _AppShellBuilder extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  final List<NavTab> allTabs;

  const _AppShellBuilder({
    required this.navigationShell,
    required this.allTabs,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(instituteSettingsProvider);
    final isChristmas = ref.watch(christmasDecorationsActiveProvider);
    final activeTabs = NavTab.active(settings);
    final items = activeTabs
        .map((tab) => tab.toTabItem(settings, isChristmas))
        .toList();
    final isLogoutSheetOpen = ref.watch(isLogoutSheetOpenProvider);
    final activeTabId = allTabs[navigationShell.currentIndex].id;
    final isOnHomeTab = activeTabId == NavTab.home.id;

    void closeSheet() =>
        ref.read(isLogoutSheetOpenProvider.notifier).state = false;

    final shell = LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        return Stack(
          children: [
            AppShell(
              bottomNavigationBarHandlesSafeArea: true,
              bottomNavigationBar: AppTabBar(
                items: items,
                activeItemId: activeTabId,
                pillOverlayBuilder: isChristmas
                    ? (context, activeIndex, itemCount) =>
                          ChristmasTabBarOverlay(
                            activeIndex: activeIndex,
                            itemCount: itemCount,
                          )
                    : null,
                onTabChange: (id) => _onTabItemTapped(
                  navigationShell,
                  id,
                  allTabs: allTabs,
                  ref: ref,
                  context: context,
                ),
              ),
              navigationRail: AppNavigationRail(
                items: items,
                activeItemId: activeTabId,
                itemOverlayBuilder: isChristmas
                    ? (context, index, isActive) => ChristmasRailItemOverlay(
                        index: index,
                        isActive: isActive,
                      )
                    : null,
                onTabChange: (id) => _onTabItemTapped(
                  navigationShell,
                  id,
                  allTabs: allTabs,
                  ref: ref,
                  context: context,
                ),
              ),
              drawer: DashboardDrawer(isLandscape: isLandscape),
              bottomSheet: AppBottomSheet(
                isOpen: isLogoutSheetOpen,
                onClose: closeSheet,
                child: LogoutConfirmationSheet(
                  onConfirm: () async {
                    final router = GoRouter.of(context);
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) {
                      closeSheet();
                    }
                    if (router.routeInformationProvider.value.uri.toString() !=
                        '/login') {
                      router.go('/login');
                    }
                  },
                  onCancel: closeSheet,
                ),
              ),
              child: navigationShell,
            ),
          ],
        );
      },
    );

    return PopScope(
      canPop: !isLogoutSheetOpen && isOnHomeTab,
      onPopInvokedWithResult: (didPop, _) => _handleBackNavigation(
        didPop: didPop,
        isLogoutSheetOpen: isLogoutSheetOpen,
        isOnHomeTab: isOnHomeTab,
        onCloseSheet: closeSheet,
        ref: ref,
        context: context,
      ),
      child: shell,
    );
  }

  void _handleBackNavigation({
    required bool didPop,
    required bool isLogoutSheetOpen,
    required bool isOnHomeTab,
    required VoidCallback onCloseSheet,
    required WidgetRef ref,
    required BuildContext context,
  }) {
    if (didPop) return;
    if (isLogoutSheetOpen) {
      onCloseSheet();
      return;
    }
    if (!isOnHomeTab) {
      _onTabItemTapped(
        navigationShell,
        NavTab.home.id,
        allTabs: allTabs,
        ref: ref,
        context: context,
      );
    }
  }
}

void _onTabItemTapped(
  StatefulNavigationShell navigationShell,
  String id, {
  required List<NavTab> allTabs,
  required WidgetRef ref,
  required BuildContext context,
}) {
  final isAuthenticated = ref.read(isAuthenticatedProvider);
  if (!isAuthenticated && !AuthRoutes.isGuestBrowsablePath(id)) {
    final encoded = Uri.encodeComponent(id);
    GoRouter.of(context).push('/login?redirect=$encoded');
    return;
  }

  final index = allTabs.indexWhere((tab) => tab.id == id);
  if (index != -1 && allTabs[index] == NavTab.profile) {
    ref
        .read(userRepositoryProvider.future)
        .then((repo) => repo.refreshProfile().ignore())
        .ignore();
  }
  navigationShell.goBranch(index != -1 ? index : 0);
}
