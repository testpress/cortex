import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:profile/profile.dart';

import '../../screens/dashboard/widgets/dashboard_card_snow.dart';
import '../../screens/dashboard/widgets/festive_decorate_card.dart';
import '../../widgets/christmas_decorations.dart';

class ProfileRoutes {
  static List<RouteBase> routes(GlobalKey<NavigatorState> rootNavigatorKey) => [
    GoRoute(
      path: '/profile',
      builder: (context, state) => Consumer(
        builder: (_, ref, child) {
          final showSnow = ref.watch(christmasDecorationsActiveProvider);
          return ProfilePage(
            profileCardBuilder: (context, card) => FestiveDecorateCard(
              decoration: showSnow ? const ChristmasCardSnow.profile() : null,
              child: Padding(
                padding: EdgeInsets.only(
                  top: showSnow ? ChristmasCardSnow.topOverhang : 0,
                ),
                child: card,
              ),
            ),
            onBack: AppConfig.showProfileTab
                ? null
                : () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
          );
        },
      ),
      routes: [
        GoRoute(
          name: 'profile-notifications',
          path: 'notifications',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            return NotificationsScreen(onBack: () => context.pop());
          },
        ),
        GoRoute(
          name: 'profile-edit',
          path: 'edit',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            return const EditProfileScreen();
          },
        ),
        GoRoute(
          name: 'profile-settings',
          path: 'settings',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            return AppSettingsScreen(onBack: () => context.pop());
          },
        ),
        GoRoute(
          name: 'profile-login-activity',
          path: 'login-activity',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            return const LoginActivityScreen();
          },
        ),
        GoRoute(
          name: 'profile-certificates',
          path: 'certificates',
          parentNavigatorKey: rootNavigatorKey,
          builder: (context, state) {
            return CertificatesScreen(
              onBack: () => context.pop(),
              onOpenPreview: (certificate) {
                context.pushNamed(
                  'profile-certificate-preview',
                  extra: certificate,
                );
              },
            );
          },
          routes: [
            GoRoute(
              name: 'profile-certificate-preview',
              path: 'preview',
              redirect: (context, state) {
                if (state.extra is! CourseCertificate) {
                  return state.namedLocation('profile-certificates');
                }
                return null;
              },
              builder: (context, state) {
                final certificate = state.extra as CourseCertificate;
                return CertificatePreviewScreen(
                  certificate: certificate,
                  onClose: () => context.pop(),
                );
              },
              parentNavigatorKey: rootNavigatorKey,
            ),
          ],
        ),
      ],
    ),
  ];
}
