import 'package:core/core.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';

import 'store_content_tile.dart';

/// Renders an input control for a single [ProductCustomFormFieldDto] (types 1–15)
/// using neutral core primitives and shared custom form components.
class ProductCustomFormFieldInput extends StatefulWidget {
  const ProductCustomFormFieldInput({
    super.key,
    required this.field,
    required this.value,
    required this.file,
    required this.onAnswerChanged,
    required this.onFileChanged,
    required this.onLocalError,
    this.error,
  });

  final ProductCustomFormFieldDto field;
  final Object? value;
  final CustomFormUpload? file;
  final ValueChanged<Object?> onAnswerChanged;
  final ValueChanged<CustomFormUpload?> onFileChanged;
  final ValueChanged<String> onLocalError;
  final String? error;

  @override
  State<ProductCustomFormFieldInput> createState() =>
      _ProductCustomFormFieldInputState();
}

class _ProductCustomFormFieldInputState
    extends State<ProductCustomFormFieldInput> {
  bool _pickingFile = false;
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: widget.value is String ? widget.value as String : '',
    );
  }

  @override
  void didUpdateWidget(covariant ProductCustomFormFieldInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value is String &&
        widget.value != _textController.text &&
        !widget.field.isDecisionBox &&
        !widget.field.isFileUpload &&
        !widget.field.isMultiSelect &&
        !widget.field.isSingleSelect) {
      _textController.text = widget.value as String;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _handlePickFile() async {
    if (_pickingFile) return;
    setState(() => _pickingFile = true);
    try {
      final result = await pickCustomFormFile(
        isPhoto: widget.field.type == ProductCustomFormFieldDto.typePhoto,
      );
      if (!mounted) return;
      final l10n = L10n.of(context);
      switch (result) {
        case CustomFormFilePickCancelled():
          return;
        case CustomFormFilePickSuccess(:final upload):
          widget.onFileChanged(upload);
        case CustomFormFilePickInvalidSize():
          widget.onLocalError(l10n.signupFileSize);
        case CustomFormFilePickInvalidType(:final allowedExtensions):
          widget.onLocalError(
            l10n.storeCustomFormFileTypeError(allowedExtensions.join(', ')),
          );
      }
    } catch (_) {
      if (mounted) {
        widget.onLocalError(L10n.of(context).storeCustomFormGenericError);
      }
    } finally {
      if (mounted) setState(() => _pickingFile = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final field = widget.field;
    final caption = field.required ? '${field.label} *' : field.label;
    final error = widget.error;

    Widget input;
    var errorInInput = false;

    if (field.isDecisionBox) {
      input = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomFormToggle(
            label: field.label,
            selected: widget.value == true,
            onTap: () => widget.onAnswerChanged(widget.value != true),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: design.spacing.sm),
              child: CustomFormConsentLabel(
                markup: field.consentMarkup,
                requiredField: field.required,
              ),
            ),
          ),
        ],
      );
    } else if (field.isSingleSelect) {
      input = CustomFormSelectField(
        fieldKey: field.slug,
        label: field.label,
        options: field.choices
            .map((choice) => (value: choice, label: choice))
            .toList(growable: false),
        requiredField: field.required,
        value: widget.value is String ? widget.value as String : null,
        onChanged: widget.onAnswerChanged,
        error: error,
      );
    } else if (field.isMultiSelect) {
      final selected = widget.value is List
          ? (widget.value as List).map((e) => e.toString()).toList()
          : const <String>[];
      input = Column(
        children: [
          for (final choice in field.choices)
            Row(
              children: [
                CustomFormToggle(
                  label: choice,
                  selected: selected.contains(choice),
                  onTap: () {
                    final next = selected.contains(choice)
                        ? selected.where((item) => item != choice).toList()
                        : [...selected, choice];
                    widget.onAnswerChanged(next);
                  },
                ),
                Expanded(child: AppText.body(choice)),
              ],
            ),
        ],
      );
    } else if (field.isFileUpload) {
      final upload = widget.file;
      input = Row(
        children: [
          Expanded(
            child: AppButton.secondary(
              label: upload?.name ?? l10n.signupChooseFile,
              backgroundColor: design.colors.card,
              loading: _pickingFile,
              onPressed: _handlePickFile,
            ),
          ),
          if (upload != null && !_pickingFile)
            AppSemantics.button(
              label: l10n.labelRemove,
              onTap: () => widget.onFileChanged(null),
              child: AppFocusable(
                onTap: () => widget.onFileChanged(null),
                borderRadius: BorderRadius.circular(design.radius.sm),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: kMinTouchTargetSize,
                    minHeight: kMinTouchTargetSize,
                  ),
                  child: Center(
                    child: Icon(
                      LucideIcons.x,
                      size: design.iconSize.sm,
                      color: design.colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    } else {
      errorInInput = true;
      input = AppTextField(
        label: caption,
        controller: _textController,
        textStyle: design.typography.labelBold,
        errorText: error,
        keyboardType: switch (field.type) {
          ProductCustomFormFieldDto.typeEmail => TextInputType.emailAddress,
          ProductCustomFormFieldDto.typeNumber =>
            const TextInputType.numberWithOptions(signed: true),
          ProductCustomFormFieldDto.typeDecimal =>
            const TextInputType.numberWithOptions(signed: true, decimal: true),
          ProductCustomFormFieldDto.typeDate ||
          ProductCustomFormFieldDto.typeTime =>
            TextInputType.datetime,
          ProductCustomFormFieldDto.typeWebsite => TextInputType.url,
          ProductCustomFormFieldDto.typeParagraphText =>
            TextInputType.multiline,
          _ => TextInputType.text,
        },
        hintText: switch (field.type) {
          ProductCustomFormFieldDto.typeDate => 'YYYY-MM-DD',
          ProductCustomFormFieldDto.typeTime => 'HH:mm',
          _ => null,
        },
        maxLines:
            field.type == ProductCustomFormFieldDto.typeParagraphText ? 3 : 1,
        textInputAction:
            field.type == ProductCustomFormFieldDto.typeParagraphText
                ? TextInputAction.newline
                : TextInputAction.next,
        onChanged: widget.onAnswerChanged,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!field.isDecisionBox && !errorInInput) ...[
          AppText.labelBold(caption, color: design.colors.textSecondary),
          SizedBox(height: design.spacing.xs),
        ],
        if (field.help.isNotEmpty) ...[
          AppText.caption(field.help, color: design.colors.textTertiary),
          SizedBox(height: design.spacing.xs),
        ],
        input,
        if (error != null && !errorInInput) ...[
          SizedBox(height: design.spacing.xs),
          AppText.bodySmall(error, color: design.colors.error),
        ],
      ],
    );
  }
}
