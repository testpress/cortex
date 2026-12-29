import 'package:core/core.dart';
import 'package:flutter/widgets.dart';

import 'performance_formatters.dart';

class PerformanceFilterBar extends StatelessWidget {
  final PerformanceFiltersData? filters;
  final PerformanceCardFilter current;
  final ValueChanged<PerformanceCardFilter> onChanged;
  final bool showLimit;

  const PerformanceFilterBar({
    super.key,
    required this.filters,
    required this.current,
    required this.onChanged,
    this.showLimit = false,
  });

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final months = filters?.months ?? const <int>[];
    final years = filters?.years ?? const <int>[];
    final subjects = filters?.subjects ?? const <String, String>{};

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _CompactFilterDropdown(
            label: current.month != null
                ? PerformanceFormatters.monthName(current.month!)
                : 'Month',
            onTap: () => _pickMonth(context, months),
          ),
          SizedBox(width: design.spacing.xs),
          _CompactFilterDropdown(
            label: current.year != null ? '${current.year}' : 'All Years',
            onTap: () => _pickYear(context, years),
          ),
          if (showLimit) ...[
            SizedBox(width: design.spacing.xs),
            _CompactFilterDropdown(
              label: current.limit <= 0 ? 'All' : 'Last ${current.limit}',
              onTap: () => _pickLimit(context),
            ),
          ],
          if (subjects.isNotEmpty) ...[
            SizedBox(width: design.spacing.xs),
            _CompactFilterDropdown(
              label:
                  current.subject != null &&
                      current.subject != PerformanceFormatters.defaultSubjectKey
                  ? (subjects[current.subject] ?? current.subject!)
                  : 'Subject',
              onTap: () => _pickSubject(context, subjects),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickMonth(BuildContext context, List<int> months) async {
    final options = <_PickerOption<int?>>[
      const _PickerOption(label: 'All Months', value: null),
      ...months.map(
        (m) =>
            _PickerOption(label: PerformanceFormatters.monthName(m), value: m),
      ),
    ];
    final selected = await _showOptionSheet<int?>(
      context,
      title: 'Select Month',
      options: options,
      currentValue: current.month,
    );
    if (selected != null && selected.didSelect) {
      onChanged(
        selected.value == null
            ? current.copyWith(clearMonth: true)
            : current.copyWith(month: selected.value),
      );
    }
  }

  Future<void> _pickYear(BuildContext context, List<int> years) async {
    final options = <_PickerOption<int?>>[
      const _PickerOption(label: 'All Years', value: null),
      ...years.map((y) => _PickerOption(label: '$y', value: y)),
    ];
    final selected = await _showOptionSheet<int?>(
      context,
      title: 'Select Academic Year',
      options: options,
      currentValue: current.year,
    );
    if (selected != null && selected.didSelect) {
      onChanged(
        selected.value == null
            ? current.copyWith(clearYear: true)
            : current.copyWith(year: selected.value),
      );
    }
  }

  Future<void> _pickSubject(
    BuildContext context,
    Map<String, String> subjects,
  ) async {
    final options = <_PickerOption<String?>>[
      const _PickerOption(label: 'All Subjects', value: null),
      ...subjects.entries.map(
        (e) => _PickerOption(label: e.value, value: e.key),
      ),
    ];
    final selected = await _showOptionSheet<String?>(
      context,
      title: 'Select Subject',
      options: options,
      currentValue: current.subject,
    );
    if (selected != null && selected.didSelect) {
      onChanged(
        selected.value == null
            ? current.copyWith(clearSubject: true)
            : current.copyWith(subject: selected.value),
      );
    }
  }

  Future<void> _pickLimit(BuildContext context) async {
    const options = <_PickerOption<int>>[
      _PickerOption(label: 'Last 5', value: 5),
      _PickerOption(label: 'Last 10', value: 10),
      _PickerOption(label: 'Last 20', value: 20),
      _PickerOption(label: 'All', value: 0),
    ];
    final selected = await _showOptionSheet<int>(
      context,
      title: 'Show Exams',
      options: options,
      currentValue: current.limit,
    );
    if (selected != null && selected.didSelect && selected.value != null) {
      onChanged(current.copyWith(limit: selected.value));
    }
  }
}

class _CompactFilterDropdown extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CompactFilterDropdown({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return AppSemantics.button(
      label: label,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(
            child: Container(
              height: 28,
              padding: EdgeInsets.symmetric(horizontal: design.spacing.sm),
              decoration: BoxDecoration(
                color: design.colors.card,
                borderRadius: BorderRadius.circular(design.radius.sm),
                border: Border.all(color: design.colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText.xxs(label, color: design.colors.onCard),
                  SizedBox(width: design.spacing.xs),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 12,
                    color: design.colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerOption<T> {
  final String label;
  final T value;
  const _PickerOption({required this.label, required this.value});
}

class _PickerResult<T> {
  final bool didSelect;
  final T? value;
  const _PickerResult({required this.didSelect, this.value});
}

Future<_PickerResult<T>?> _showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<_PickerOption<T>> options,
  required T currentValue,
}) {
  final design = Design.of(context);
  final duration = MotionPreferences.duration(context, design.motion.normal);
  var isOpen = true;
  _PickerResult<T>? result;

  return showGeneralDialog<_PickerResult<T>>(
    context: context,
    useRootNavigator: false,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: design.colors.transparent,
    transitionDuration: Duration.zero,
    pageBuilder: (dialogContext, _, _) => DesignProvider(
      config: design,
      child: StatefulBuilder(
        builder: (sheetContext, setState) {
          final navigator = Navigator.of(sheetContext);

          void close([_PickerResult<T>? selected]) {
            if (!isOpen) return;
            result = selected;
            if (duration == Duration.zero) {
              isOpen = false;
              navigator.pop(result);
            } else {
              setState(() => isOpen = false);
            }
          }

          return AppBottomSheet(
            isOpen: isOpen,
            onClose: close,
            animationDuration: duration,
            onAnimationComplete: () {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (sheetContext.mounted &&
                    ModalRoute.of(sheetContext)?.isCurrent == true) {
                  navigator.pop(result);
                }
              });
            },
            child: AppBottomSurface.floating(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: design.spacing.sm),
                padding: EdgeInsets.fromLTRB(
                  design.spacing.lg,
                  design.spacing.md,
                  design.spacing.lg,
                  design.spacing.lg,
                ),
                decoration: BoxDecoration(
                  color: design.colors.card,
                  borderRadius: BorderRadius.circular(design.radius.xxl),
                  boxShadow: design.shadows.floating,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 380),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: Container(
                          width: design.spacing.xl * 1.5,
                          height: 4,
                          decoration: BoxDecoration(
                            color: design.colors.border,
                            borderRadius: BorderRadius.circular(
                              design.radius.full,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: design.spacing.md),
                      AppSemantics.header(
                        label: title,
                        child: AppText.title(title),
                      ),
                      SizedBox(height: design.spacing.md),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: options.map((opt) {
                              final isSelected = opt.value == currentValue;
                              return AppSemantics.button(
                                label: opt.label,
                                selected: isSelected,
                                onTap: () => close(
                                  _PickerResult<T>(
                                    didSelect: true,
                                    value: opt.value,
                                  ),
                                ),
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => close(
                                    _PickerResult<T>(
                                      didSelect: true,
                                      value: opt.value,
                                    ),
                                  ),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 48,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: AppText.body(
                                            opt.label,
                                            color: isSelected
                                                ? design.colors.primary
                                                : design.colors.onSurface,
                                          ),
                                        ),
                                        if (isSelected)
                                          Icon(
                                            LucideIcons.check,
                                            size: 18,
                                            color: design.colors.primary,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
