## 1. Doubt Reply Camera Wiring (`packages/discussions`)

- [x] 1.1 Add `enabled` flag to `ForumSendButton` in `forum_composer.dart`.
- [x] 1.2 Wire `onCameraPick` in `DoubtDetailScreen`'s `_DoubtReplyComposer` reusing `imagePickerProvider` and `imageCropperProvider` from `ask_doubt_form_screen.dart` (with `_isProcessingImage` guard).

## 2. Tests & Verification

- [x] 2.1 Add widget tests for reply camera capture, cancel, and send-button disable state in `packages/discussions/test/screens/doubt_detail_screen_test.dart`.
- [x] 2.2 Run `dart format`, `flutter analyze`, and `flutter test` on `packages/discussions`.
