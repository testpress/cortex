## MODIFIED Requirements

### Requirement: Rich Text Editor
The system SHALL provide a rich-text editor for the doubt content to support structured questions.
- **Formatting**: The editor SHALL support bold, italic, bulleted lists, and code blocks.
- **Media**: The editor SHALL support picking up to 3 images from the photo library/gallery or capturing directly via the fullscreen `AppInAppCamera` in-app camera screen (rather than delegating to an external system camera app).
- **Image Cropping**: Selected or captured images SHALL be cropped using `AppImageCropper` prior to attachment. If cropping succeeds, the cropped image SHALL be added to the attachment list. If cropping is cancelled, the image SHALL NOT be attached.
- **Sequential Multi-Crop UX**: When multiple images are selected from the photo gallery, each image SHALL be cropped sequentially. If the user cancels cropping for an image, the system SHALL abort cropping the remaining images in the batch.
- **Processing Feedback**: While an image is being captured, cropped, or processed, the system SHALL display an `AppLoadingIndicator` overlay.
- **Inline Embedding**: Any selected or captured images SHALL be uploaded to the doubt image endpoint and embedded inline as `<img src="..." />` tags within the description HTML.
- **Validation**: The validation of the description field SHALL allow submission if either the plain-text representation is not empty or at least one image attachment is selected.
- **Error Display**: The rich-text editor field SHALL support displaying an optional inline error border and error message underneath when validation fails.

#### Scenario: Capturing image from in-app camera with cropping
- **WHEN** the user taps the camera toolbar button, captures a photo via `AppInAppCamera`, and completes cropping
- **THEN** the system SHALL add the cropped photo to the attachment preview list

#### Scenario: Cancelling in-app camera capture
- **WHEN** the user taps the camera toolbar button and dismisses `InAppCameraScreen` (`capture` returns `null`)
- **THEN** the system SHALL NOT launch `AppImageCropper` and SHALL NOT modify attachments
