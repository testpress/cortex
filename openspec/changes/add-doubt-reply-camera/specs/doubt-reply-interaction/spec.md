## ADDED Requirements

### Requirement: Camera Capture and Cropping in Doubt Replies
The doubt reply composer SHALL expose the camera icon on `ForumEditorToolbar` and reuse the `AskDoubtFormScreen` camera capture flow (`ImagePicker.pickImage(source: ImageSource.camera)` followed by `AppImageCropper.crop`) up to the 3-attachment limit.

#### Scenario: Capturing and cropping a reply photo
- **WHEN** the student taps the camera icon in an active doubt's reply toolbar, takes a photo, and confirms the crop
- **THEN** the cropped image path is added to `_attachments` and shown in `ForumAttachmentPreview` (until up to 3 attachments are present).

#### Scenario: Cancelling camera capture or crop in a reply
- **WHEN** the student cancels the camera capture or cancels `AppImageCropper`
- **THEN** no attachment is added to the reply composer and any unattached temporary capture file is cleaned up.

#### Scenario: Disabling reply send during camera/crop processing
- **WHEN** camera capture or cropping is in progress in the reply composer
- **THEN** duplicate camera/gallery taps are ignored and `ForumSendButton` is disabled until processing finishes.
