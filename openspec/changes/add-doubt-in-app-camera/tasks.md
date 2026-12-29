## 1. Dependencies & Localization (`packages/core`)

- [x] 1.1 Add `camera` dependency to `packages/core/pubspec.yaml` and verify package resolution.
- [x] 1.2 Add localized camera strings (`inAppCameraCaptureSemantic`, `inAppCameraCloseSemantic`, `inAppCameraPermissionDenied`, `inAppCameraCaptureFailed`) across `app_en.arb`, `app_ta.arb`, `app_ml.arb`, and `app_ar.arb`, then run `flutter gen-l10n`.

## 2. In-App Camera Service & Screen (`packages/core`)

- [x] 2.1 Implement `AppInAppCamera` and `InAppCameraScreen` in `packages/core/lib/widgets/in_app_camera/` matching the old app model (back camera preview, `48×48dp` top-right close, `72×72dp` bottom-center shutter ring with double-tap guard, `Permission.camera` check, `enableAudio: false`, Sentry logging) using neutral UI primitives.
- [x] 2.2 Export `AppInAppCamera` and `InAppCameraScreen` from `packages/core/lib/core.dart`.

## 3. Doubt Capture & Crop Integration (`packages/discussions`)

- [x] 3.1 Add `inAppCameraProvider` in `packages/discussions` and wire `AskDoubtFormScreen._pickFromCamera` to capture via `AppInAppCamera` before `AppImageCropper`.
- [x] 3.2 Wire `onCameraPick`, `AppInAppCamera`, and `AppImageCropper` (plus processing guard) in `DoubtDetailScreen`'s reply composer.

## 4. Tests & Verification

- [x] 4.1 Add unit/widget tests for `AppInAppCamera` / `InAppCameraScreen` in `packages/core/test/widgets/`.
- [x] 4.2 Update `ask_doubt_form_screen_test.dart` and add reply camera/crop tests in `doubt_detail_screen_test.dart`.
- [x] 4.3 Run `dart format`, `flutter analyze`, and `flutter test` across `packages/core` and `packages/discussions`.
