## ADDED Requirements

### Requirement: In-App Camera Capture and Cropping in Doubt Replies
The doubt reply composer SHALL support capturing photos via `AppInAppCamera` and cropping gallery or camera images via `AppImageCropper` up to the 3-attachment limit before attaching them to the reply.
- **Camera Button**: `ForumEditorToolbar` in `_DoubtReplyComposer` SHALL expose `onCameraPick` alongside `onImagePick` when the doubt is not closed.
- **Capture & Crop**: Tapping camera SHALL invoke `AppInAppCamera.capture(context)`, pass any captured file to `AppImageCropper.crop(context, imagePath: ...)`, and attach the cropped image only if cropping succeeds.
- **Gallery Sequential Crop**: Gallery selections SHALL crop sequentially via `AppImageCropper` and abort remaining batch crops if cancelled.

#### Scenario: Capturing and cropping a photo in a doubt reply
- **WHEN** the student taps the camera icon in the doubt reply toolbar, captures a photo, and confirms crop
- **THEN** the cropped image SHALL be added to the reply attachment preview list

#### Scenario: Cancelling reply camera capture or crop attaches nothing
- **WHEN** the student dismisses `InAppCameraScreen` or cancels `AppImageCropper` in a doubt reply
- **THEN** no image SHALL be added to the reply attachments
