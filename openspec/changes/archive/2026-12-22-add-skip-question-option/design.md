## Context

The app uses the v3 user-answer list and PATCH endpoints, and the v3 offline submission endpoint. Its review UI uses the v2.2.1 review list, which already exposes the flag through the shared v2.2 serializer. The server contract is in `add-mobile-explicit-skip-api`.

`TestDetailScreen` and `TestQuestionCard` serve the main exam player, including its quiz mode. `AssessmentController` and `AssessmentDetailScreen` implement a separate course-linked quiz flow. Both use the exam repository. Offline downloads and answers are managed in the SDK's Drift database.

## Goals / Non-Goals

Use one response state across the two player entry points, attempt hydration, offline sync, and review. Scope is the Flutter workspace.

## Decisions

- Parse the content setting at the lesson DTO boundary and carry it into `ExamDto`, including manual DTO construction and cache round trips. Store it with offline downloads so opening from the Downloads screen also works without a fresh content request.
- Carry an explicit skip flag on the answer and response DTOs. Decode absent or null data as unselected. Include true for skip and false when deliberately clearing a previous skip. Preserve the flag when rebuilding an answer for mark-for-review, queueing, or restoring it from an API response. Keep the synthetic option out of the submitted answer ID list.
- Use the existing choice presentation and localization. Append skip to editable single-select and multiple-select questions. Keep it selectable in the main quiz player's Check flow and follow each assessment's current commit timing and checked-state behavior. Preserve the current response if the learner merely navigates away.
- Route saves through the existing repository paths. Ensure a newer selection wins when it follows an in-flight or queued update and that submit waits for the final response. Count a skip separately from an answered question.
- Add defaults to the Drift migration so older records open with no skip state. Ensure the latest offline edit for a download and question is authoritative and sync sends a single response per question, including when older databases already contain multiple edits.
- Keep the current review route. Read its flag through `ReviewItemDto` and present it in the existing review card without changing the API result or grading.

## Risks / Trade-offs

- A response with an empty answer list can be discarded by normal or section-based hydration. Include the skip flag when deciding whether a server answer should restore local state.
- Rapid skip, clear, and choice edits can leave stale state if saves complete in the wrong order. Exercise the queued update and submission paths with those transitions.
- Existing offline downloads predate cached feature metadata. Use the enabled flag when fresh content is available and a disabled default for older downloads with no setting.
- Both quiz entry points manage checked state. Verify separately that a restored skip is shown and that a failed save does not leave the learner stuck with a falsely committed response.
