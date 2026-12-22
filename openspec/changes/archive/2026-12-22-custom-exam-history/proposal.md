## Why

Learners currently lack visibility into their custom exam attempts within a course. Introducing Custom Exam History gives learners a structured timeline to view past and ongoing custom exams, monitor performance metrics (accuracy, score, correct answers), resume in-progress attempts, review completed exams, retake previous configurations, and organize attempts with custom names.

## What Changes

- Add a new Custom Exam History screen for courses displaying grouped custom exam attempts ("In progress", "This week", "Earlier in <Month>", etc.).
- Display running attempts with remaining time, start timestamp, and a "Resume" action.
- Display completed attempts with accuracy percentage, correct/total question count, completion date, and a tap action to open exam review.
- Add an options bottom sheet for attempts offering context-appropriate actions (Resume or Review, Retake, Rename).
- Add Retake confirmation dialog to initiate a new custom exam attempt with the same questionnaire configuration.
- Add Rename dialog with validation to customize the exam title.
- Support empty state ("No custom exams yet" with "Create custom exam" button), error state ("Couldn't load your attempts" with "Retry" button), and skeleton loading state.
- Integrate with API endpoint `GET /api/v3/courses/<course_id>/custom-test/` and `PATCH /api/v3/courses/<course_id>/custom-test/<id>/` for attempt history retrieval and renaming.
- Add navigation entry point to Custom Exam History from the custom exam builder or course workflow.

## Capabilities

### New Capabilities
- `custom-exam-history`: Lists course custom test attempts categorized by time/status, supports resume, review, retake, rename, and provides full loading/empty/error states.

### Modified Capabilities
- `custom-exam`: Expose an entry point / action button to navigate to the custom exam history screen from the custom exam workflow.

## Impact

- `packages/exams`: New history screen, provider, widgets, models, and repository methods for fetching custom test history and performing attempt actions.
- `packages/core`: Routing configuration or design token compliance for custom exam history.
- API: Consumes `GET /api/v3/courses/<course_id>/custom-test/` and `PATCH /api/v3/courses/<course_id>/custom-test/<id>/`.
