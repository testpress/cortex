## 1. UI Structure & Approved Design (Commit 1)

- [x] 1.1 Map design tokens and build `CustomExamHistoryScreen` layout using Core UI primitives and mock data
- [x] 1.2 Build running and completed attempt cards with stats, duration, and status indicators
- [x] 1.3 Build options bottom sheet, retake confirmation dialog, and rename dialog
- [x] 1.4 Build loading skeleton, empty state, and error state matching the HTML prototype
- [x] 1.5 Connect entry navigation and verify UI compliance across light and dark modes

## 2. API Integration & Real Data (Commit 2)

- [x] 2.1 Define custom exam attempt DTOs and models for `GET /api/v3/courses/<course_id>/custom-test/`
- [x] 2.2 Add custom test history and attempt action methods to `CustomExamRepository` and `DataSource`
- [x] 2.3 Implement Riverpod provider for custom exam history state management and actions
- [x] 2.4 Wire `CustomExamHistoryScreen` to real provider data, actions, and navigation
- [x] 2.5 Wire `PATCH /api/v3/courses/<course_id>/custom-test/<id>/` rename API persistence, error feedback, and unit/widget tests

## 3. Verification & Testing

- [x] 3.1 Add unit tests for custom exam history models, accuracy calculations, and grouping logic
- [x] 3.2 Add widget tests for `CustomExamHistoryScreen` covering content, empty, error, and action sheet states
- [x] 3.3 Run static analysis and automated tests to verify zero regressions
