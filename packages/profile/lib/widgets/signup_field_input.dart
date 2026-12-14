import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart'
    show KeyDownEvent, LogicalKeyboardKey, TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:html/dom.dart' as html;
import 'package:html/parser.dart' show parseFragment;

class SignupFieldInput extends StatefulWidget {
  const SignupFieldInput({
    super.key,
    required this.field,
    required this.value,
    required this.onChanged,
    this.error,
  });

  final RegistrationField field;
  final Object? value;
  final ValueChanged<Object?> onChanged;
  final String? error;

  @override
  State<SignupFieldInput> createState() => _SignupFieldInputState();
}

class _SignupFieldInputState extends State<SignupFieldInput> {
  bool _pickingFile = false;
  bool _optionsOpen = false;
  String _query = '';

  Future<void> _pickFile() async {
    if (_pickingFile) return;
    setState(() => _pickingFile = true);
    try {
      final photo = widget.field.type == RegistrationFieldType.photo;
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'jpg',
          'jpeg',
          'png',
          if (!photo) ...['pdf', 'doc', 'docx', 'txt'],
        ],
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      if (file.size < 1 || file.size > 10 * 1024 * 1024) {
        AppToast.show(
          context,
          message: L10n.of(context).signupFileSize,
          isError: true,
        );
        return;
      }
      final bytes = await file.xFile.readAsBytes();
      if (mounted) widget.onChanged((name: file.name, bytes: bytes));
    } catch (_) {
      if (mounted) {
        AppToast.show(
          context,
          message: L10n.of(context).loginErrorGenericRequest,
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _pickingFile = false);
    }
  }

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

  Widget _buildDropdown(String label) {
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

    void toggle() {
      if (_optionsOpen) {
        _closeOptions();
      } else {
        FocusManager.instance.primaryFocus?.unfocus();
        setState(() => _optionsOpen = true);
      }
    }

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
              child: Semantics(
                key: ValueKey('signup-options-${field.id}'),
                button: true,
                expanded: _optionsOpen,
                label: label,
                value: value,
                onTap: toggle,
                child: AppFocusable(
                  onTap: toggle,
                  borderRadius: radius,
                  focusColor: colors.textSecondary,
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
                                focusColor: colors.textSecondary,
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
        focusColor: colors.textSecondary,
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

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final field = widget.field;
    final label = parseFragment(field.label).text?.trim() ?? '';
    final caption = field.required ? '$label *' : label;
    final error = widget.error;
    final type = field.type;

    Widget input;
    var errorInInput = false;
    switch (type) {
      case RegistrationFieldType.decision:
        input = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Toggle(
              label: caption,
              selected: widget.value == true,
              onTap: () => widget.onChanged(widget.value != true),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: design.spacing.sm),
                child: _ConsentLabel(
                  markup: field.label,
                  requiredField: field.required,
                ),
              ),
            ),
          ],
        );
      case RegistrationFieldType.select:
      case RegistrationFieldType.radio:
        input = _buildDropdown(label);
      case RegistrationFieldType.multipleChoice:
        final selected = widget.value as List<String>? ?? const [];
        input = Column(
          children: [
            for (final option in field.options)
              Row(
                children: [
                  _Toggle(
                    label: option.label,
                    selected: selected.contains(option.value),
                    onTap: () => widget.onChanged(
                      selected.contains(option.value)
                          ? selected.where((id) => id != option.value).toList()
                          : [...selected, option.value],
                    ),
                  ),
                  Expanded(child: AppText.body(option.label)),
                ],
              ),
          ],
        );
      case RegistrationFieldType.file:
      case RegistrationFieldType.photo:
        final upload = widget.value as RegistrationUpload?;
        input = Row(
          children: [
            Expanded(
              child: AppButton.secondary(
                label: upload?.name ?? l10n.signupChooseFile,
                backgroundColor: design.colors.card,
                loading: _pickingFile,
                onPressed: _pickFile,
              ),
            ),
            if (upload != null && !_pickingFile)
              AppSemantics.button(
                label: l10n.labelRemove,
                onTap: () => widget.onChanged(null),
                child: AppFocusable(
                  onTap: () => widget.onChanged(null),
                  child: const SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(LucideIcons.x),
                  ),
                ),
              ),
          ],
        );
      default:
        errorInInput = true;
        input = AppTextField(
          label: '',
          textStyle: design.typography.labelBold,
          errorText: error,
          keyboardType: switch (type) {
            RegistrationFieldType.email => TextInputType.emailAddress,
            RegistrationFieldType.phone => TextInputType.phone,
            RegistrationFieldType.integer =>
              const TextInputType.numberWithOptions(signed: true),
            RegistrationFieldType.decimal =>
              const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
            RegistrationFieldType.date ||
            RegistrationFieldType.time => TextInputType.datetime,
            RegistrationFieldType.website => TextInputType.url,
            RegistrationFieldType.paragraph => TextInputType.multiline,
            _ => TextInputType.text,
          },
          hintText: switch (type) {
            RegistrationFieldType.date => 'YYYY-MM-DD',
            RegistrationFieldType.time => 'HH:mm',
            _ => null,
          },
          maxLines: type == RegistrationFieldType.paragraph ? 3 : 1,
          textInputAction: type == RegistrationFieldType.paragraph
              ? TextInputAction.newline
              : TextInputAction.next,
          onChanged: widget.onChanged,
          autofillHints: field.id == 'first_name'
              ? const [AutofillHints.givenName]
              : null,
        );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (type != RegistrationFieldType.decision) ...[
          AppText.cardTitle(caption, color: design.colors.textSecondary),
          SizedBox(height: design.spacing.xs),
        ],
        input,
        if (error != null && !errorInInput)
          AppText.bodySmall(error, color: design.colors.error),
      ],
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Design.of(context).colors;
    return Semantics(
      label: label,
      checked: selected,
      onTap: onTap,
      child: AppFocusable(
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            selected ? LucideIcons.squareCheck : LucideIcons.square,
            color: selected ? colors.primary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Renders consent as text and links. Embedded content and scripts are ignored.
class _ConsentLabel extends StatefulWidget {
  const _ConsentLabel({required this.markup, required this.requiredField});

  final String markup;
  final bool requiredField;

  @override
  State<_ConsentLabel> createState() => _ConsentLabelState();
}

class _ConsentLabelState extends State<_ConsentLabel> {
  final _links = <Uri, TapGestureRecognizer>{};

  @override
  void dispose() {
    for (final recognizer in _links.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  Future<void> _openLink(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Show the same feedback for missing and failing browser handlers.
    }
    if (mounted) {
      AppToast.show(
        context,
        message: L10n.of(context).couldNotOpenLink,
        isError: true,
      );
    }
  }

  Iterable<InlineSpan> _spans(Iterable<html.Node> nodes, Color color) sync* {
    for (final node in nodes) {
      if (node is html.Text) {
        yield TextSpan(text: node.text.replaceAll(RegExp(r'\s+'), ' '));
      } else if (node is html.Element) {
        switch (node.localName) {
          case 'script' || 'style' || 'iframe' || 'object':
            continue;
          case 'br':
            yield const TextSpan(text: '\n');
          case 'a':
            final href = node.attributes['href']?.trim();
            final link = href == null || href.isEmpty
                ? null
                : Uri.tryParse(href);
            final uri = link == null
                ? null
                : Uri.tryParse(AppConfig.apiBaseUrl)?.resolveUri(link);
            if (uri != null &&
                (uri.scheme == 'https' || uri.scheme == 'http') &&
                uri.host.isNotEmpty &&
                uri.userInfo.isEmpty) {
              yield TextSpan(
                text: node.text,
                style: TextStyle(
                  color: color,
                  decoration: TextDecoration.underline,
                ),
                recognizer: _links.putIfAbsent(
                  uri,
                  () => TapGestureRecognizer()..onTap = () => _openLink(uri),
                ),
              );
            } else {
              yield* _spans(node.nodes, color);
            }
          default:
            yield* _spans(node.nodes, color);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    return Text.rich(
      TextSpan(
        children: [
          ..._spans(parseFragment(widget.markup).nodes, design.colors.primary),
          if (widget.requiredField) const TextSpan(text: ' *'),
        ],
      ),
      style: design.typography.body.copyWith(color: design.colors.textPrimary),
    );
  }
}
