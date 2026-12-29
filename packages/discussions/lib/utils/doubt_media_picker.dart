import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Shared media dependencies for doubt composition and reply composers.
final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());
final imageCropperProvider = Provider<AppImageCropper>(
  (ref) => AppImageCropper(),
);
final inAppCameraProvider = Provider<AppInAppCamera>((ref) => AppInAppCamera());

/// Picks gallery images up to [maxCount] and crops each sequentially.
///
/// Aborts remaining crops in the batch if the user cancels cropping one image.
Future<void> pickAndCropDoubtGalleryImages({
  required BuildContext context,
  required ImagePicker picker,
  required AppImageCropper cropper,
  required int currentCount,
  required ValueChanged<String> onImageAdded,
  int maxCount = 3,
}) async {
  final remaining = maxCount - currentCount;
  if (remaining <= 0) return;

  final images = await picker.pickMultiImage();
  if (images.isEmpty || !context.mounted) return;

  for (final img in images.take(remaining)) {
    if (!context.mounted) break;
    final croppedPath = await cropper.crop(context, imagePath: img.path);
    if (croppedPath == null || !context.mounted) break;
    onImageAdded(croppedPath);
  }
}

/// Captures a photo using [AppInAppCamera] and crops it before attaching.
///
/// Deletes temporary raw camera files when cropping is cancelled, unmounted,
/// or produces a separate cropped output file.
Future<void> captureAndCropDoubtCameraImage({
  required BuildContext context,
  required AppInAppCamera camera,
  required AppImageCropper cropper,
  required ValueChanged<String> onImageAdded,
}) async {
  final capturedPath = await camera.capture(context);
  if (capturedPath == null) return;
  if (!context.mounted) {
    await _deleteTempFileIfExists(capturedPath);
    return;
  }

  final croppedPath = await cropper.crop(context, imagePath: capturedPath);
  final hasNewCroppedFile = croppedPath != null && croppedPath != capturedPath;

  if (!context.mounted || croppedPath == null || hasNewCroppedFile) {
    await _deleteTempFileIfExists(capturedPath);
  }
  if (!context.mounted) {
    if (hasNewCroppedFile) {
      await _deleteTempFileIfExists(croppedPath);
    }
    return;
  }
  if (croppedPath == null) return;

  onImageAdded(croppedPath);
}

Future<void> _deleteTempFileIfExists(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } on FileSystemException {
    // Best-effort temp cache cleanup; ignore missing or locked files.
  }
}
