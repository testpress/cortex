## Context

The legacy Android app's `InAppCameraActivity.kt` (`activity_in_app_camera.xml`, `ic_shutter.xml`) provides a minimal fullscreen CameraX experience:
- Requests `CAMERA` permission; shows a toast and finishes if denied.
- Fullscreen black (`#000000`) canvas with live back-camera preview (`CameraSelector.DEFAULT_BACK_CAMERA`).
- Top-right `48×48dp` close button (`16dp` inset inside safe area) returning cancelled result (`null`).
- Bottom-centered `72×72dp` white circular shutter button with outer ring (`50dp` bottom margin inside safe area) and an `isCapturing` guard to prevent duplicate captures.
- Captures a `.jpg` immediately on tap and returns it straight to the caller without an intermediate review/retake screen, where the doubt flow then crops and attaches it.

## Goals / Non-Goals

**Goals:**
- Provide a neutral-UI `AppInAppCamera` service & `InAppCameraScreen` in `packages/core` matching `AppImageCropper`'s injectable pattern so domain packages and widget tests can inject fakes cleanly.
- Keep audio disabled (`enableAudio: false`) on `CameraController` so only camera permission is required (no microphone prompt).
- Handle permission denial, missing/unavailable cameras, and capture exceptions gracefully via localized `AppToast` messages and `SentryService` reporting before returning `null`.
- Use the same capture -> `AppImageCropper` -> attach flow in both `AskDoubtFormScreen` and `DoubtDetailScreen`'s reply composer.

**Non-Goals:**
- Replacing `ImagePicker` in non-doubt features (AI chat, profile avatar, webviews).
- Adding flash/lens-switcher/zoom/retake UI beyond the old app model.
- Changing the existing 3-attachment maximum in `AskDoubtFormScreen` or `DoubtDetailScreen` reply composer.

## Decisions

1. **Injectable `AppInAppCamera` Service in `packages/core`:**
   - Mirrors `AppImageCropper` (`packages/core/lib/widgets/image_cropper/app_image_cropper.dart`): exposes `Future<String?> capture(BuildContext context)` (injectable constructor callbacks for permission requests, available cameras, and controller creation so unit/widget tests do not require real camera hardware).
   - Pushes `InAppCameraScreen` via `Navigator.of(context, rootNavigator: true).push<String?>(AppRoute(page: ...))` adhering to Cortex navigation and Neutral UI rules.

2. **Neutral UI & Dark Studio Palette:**
   - Uses `DesignColors.dark().canvas` (black camera backdrop) and `DesignColors.dark().textPrimary` (white controls/ring), paired with `AppSemantics.button`, `LucideIcons.x`, `AppLoadingIndicator`, and `AppToast` — zero Material/Cupertino widgets.

3. **Shared Doubt Composer Capture & Crop Flow (`packages/discussions`):**
   - `AskDoubtFormScreen` keeps `imagePickerProvider` (gallery multi-pick) and `imageCropperProvider`, adds `inAppCameraProvider`, and switches `_pickFromCamera()` from `picker.pickImage(source: ImageSource.camera)` to `camera.capture(context)` followed by `cropper.crop(context, imagePath: capturedPath)`.
   - `DoubtDetailScreen`'s `_DoubtReplyComposer` exposes `onCameraPick: _pickFromCamera` on `ForumEditorToolbar`, shares the `inAppCameraProvider` / `imageCropperProvider` / `imagePickerProvider` providers, and crops both camera captures and gallery selections sequentially (matching `AskDoubtFormScreen`).
