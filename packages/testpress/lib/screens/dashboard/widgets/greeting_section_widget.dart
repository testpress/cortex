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

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: greeting),
        DashboardSnowman(key: ValueKey(christmasAppearance)),
      ],
    );
  }
}
