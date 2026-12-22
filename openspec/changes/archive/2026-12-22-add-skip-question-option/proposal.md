## Why

Learners need a way to deliberately skip a question when their exam offers that choice. The existing answer APIs can now distinguish that choice from leaving a question unanswered.

## What Changes

- Read `enable_explicit_skip_option` from content details and carry it into the exam player and downloaded exam metadata.
- Show a localized **Skip This Question** choice for eligible multiple-choice questions in normal and quiz attempts.
- Save the selection through the existing answer and offline sync flows. Restore it when resuming an attempt and show it in post-exam review.

## Capabilities

### New Capabilities

- `exam-explicit-skip` covers the mobile question choice, persistence, and review display.

### Modified Capabilities

## Impact

The integration affects SDK DTOs, local storage, the exam player, the course-linked quiz flow, and the review UI. The API contract is already available and the app can use its current review route.
