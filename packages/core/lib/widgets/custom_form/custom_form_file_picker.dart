import 'package:file_picker/file_picker.dart';

import 'custom_form_upload.dart';

/// Result of attempting to pick a file for a custom form upload field.
sealed class CustomFormFilePickResult {
  const CustomFormFilePickResult();
}

class CustomFormFilePickCancelled extends CustomFormFilePickResult {
  const CustomFormFilePickCancelled();
}

class CustomFormFilePickSuccess extends CustomFormFilePickResult {
  const CustomFormFilePickSuccess(this.upload);
  final CustomFormUpload upload;
}

class CustomFormFilePickInvalidSize extends CustomFormFilePickResult {
  const CustomFormFilePickInvalidSize();
}

class CustomFormFilePickInvalidType extends CustomFormFilePickResult {
  const CustomFormFilePickInvalidType(this.allowedExtensions);
  final List<String> allowedExtensions;
}

/// Opens the platform file picker constrained to allowed extensions and size.
Future<CustomFormFilePickResult> pickCustomFormFile({
  required bool isPhoto,
}) async {
  final allowedExtensions = isPhoto
      ? CustomFormFileConstraints.allowedPhotoExtensions
      : CustomFormFileConstraints.allowedFileExtensions;
  final result = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: allowedExtensions,
  );
  if (result == null || result.files.isEmpty) {
    return const CustomFormFilePickCancelled();
  }
  final file = result.files.single;
  final ext =
      file.extension?.toLowerCase() ??
      (file.name.contains('.') ? file.name.split('.').last.toLowerCase() : '');
  if (ext.isNotEmpty && !allowedExtensions.contains(ext)) {
    return CustomFormFilePickInvalidType(allowedExtensions);
  }
  if (file.size < CustomFormFileConstraints.minBytes ||
      file.size > CustomFormFileConstraints.maxBytes) {
    return const CustomFormFilePickInvalidSize();
  }
  final bytes = await file.xFile.readAsBytes();
  return CustomFormFilePickSuccess((name: file.name, bytes: bytes));
}
