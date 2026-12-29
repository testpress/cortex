# doubt-reply-interaction Specification

## Purpose
TBD - created by archiving change lms-doubt-detail. Update Purpose after archive.
## Requirements
### Requirement: Persistent Reply Composer
The system SHALL anchor a reply composer at the bottom of the doubt detail thread if the status is not `"Closed"`.
- **Closed Status**: If the doubt's status is `"Closed"`, the composer SHALL be hidden or disabled, displaying a read-only locked message instead.

#### Scenario: Replying to a closed doubt
- **GIVEN** the student opens a doubt with status "Closed"
- **WHEN** they look at the bottom of the screen
- **THEN** the reply input field is disabled or hidden and a locked thread notification is shown

### Requirement: Rich-Text Support in Replies
The system SHALL allow students to use rich-text formatting (bold, italic, lists) within their follow-up replies.

#### Scenario: Composing a formatted reply
- **WHEN** the student uses the toolbar to bold text in the composer
- **THEN** the text in the input field displays the bold formatting.

### Requirement: Multi-Format Attachments in Replies
The system SHALL allow students to attach up to 5 files (Images/PDFs) to a follow-up reply.

#### Scenario: Attaching a PDF to a reply
- **WHEN** the student selects a PDF file using the attachment button
- **THEN** the PDF is added to the preview strip with a file icon.

### Requirement: Reply Submission and Feedback
The system SHALL post follow-up comments to the backend `/api/v3/helpdesk/<pk>/followup/` endpoint.
- **Status Change**: Posting a reply to a doubt that is currently `"Resolved"` SHALL automatically revert the doubt's local and remote status back to `"Active"`.

#### Scenario: Replying to a resolved doubt
- **GIVEN** a doubt's status is "Resolved"
- **WHEN** the student posts a reply
- **THEN** the comment is saved and the status transitions to "Active"

### Requirement: Attachment File Upload in Reply
The reply composer SHALL support uploading image attachments to `/api/v3/upload-image/` with `uploaded_for: "doubts"` and `uploaded_for_object_id` set to the ticket's ID.
- **Embedding**: On successful upload, the returned URL SHALL be formatted as an HTML `<img>` tag and appended to the reply body.

#### Scenario: Attaching image to reply
- **GIVEN** the student adds an image to a reply
- **WHEN** the upload succeeds
- **THEN** the image tag is inserted into the reply text body

### Requirement: Camera Capture and Cropping in Doubt Replies
The doubt reply composer SHALL expose the camera icon on `ForumEditorToolbar` and reuse the `AskDoubtFormScreen` camera capture flow (`ImagePicker.pickImage(source: ImageSource.camera)` followed by `AppImageCropper.crop`) up to the 3-attachment limit.

#### Scenario: Capturing and cropping a reply photo
- **WHEN** the student taps the camera icon in an active doubt's reply toolbar, takes a photo, and confirms the crop
- **THEN** the cropped image path is added to `_attachments` and shown in `ForumAttachmentPreview` (until up to 3 attachments are present).

#### Scenario: Cancelling camera capture or crop in a reply
- **WHEN** the student cancels the camera capture or cancels `AppImageCropper`
- **THEN** no attachment is added to the reply composer.

#### Scenario: Disabling reply send during camera/crop processing
- **WHEN** camera capture or cropping is in progress in the reply composer
- **THEN** duplicate camera/gallery taps are ignored and `ForumSendButton` is disabled until processing finishes.

