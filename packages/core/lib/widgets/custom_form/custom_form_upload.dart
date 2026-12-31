import 'dart:typed_data';

/// Shared in-memory uploaded file payload for dynamic custom form fields.
typedef CustomFormUpload = ({String name, Uint8List bytes});

/// Minimum accessible touch target size (WCAG 2.5.5) for custom form controls.
const double kCustomFormMinTouchTarget = 48.0;

/// Validation constraints matching backend `FormForCustomForm`.
abstract final class CustomFormFileConstraints {
  static const int minBytes = 1;
  static const int maxBytes = 10 * 1024 * 1024; // 10 MB

  static const List<String> allowedPhotoExtensions = ['jpg', 'jpeg', 'png'];

  static const List<String> allowedFileExtensions = [
    'pdf',
    'doc',
    'docx',
    'jpg',
    'jpeg',
    'png',
    'txt',
  ];
}
