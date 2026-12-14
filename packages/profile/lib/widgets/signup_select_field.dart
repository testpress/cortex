import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:flutter/services.dart' show KeyDownEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

/// Searchable dropdown selector for signup select and radio fields.
class SignupSelectField extends StatefulWidget {
  const SignupSelectField({
    super.key,
    required this.field,
    required this.label,
    required this.value,
    required this.onChanged,
    this.error,
  });

  final RegistrationField field;
  final String label;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final String? error;

  @override
  State<SignupSelectField> createState() => _SignupSelectFieldState();
}

class _SignupSelectFieldState extends State<SignupSelectField> {
  bool _optionsOpen = false;
  String _query = '';

  void _closeOptions() {
    setState(() {
      _optionsOpen = false;
      _query = '';
    });
  }

  void _chooseOption(String? value) {
    _closeOptions();
    widget.onChanged(value);
  }

  void _toggle() {
    if (_optionsOpen) {
      _closeOptions();
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() => _optionsOpen = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final field = widget.field;
    final selected = field.options
        .where((option) => option.value == widget.value)
        .firstOrNull;
    final value = selected?.label ?? l10n.signupSelectOption;
    final options = field.options
        .where((option) => option.label.toLowerCase().contains(_query))
        .toList();
    final colors = design.colors;
    final radius = BorderRadius.circular(design.radius.lg);
    final borderColor = widget.error != null ? colors.error : colors.border;

    return TapRegion(
      onTapUpOutside: _optionsOpen ? (_) => _closeOptions() : null,
      child: Focus(
        canRequestFocus: false,
        onKeyEvent: (_, event) {
          if (_optionsOpen &&
              event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {
            _closeOptions();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.card,
                borderRadius: radius,
                border: Border.all(color: borderColor),
              ),
              child: AppSemantics.dropdown(
                key: ValueKey('signup-options-${field.id}'),
                expanded: _optionsOpen,
                label: widget.label,
                value: value,
                onTap: _toggle,
                child: AppFocusable(
                  onTap: _toggle,
                  borderRadius: radius,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: design.spacing.md,
                        end: design.spacing.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: design.spacing.sm,
                              ),
                              child: AppText.labelBold(
                                value,
                                color: selected == null
                                    ? colors.textTertiary
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                          if (!field.required && selected != null) ...[
                            AppSemantics.button(
                              label: l10n.labelRemove,
                              onTap: () => _chooseOption(null),
                              child: AppFocusable(
                                onTap: () => _chooseOption(null),
                                borderRadius: radius,
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: Icon(
                                    LucideIcons.x,
                                    size: design.iconSize.sm,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: design.iconSize.md,
                              width: 1,
                              child: ColoredBox(color: colors.divider),
                            ),
                          ],
                          SizedBox(width: design.spacing.sm),
                          Icon(
                            _optionsOpen
                                ? LucideIcons.chevronUp
                                : LucideIcons.chevronDown,
                            size: design.iconSize.sm,
                            color: colors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (_optionsOpen)
              Container(
                margin: EdgeInsets.only(top: design.spacing.xs),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: radius,
                  border: Border.all(color: colors.border),
                  boxShadow: design.shadows.floating,
                ),
                child: Column(
                  children: [
                    if (field.options.length > 8)
                      Padding(
                        padding: EdgeInsets.all(design.spacing.sm),
                        child: AppTextField(
                          label: '',
                          hintText: l10n.signupSearchOptions,
                          prefixIcon: LucideIcons.search,
                          onChanged: (value) => setState(() {
                            _query = value.trim().toLowerCase();
                          }),
                        ),
                      ),
                    if (options.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(design.spacing.md),
                        child: AppText.bodySmall(
                          l10n.signupNoOptions,
                          color: colors.textSecondary,
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 208),
                        child: ListView.builder(
                          key: ValueKey(_query),
                          shrinkWrap: true,
                          primary: false,
                          padding: EdgeInsets.all(design.spacing.xs),
                          itemCount: options.length,
                          itemBuilder: (_, index) {
                            final option = options[index];
                            return _buildOption(option.label, option.value);
                          },
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(String label, String value) {
    final design = Design.of(context);
    final colors = design.colors;
    final selected = value == widget.value;
    final radius = BorderRadius.circular(design.radius.md);
    return AppSemantics.button(
      label: label,
      selected: selected,
      onTap: () => _chooseOption(value),
      child: AppFocusable(
        onTap: () => _chooseOption(value),
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: design.spacing.xs),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? colors.onCard.withValues(alpha: 0.07) : null,
                borderRadius: radius,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: design.spacing.sm,
                  vertical: design.spacing.xs,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppText.bodySmall(
                        label,
                        color: colors.textPrimary,
                      ),
                    ),
                    if (selected) ...[
                      SizedBox(width: design.spacing.sm),
                      Icon(
                        LucideIcons.check,
                        color: colors.textPrimary,
                        size: design.iconSize.sm,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
