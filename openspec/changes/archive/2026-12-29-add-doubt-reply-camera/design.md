# Design: Reuse Ask Doubt Camera Flow in Doubt Reply Composer

## Approach
1. Reuse `imagePickerProvider` and `imageCropperProvider` exported by `ask_doubt_form_screen.dart` inside `_DoubtReplyComposer` (`DoubtDetailScreen`), leaving `AskDoubtFormScreen` untouched.
2. Wire `onCameraPick: _pickFromCamera` on `ForumEditorToolbar` in `_DoubtReplyComposer`, running `ImagePicker.pickImage(source: ImageSource.camera)` followed by `AppImageCropper.crop(context, imagePath: image.path)` (matching `AskDoubtFormScreen._pickFromCamera`).
3. Add an `_isProcessingImage` guard in `_DoubtReplyComposer` and `enabled` on `ForumSendButton` so sending and duplicate picks are disabled while cropping is in progress.
4. Keep `_DoubtReplyComposer`'s existing gallery picker (`_pickAttachments`) behavior unchanged, reading `ref.read(imagePickerProvider)`.
