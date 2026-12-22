## 1. Connect the API and attempt state

- [x] 1.1 Parse `enable_explicit_skip_option` from content details and preserve it across exam DTO copies, cache round trips, and course-linked player entry points.
- [x] 1.2 Parse `explicitly_skipped` from online answer and review responses. Restore skip-only answers when resuming and switching sections.
- [x] 1.3 Send explicit skip and clear transitions through the existing normal and quiz PATCH paths. Preserve mark-for-review and verify that queued updates keep the latest response.

## 2. Persist downloaded exam state

- [x] 2.1 Add Drift fields for downloaded exam eligibility and offline skip state. Regenerate Drift code and verify an upgrade from the previous schema.
- [x] 2.2 Restore the setting and saved choice when opening offline exams. Send one current `offline_answers` item per question, including skip-only items, and preserve it across a sync retry.

## 3. Integrate the mobile interface

- [x] 3.1 Add the localized and accessible **Skip This Question** choice to eligible questions in the exam player and course-linked assessment quiz. Implement selection, clearing, and checked feedback in the existing flows.
- [x] 3.2 Show the saved skip in post-exam review using the existing review route. Preserve result, marks, and filter behavior.

## 4. Verify the app flow

- [x] 4.1 Run targeted SDK and exam tests for setting defaults, online PATCH payloads, resumed skip-only answers, Drift upgrades, offline edits and sync payloads, and review decoding.
- [x] 4.2 Run an on-device smoke test against a configured institute. Verify normal and quiz attempts, resume, review, and the offline Downloads-to-sync flow.