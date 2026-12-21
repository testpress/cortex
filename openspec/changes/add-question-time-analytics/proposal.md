## Why

Learners reviewing a completed exam need to see which questions took the most time and compare their pacing with the average and best times. Cortex should offer this report when analytics is enabled for the exam.

## What Changes

- Add a Time Analytics action to eligible completed exam reviews.
- Show the learner's time, average time, best time, and percentage correct for each question.
- Let learners expand a question to see the question, answers, and explanation.
- Announce the question count and group each question's timing and review details for screen readers.

## Capabilities

### New Capabilities

### Modified Capabilities

- `exam-review-analytics` gains the gated, accessible per-question timing report.

## Impact

Core exam and review models, the exams review screens, and the Study and Exams routes. The report uses the existing content detail and attempt review APIs.
