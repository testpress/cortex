import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validatePickedCustomFormFile', () {
    test('rejects disallowed extensions for file and photo fields', () {
      final exeResult = validatePickedCustomFormFile(
        name: 'malware.exe',
        size: 1024,
        isPhoto: false,
      );
      expect(exeResult, isA<CustomFormFilePickInvalidType>());
      expect(
        (exeResult as CustomFormFilePickInvalidType).allowedExtensions,
        CustomFormFileConstraints.allowedFileExtensions,
      );

      final pdfForPhoto = validatePickedCustomFormFile(
        name: 'document.pdf',
        size: 2048,
        isPhoto: true,
        extension: 'pdf',
      );
      expect(pdfForPhoto, isA<CustomFormFilePickInvalidType>());
      expect(
        (pdfForPhoto as CustomFormFilePickInvalidType).allowedExtensions,
        CustomFormFileConstraints.allowedPhotoExtensions,
      );
    });

    test('rejects empty files and files larger than 10 MB', () {
      expect(
        validatePickedCustomFormFile(
          name: 'empty.pdf',
          size: 0,
          isPhoto: false,
        ),
        isA<CustomFormFilePickInvalidSize>(),
      );

      expect(
        validatePickedCustomFormFile(
          name: 'huge.png',
          size: CustomFormFileConstraints.maxBytes + 1,
          isPhoto: true,
        ),
        isA<CustomFormFilePickInvalidSize>(),
      );
    });

    test('accepts valid file and photo within size and extension bounds', () {
      expect(
        validatePickedCustomFormFile(
          name: 'id_card.pdf',
          size: 512,
          isPhoto: false,
        ),
        isNull,
      );
      expect(
        validatePickedCustomFormFile(
          name: 'avatar.JPG',
          size: CustomFormFileConstraints.maxBytes,
          isPhoto: true,
        ),
        isNull,
      );
    });
  });
}
