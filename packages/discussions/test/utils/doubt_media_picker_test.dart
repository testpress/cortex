import 'dart:io';

import 'package:core/core.dart';
import 'package:discussions/utils/doubt_media_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAppInAppCamera extends Fake implements AppInAppCamera {
  final String? resultPath;

  _FakeAppInAppCamera(this.resultPath);

  @override
  Future<String?> capture(BuildContext context) async => resultPath;
}

class _FakeAppImageCropper extends Fake implements AppImageCropper {
  final String? Function(String imagePath) onCrop;

  _FakeAppImageCropper(this.onCrop);

  @override
  Future<String?> crop(
    BuildContext context, {
    required String imagePath,
  }) async => onCrop(imagePath);
}

void main() {
  testWidgets('deletes raw captured file when cropping is cancelled', (
    tester,
  ) async {
    final tempDir = Directory.systemTemp.createTempSync('doubt_camera_test_');
    addTearDown(() => tempDir.deleteSync(recursive: true));

    final rawFile = File('${tempDir.path}/raw_capture.jpg')
      ..writeAsStringSync('raw');

    late BuildContext capturedContext;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          capturedContext = context;
          return const SizedBox();
        },
      ),
    );

    final added = <String>[];
    await captureAndCropDoubtCameraImage(
      context: capturedContext,
      camera: _FakeAppInAppCamera(rawFile.path),
      cropper: _FakeAppImageCropper((_) => null),
      onImageAdded: added.add,
    );

    expect(added, isEmpty);
    expect(rawFile.existsSync(), isFalse);
  });

  testWidgets(
    'deletes raw captured file after crop produces a new output file',
    (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('doubt_camera_test_');
      addTearDown(() => tempDir.deleteSync(recursive: true));

      final rawFile = File('${tempDir.path}/raw_capture.jpg')
        ..writeAsStringSync('raw');
      final croppedFile = File('${tempDir.path}/cropped_capture.jpg')
        ..writeAsStringSync('cropped');

      late BuildContext capturedContext;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            capturedContext = context;
            return const SizedBox();
          },
        ),
      );

      final added = <String>[];
      await captureAndCropDoubtCameraImage(
        context: capturedContext,
        camera: _FakeAppInAppCamera(rawFile.path),
        cropper: _FakeAppImageCropper((_) => croppedFile.path),
        onImageAdded: added.add,
      );

      expect(added, [croppedFile.path]);
      expect(rawFile.existsSync(), isFalse);
      expect(croppedFile.existsSync(), isTrue);
    },
  );
}
