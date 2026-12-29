# Change: Reuse Ask Doubt Camera Flow in Doubt Reply Composer

## Why
`AskDoubtFormScreen` already provides the camera capture button and crop-and-attach flow (`ImagePicker(source: ImageSource.camera)` + `AppImageCropper` + 3-attachment cap), while `DoubtDetailScreen`'s reply composer (`_DoubtReplyComposer`) only passes `onImagePick` to `ForumEditorToolbar` so no camera icon appears when replying to a doubt.

## What Changes
- Wire `onCameraPick` in `_DoubtReplyComposer` (`DoubtDetailScreen`) reusing `imagePickerProvider` and `imageCropperProvider` from `ask_doubt_form_screen.dart` so the existing camera icon appears in `ForumEditorToolbar` and attaches cropped camera photos up to the 3-image limit.
- Disable `ForumSendButton` while camera/crop processing runs in `_DoubtReplyComposer`.
- Leave `AskDoubtFormScreen` untouched.
- Update OpenSpec specs and add widget tests in `doubt_detail_screen_test.dart` covering reply camera capture, cancel, and processing-guard behavior.

## Impact
- Affected packages: `packages/discussions` only (`packages/core` and `app/` remain unchanged).
- Affected specs: `doubt-reply-interaction`.
