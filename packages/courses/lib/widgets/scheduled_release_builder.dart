import 'dart:async';

import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/widgets.dart';

/// Rebuilds [builder] once a scheduled [lesson]'s release time arrives.
class ScheduledReleaseBuilder extends StatefulWidget {
  const ScheduledReleaseBuilder({
    super.key,
    required this.lesson,
    this.isSkeleton = false,
    required this.builder,
  });

  final LessonDto lesson;
  final bool isSkeleton;
  final Widget Function(BuildContext context, String? formattedRelease) builder;

  @override
  State<ScheduledReleaseBuilder> createState() =>
      _ScheduledReleaseBuilderState();
}

class _ScheduledReleaseBuilderState extends State<ScheduledReleaseBuilder> {
  Timer? _releaseTimer;

  @override
  void initState() {
    super.initState();
    _scheduleReleaseRebuild();
  }

  @override
  void didUpdateWidget(covariant ScheduledReleaseBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lesson.start != widget.lesson.start ||
        oldWidget.lesson.hasEnded != widget.lesson.hasEnded ||
        oldWidget.lesson.isScheduled != widget.lesson.isScheduled ||
        oldWidget.isSkeleton != widget.isSkeleton) {
      _scheduleReleaseRebuild();
    }
  }

  @override
  void dispose() {
    _releaseTimer?.cancel();
    super.dispose();
  }

  void _scheduleReleaseRebuild() {
    _releaseTimer?.cancel();
    _releaseTimer = null;

    if (widget.isSkeleton ||
        widget.lesson.hasEnded ||
        !widget.lesson.isScheduled) {
      return;
    }

    final rawStart = widget.lesson.start?.trim();
    final releaseAt =
        rawStart == null ? null : DateTime.tryParse(rawStart)?.toLocal();
    if (releaseAt == null) return;

    final delay = releaseAt.difference(DateTime.now());
    if (delay <= Duration.zero) return;

    _releaseTimer = Timer(delay, () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final formattedRelease = widget.isSkeleton ||
            widget.lesson.hasEnded ||
            !widget.lesson.isScheduled
        ? null
        : DateFormatter.formatFutureApiDateTime(widget.lesson.start);
    return widget.builder(context, formattedRelease);
  }
}
