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
Future<void> captureAndCropDoubtCameraImage({
  required BuildContext context,
  required AppInAppCamera camera,
  required AppImageCropper cropper,
  required ValueChanged<String> onImageAdded,
}) async {
  final capturedPath = await camera.capture(context);
  if (capturedPath == null || !context.mounted) return;

  final croppedPath = await cropper.crop(context, imagePath: capturedPath);
  if (croppedPath != null && context.mounted) {
    onImageAdded(croppedPath);
  }
}
