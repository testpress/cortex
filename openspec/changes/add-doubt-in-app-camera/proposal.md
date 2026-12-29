## Why

In the legacy Android app (`InAppCameraActivity`), doubts launched a dedicated fullscreen in-app CameraX viewfinder instead of delegating to an external system camera intent (preventing MDM/device camera blocks and app switching) and returned the captured photo directly to the doubt capture/crop/attach flow.

In Cortex today:
- `AskDoubtFormScreen` opens the external system camera app via `ImagePicker(source: ImageSource.camera)` instead of an in-app camera screen.
- `DoubtDetailScreen`'s reply composer lacks a camera capture button (`onCameraPick`) and image cropping (`AppImageCropper`) altogether.

## What Changes

- Add a reusable fullscreen `InAppCameraScreen` and `AppInAppCamera` service in `packages/core` using the `camera` plugin, aligned with the old Android app's UI and behavior (back camera preview, top-right `48×48dp` close button, bottom-centered `72×72dp` white circular ring shutter button, double-tap capture lock, `CAMERA` permission check, and immediate return of the captured JPEG path).
- Update `AskDoubtFormScreen` (`packages/discussions`) camera capture to use `AppInAppCamera` instead of `ImagePicker(source: ImageSource.camera)` before invoking `AppImageCropper`.
- Wire `AppInAppCamera` and `AppImageCropper` into `DoubtDetailScreen`'s reply composer (`onCameraPick` + sequential gallery cropping) so both asking and replying to doubts support the capture/crop/attach flow.
- Add localized strings in `packages/core/lib/l10n/` across `en`, `ta`, `ml`, and `ar`.
- Add unit and widget tests in `packages/core` and `packages/discussions`.

## Capabilities

### New Capabilities
- `in-app-camera`: Reusable fullscreen in-app camera capture screen and programmatic `AppInAppCamera` service in `packages/core`.

### Modified Capabilities
- `doubts-compose-ui`: Use `AppInAppCamera` instead of the external system camera when capturing doubt photos.
- `doubt-reply-interaction`: Add camera capture (`AppInAppCamera`) and image cropping (`AppImageCropper`) to the doubt reply composer.

## Impact

- **Dependencies**: Adds `camera` to `packages/core/pubspec.yaml`.
- **SDK & Exports**: `packages/core` exposes `AppInAppCamera` and `InAppCameraScreen` in `lib/widgets/in_app_camera/` via `package:core/core.dart`.
- **Domain Package (`packages/discussions`)**: Updates `AskDoubtFormScreen` and `DoubtDetailScreen` reply composer and adds widget/provider tests.
