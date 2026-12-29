## ADDED Requirements

### Requirement: In-App Camera Capture Service
The system SHALL provide a reusable `AppInAppCamera` service and fullscreen `InAppCameraScreen` in `packages/core` exported via `package:core/core.dart`.
- **Permission Check**: Before presenting the camera preview, `AppInAppCamera.capture(context)` SHALL check and request `Permission.camera` (without requesting microphone access, initializing `CameraController` with `enableAudio: false`). If camera permission is denied or permanently denied, it SHALL display a localized error toast and return `null` without opening the screen.
- **Viewfinder & Controls**: `InAppCameraScreen` SHALL render a fullscreen dark viewfinder (`DesignColors.dark().canvas`) selecting the rear camera (`CameraLensDirection.back`, falling back to the first available camera), a top-right `48×48dp` close action (`AppSemantics.button`, `LucideIcons.x`) that cancels and pops `null`, and a bottom-centered `72×72dp` white circular ring shutter button (`AppSemantics.button`).
- **Double-Tap Guard & Immediate Return**: Tapping the shutter button SHALL guard against concurrent taps (`isCapturing`), capture a still JPEG via `takePicture()`, and immediately pop the route with the captured file path without an intermediate review screen.
- **Error Handling**: If no camera is available or camera initialization/capture throws an unexpected exception, the system SHALL report the exception to `SentryService` with tag `component: app_in_app_camera`, show a localized failure toast, and safely return `null`.

#### Scenario: Capturing a photo succeeds
- **WHEN** `AppInAppCamera().capture(context)` is called with camera permission granted and the user taps the shutter button
- **THEN** the camera captures one photo (ignoring duplicate taps while capturing) and returns the captured image file path

#### Scenario: Closing the camera returns null
- **WHEN** the user taps the top-right close button on `InAppCameraScreen`
- **THEN** the screen closes cleanly and `capture` returns `null`

#### Scenario: Camera permission denied returns null
- **WHEN** `Permission.camera` is denied or permanently denied
- **THEN** the system shows a localized permission error toast and returns `null` without opening `InAppCameraScreen`

#### Scenario: Camera initialization or capture failure recovers safely
- **WHEN** no camera is available or `takePicture()` throws an exception
- **THEN** the exception is logged to `SentryService`, a localized error toast is shown, and `capture` returns `null`
