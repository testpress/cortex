// ignore_for_file: depend_on_referenced_packages

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:profile/profile.dart';
import 'package:testpress/navigation/routes/profile_routes.dart';
import 'package:testpress/widgets/dashboard_drawer.dart';

class _Authenticated extends Auth {
  @override
  bool build() => true;
}

class _UserRepository extends Fake implements UserRepository {
  @override
  Future<UserDto> refreshProfile() async =>
      const UserDto(id: '1', name: 'Student');
}

void main() {
  testWidgets('Profile Back matches its navigation configuration', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        authProvider.overrideWith(_Authenticated.new),
        instituteSettingsProvider.overrideWith((ref) => null),
        userProvider.overrideWith((ref) => Stream.value(null)),
        userRepositoryProvider.overrideWith((ref) async => _UserRepository()),
        appVersionProvider.overrideWith((ref) async => '1.0'),
        isHomeDrawerOpenProvider.overrideWith(
          (ref) => !AppConfig.showProfileTab,
        ),
      ],
    );
    addTearDown(container.dispose);

    final rootNavigatorKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppConfig.showProfileTab ? '/profile' : '/study',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) =>
              Stack(children: [shell, const DashboardDrawer()]),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) => const Text('Home screen'),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/study',
                  builder: (context, state) => const Text('Study screen'),
                ),
              ],
            ),
            StatefulShellBranch(routes: ProfileRoutes.routes(rootNavigatorKey)),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: DesignProvider(
          config: DesignConfig.defaults(),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: LocalizationProvider.delegates,
            supportedLocales: LocalizationProvider.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final profileBack = find.descendant(
      of: find.byType(SectionHeader),
      matching: find.byType(AppBackButton),
    );
    if (AppConfig.showProfileTab) {
      expect(find.byType(ProfilePage), findsOneWidget);
      expect(profileBack, findsNothing);
      return;
    }

    final l10n = L10n.of(tester.element(find.byType(DashboardDrawer)));
    final drawerProfile = find.text(l10n.drawerProfile);
    await tester.scrollUntilVisible(drawerProfile, 200);
    await tester.tap(drawerProfile);
    await tester.pumpAndSettle();

    expect(container.read(isHomeDrawerOpenProvider), isFalse);
    expect(find.byType(ProfilePage), findsOneWidget);
    await tester.tap(profileBack);
    await tester.pumpAndSettle();
    expect(find.text('Study screen'), findsOneWidget);

    router.go('/profile');
    await tester.pumpAndSettle();
    await tester.tap(profileBack);
    await tester.pumpAndSettle();
    expect(find.text('Home screen'), findsOneWidget);
  });
}
