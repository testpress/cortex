import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:html/parser.dart' show parseFragment;

import 'signup_consent_label.dart';
import 'signup_field_toggle.dart';
import 'signup_select_field.dart';

/// Renders an input control for a dynamic [RegistrationField] on signup.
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
            SignupFieldToggle(
              label: caption,
              selected: widget.value == true,
              onTap: () => widget.onChanged(widget.value != true),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: design.spacing.sm),
                child: SignupConsentLabel(
                  markup: field.label,
                  requiredField: field.required,
                ),
              ),
            ),
          ],
        );
      case RegistrationFieldType.select:
      case RegistrationFieldType.radio:
        input = SignupSelectField(
          field: field,
          label: label,
          value: widget.value,
          onChanged: widget.onChanged,
          error: error,
        );
      case RegistrationFieldType.multipleChoice:
        final selected = widget.value as List<String>? ?? const [];
        input = Column(
          children: [
            for (final option in field.options)
              Row(
                children: [
                  SignupFieldToggle(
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
