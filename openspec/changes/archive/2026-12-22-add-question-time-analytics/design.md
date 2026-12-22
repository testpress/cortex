## Context

The exam review route already receives the completed attempt and any available exam metadata. Course content detail returns the exam's analytics setting, and the existing paginated review endpoint supplies question content and timing metrics.

## Goals / Non-Goals

**Goals**

- Keep the report conditional on the existing exam setting and attempt state.
- Make timing summaries scannable and question details accessible on demand.
- Keep the report data and UI in the SDK packages.

**Non-Goals**

- Backend API changes or recalculation of question statistics.

## Decisions

- Read `exam.show_analytics` from `GET /api/v2.4/contents/{contentId}/` into `ExamDto`. Both the action and the report require an explicitly enabled exam and a completed attempt with an identifier.
- Keep the attempt identifier in the report URL. With no navigation payload, the generated Riverpod provider reads lesson detail and checks the content's learner attempt history before fetching timing data. Ordinary navigation uses the exam and completed attempt from the existing review payload.
- Load the complete review using `GET /api/v2.2.1/attempts/{attemptId}/review/` when the learner opens Time Analytics. Reuse the loaded review items for expansion.
- Render only the open question's rich content through the native HTML renderer. Use shared design tokens for the timing panel, result markers, and explanation callout.
- Use Skeletonizer with collapsed question cards for initial loading. Exclude placeholder controls from focus and semantics, announce loading, and use a static effect when reduced motion is enabled.
- Wrap the populated question list in `AppSemantics.scrollableList` and each card in `AppSemantics.container`, labeled with its question number. Preserve the toggle's expanded state and action in the semantics tree.

## Risks / Trade-offs

- Older or custom exam review payloads can lack exam metadata. The report stays hidden until availability is explicit.
- Benchmark times and percentages can be absent for some questions. The report displays a placeholder and keeps actual zeroes visible.
