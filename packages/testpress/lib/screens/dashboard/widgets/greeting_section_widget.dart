import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core/data/data.dart' as dto;
import 'package:core/core.dart';

import 'package:courses/courses.dart';

import '../../../widgets/christmas_decorations.dart';

class GreetingSectionWidget extends ConsumerWidget {
  const GreetingSectionWidget({super.key, this.christmasAppearance});

  final Object? christmasAppearance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final user = userAsync.valueOrNull;

    final greeting = HomeGreetingSection(
      userName: user?.name ?? L10n.of(context).defaultStudentName,
      showName: dto.AppConfig.showProfileTab,
    );

    if (christmasAppearance == null) return greeting;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 96),
          child: greeting,
        ),
        PositionedDirectional(
          end: 4,
          top: -8,
          child: DashboardSnowman(key: ValueKey(christmasAppearance)),
        ),
      ],
    );
  }
}
