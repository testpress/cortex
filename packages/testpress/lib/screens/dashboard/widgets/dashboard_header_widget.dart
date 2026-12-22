import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:courses/courses.dart';

import 'dashboard_santa_greeting.dart';

final _santaGreetingVisitProvider = StateProvider<Object?>((ref) => null);

class DashboardHeaderWidget extends ConsumerWidget {
  final bool isLandscape;
  final Object? christmasAppearance;

  const DashboardHeaderWidget({
    super.key,
    required this.isLandscape,
    this.christmasAppearance,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final design = Design.of(context);
    final instituteName = AppConfig.instituteName;

    final santaVisit = AppConfig.showProfileTab && christmasAppearance != null
        ? ref.watch(_santaGreetingVisitProvider)
        : null;
    final showSanta =
        AppConfig.showProfileTab &&
        christmasAppearance != null &&
        (santaVisit == null || santaVisit == christmasAppearance) &&
        MotionPreferences.shouldAnimate(context) &&
        !MediaQuery.disableAnimationsOf(context);
    final userDetails = AppConfig.showProfileTab
        ? null
        : Consumer(
            builder: (context, ref, _) {
              final user = ref.watch(userProvider).valueOrNull;
              final name = user?.name ?? L10n.of(context).defaultStudentName;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AppText.subtitle(
                    name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: design.colors.textPrimary,
                    ),
                  ),
                  if (user?.username != null && user!.username!.isNotEmpty)
                    AppText.caption(
                      user.username!,
                      style: TextStyle(color: design.colors.textSecondary),
                    ),
                ],
              );
            },
          );

    Widget buildHeader(Widget? trailing) => DashboardHeader(
      title: instituteName.isNotEmpty
          ? instituteName
          : L10n.of(context).homeHeaderTitle,
      logoPath: AppConfig.instituteLogoPath.isNotEmpty
          ? AppConfig.instituteLogoPath
          : null,
      isLandscape: isLandscape,
      backgroundColor: design.colors.card,
      trailing: trailing,
      onMenuPressed: () {
        ref.read(isHomeDrawerOpenProvider.notifier).state = true;
      },
    );

    return LayoutBuilder(
      builder: (context, constraints) => buildHeader(
        showSanta && constraints.maxWidth >= 360
            ? Transform.translate(
                offset: Offset(
                  0,
                  design.spacing.md + DashboardSantaGreeting.footInset,
                ),
                child: DashboardSantaGreeting(
                  key: ValueKey(christmasAppearance),
                  onStarted: santaVisit == null
                      ? () {
                          final visit = ref.read(
                            _santaGreetingVisitProvider.notifier,
                          );
                          visit.state ??= christmasAppearance;
                        }
                      : null,
                ),
              )
            : userDetails,
      ),
    );
  }
}
