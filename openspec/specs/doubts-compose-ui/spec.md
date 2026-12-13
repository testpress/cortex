# doubts-compose-ui Specification

## Purpose
TBD - created by archiving change lms-ask-doubt-form. Update Purpose after archive.
## Requirements
### Requirement: Doubt Composition Form
The system SHALL provide a screen for users to compose and submit new academic doubts.
- **Fields**: Title (Plain Text), Category (Hierarchical Topic selection), and Question Content (Rich Text).
- **Validation**: The primary submit action SHALL remain tappable without a visual disabled cue when fields are incomplete (it SHALL be disabled only while submitting or processing an image). Tapping it SHALL validate that Title, Question Content (text or at least one attachment), and Category are all provided. When any required field is missing, the system SHALL NOT submit and SHALL display an inline error message (and error border on text/editor fields) for each missing field. Each field's inline error SHALL clear as soon as the user provides valid input for that field.
- **Navigation (Success)**: Upon successful submission, the system SHALL dismiss the form and navigate the user to the newly created doubt's detail screen.
- **Navigation (Failure)**: Upon a submission error, the system SHALL dismiss the form and display an error toast message on the underlying screen.
- **Submission Routing**: When AI doubts are enabled (`enableAiDoubt` is true), tapping submit SHALL present the user with a choice between AI and Mentor routing. When AI doubts are disabled (`enableAiDoubt` is false), the system SHALL bypass the options sheet and immediately submit the query as a Mentor doubt.

#### Scenario: Submitting a valid doubt successfully
- **GIVEN** the user has entered a title, selected a category, and provided content
- **WHEN** the user submits the doubt and the API responds successfully
- **THEN** the system SHALL dismiss the doubt composition form and navigate to the newly created doubt detail screen

#### Scenario: Tapping submit with empty fields shows inline validation errors
- **GIVEN** the user has not entered a title, description/attachments, or finalized a category
- **WHEN** the user moves between fields without entering values
- **THEN** the system SHALL NOT show validation errors yet
- **WHEN** the user taps the Next/submit button
- **THEN** the system SHALL NOT submit or open the submission options sheet
- **AND** the system SHALL display inline error messages and error borders for the missing title and description fields, and an inline error message for the missing category

#### Scenario: Typing or providing input clears field validation errors
- **GIVEN** inline validation errors are displayed on the title, description, and category fields
- **WHEN** the user enters non-empty text in the title field, enters text or attaches an image in the description field, or finalizes a category
- **THEN** the corresponding field's inline error message and error border SHALL clear immediately

#### Scenario: Submitting a doubt fails
- **GIVEN** the user submits the doubt
- **WHEN** the API responds with an error
- **THEN** the system SHALL dismiss the doubt composition form and show an error toast message

#### Scenario: Submitting when AI doubts are disabled
- **GIVEN** `enableAiDoubt` is false
- **WHEN** the user taps submit on a valid doubt
- **THEN** the system SHALL NOT present the submission options sheet
- **AND** the system SHALL submit the doubt directly with query type Mentor

#### Scenario: Submitting with isAskAi flag when AI doubts are disabled
- **GIVEN** `enableAiDoubt` is false
- **WHEN** the form is opened with `isAskAi` set to true
- **THEN** the system SHALL override the AI target and submit the doubt directly with query type Mentor

### Requirement: Rich Text Editor
The system SHALL provide a rich-text editor for the doubt content to support structured questions.
- **Formatting**: The editor SHALL support bold, italic, bulleted lists, and code blocks.
- **Media**: The editor SHALL support picking up to 3 images from the photo library/gallery or capturing directly from the device's camera.
- **Image Cropping**: Selected or captured images SHALL be cropped using `AppImageCropper` prior to attachment. If cropping succeeds, the cropped image SHALL be added to the attachment list. If cropping is cancelled, the image SHALL NOT be attached.
- **Sequential Multi-Crop UX**: When multiple images are selected from the photo gallery, each image SHALL be cropped sequentially. If the user cancels cropping for an image, the system SHALL abort cropping the remaining images in the batch.
- **Processing Feedback**: While an image is being processed or cropped, the system SHALL display an `AppLoadingIndicator` overlay.
- **Inline Embedding**: Any selected or captured images SHALL be uploaded to the doubt image endpoint and embedded inline as `<img src="..." />` tags within the description HTML.
- **Validation**: The validation of the description field SHALL allow submission if either the plain-text representation is not empty or at least one image attachment is selected.
- **Error Display**: The rich-text editor field SHALL support displaying an optional inline error border and error message underneath when validation fails.

#### Scenario: Applying formatting
- **WHEN** the user selects text and taps the "Bold" toolbar action
- **THEN** the selected text SHALL be rendered in bold weight

#### Scenario: Attaching images from gallery with cropping
- **WHEN** the user taps the image toolbar button and selects images
- **THEN** the system SHALL present the cropper for each selected image sequentially
- **AND** the system SHALL add successfully cropped images to the attachment preview list

#### Scenario: Capturing image from camera with cropping
- **WHEN** the user taps the camera toolbar button, captures a photo, and completes cropping
- **THEN** the system SHALL add the cropped photo to the attachment preview list

#### Scenario: Cancelling image crop
- **WHEN** the user picks or captures an image but cancels the crop operation
- **THEN** the system SHALL NOT add the image to the attachment preview list

#### Scenario: Aborting subsequent crops on cancel in batch
- **WHEN** the user selects multiple images from the gallery and cancels cropping on one of the images
- **THEN** the system SHALL abort the remaining crop operations in that batch
- **AND** the system SHALL NOT launch croppers for any remaining images

#### Scenario: Showing loading overlay during crop processing
- **WHEN** an image selection or crop operation is in progress
- **THEN** the system SHALL display an `AppLoadingIndicator` overlay until processing completes or is cancelled

#### Scenario: Submitting with images only
- **WHEN** the user has provided a title, selected a category, and selected at least one image attachment without any text description
- **THEN** tapping submit SHALL pass description validation without showing a description error

### Requirement: Hierarchical Topic Selection
The doubt composition form SHALL allow the student to select a category topic via an inline hierarchical drill-down menu.
- **API Fetching**: The picker SHALL fetch top-level topics from `/api/v2.5/helpdesk/topics/` by passing no `parent_id`. If a topic has `has_children: true`, tapping it SHALL dynamically replace the current list and load its subtopics by querying the topics endpoint with the selected topic's `parent_id`.
- **Navigation**: The picker SHALL provide a clickable breadcrumb navigation (e.g., `Topics > Math`) to allow users to navigate back up the hierarchy.
- **I don't know Fallback**: Every level SHALL include an "I don't know" option. Selecting "I don't know" SHALL finalize the selection using the parent ID of the current level (or null if at the root level).
- **Validation**: Any leaf topic (`has_children: false`) OR the "I don't know" option at any level SHALL be selectable as the final doubt's topic.

#### Scenario: Drilling down to a subtopic
- **GIVEN** the student is viewing the root topics
- **WHEN** they tap a topic that has `has_children: true`
- **THEN** the picker replaces the root chips with the subtopics of the tapped topic
- **AND** a breadcrumb is displayed to allow navigation back to root topics

#### Scenario: Using I don't know fallback
- **GIVEN** the student has drilled down into "Physics"
- **WHEN** they tap the "I don't know" chip
- **THEN** the topic selection is finalized
- **AND** the selected topic ID is set to the ID of "Physics"

