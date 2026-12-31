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

/// Validates a picked file's extension and size against [CustomFormFileConstraints].
/// Returns `null` when valid, or an error result describing the rejection.
CustomFormFilePickResult? validatePickedCustomFormFile({
  required String name,
  required int size,
  required bool isPhoto,
  String? extension,
}) {
  final allowedExtensions = isPhoto
      ? CustomFormFileConstraints.allowedPhotoExtensions
      : CustomFormFileConstraints.allowedFileExtensions;
  final ext =
      extension?.toLowerCase() ??
      (name.contains('.') ? name.split('.').last.toLowerCase() : '');
  if (ext.isNotEmpty && !allowedExtensions.contains(ext)) {
    return CustomFormFilePickInvalidType(allowedExtensions);
  }
  if (size < CustomFormFileConstraints.minBytes ||
      size > CustomFormFileConstraints.maxBytes) {
    return const CustomFormFilePickInvalidSize();
  }
  return null;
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
  final rejection = validatePickedCustomFormFile(
    name: file.name,
    size: file.size,
    isPhoto: isPhoto,
    extension: file.extension,
  );
  if (rejection != null) {
    return rejection;
  }
  final bytes = await file.xFile.readAsBytes();
  return CustomFormFilePickSuccess((name: file.name, bytes: bytes));
}
