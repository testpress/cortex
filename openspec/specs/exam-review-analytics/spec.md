# exam-review-analytics Specification

## Purpose
TBD - created by archiving change integrate-exam-review-analytics. Update Purpose after archive.
## Requirements
### Requirement: Unified Solutions and Analytics DTOs
The system SHALL define structured and parsing-safe DTO classes for Review Items, Questions, Answers, and Subject Analytics. The `AttemptDto` SHALL include a `timeTaken` field mapped from the `time_taken` field in the attempt API response.

#### Scenario: Parse Review Item DTO
- **WHEN** the API returns a JSON representation of a review item
- **THEN** the system SHALL successfully deserialize it into a `ReviewItemDto` object with correct types and fields

#### Scenario: Parse Subject Analytics DTO
- **WHEN** the API returns a JSON representation of subject stats
- **THEN** the system SHALL successfully deserialize it into a `SubjectAnalyticsDto` object

#### Scenario: Parse `time_taken` from attempt response
- **WHEN** the attempt end API returns a response containing a `time_taken` field
- **THEN** the system SHALL map it to `AttemptDto.timeTaken` as a `String?`
- **AND** if `time_taken` is absent from the response, `AttemptDto.timeTaken` SHALL be `null`

### Requirement: Real Backend Solutions Fetching
The system SHALL query the standard backend solutions endpoint using the modified review URL to fetch actual, complete question reviews.

#### Scenario: Fetch review items successfully
- **WHEN** a user triggers the Solutions Review flow
- **THEN** the system SHALL request the review items from the translated endpoint `/api/v2.2.1/attempts/<attempt_id>/review/`
- **AND** the system SHALL return the full list of `ReviewItemDto`s

### Requirement: Exam Metadata Forwarded to Analytics
The system SHALL carry `ExamDto` through the review route payload so the analytics screen can access exam-level configuration — specifically `duration`, `markPerQuestion`, and `negativeMarks` — without re-fetching.

#### Scenario: ExamDto available in analytics after exam submission
- **WHEN** a user submits an exam and navigates to `ReviewAnalyticsScreen`
- **THEN** the `ReviewRoutePayload` SHALL contain the `ExamDto` that was active during the exam session

#### Scenario: ExamDto absent when accessing analytics from history
- **WHEN** a user accesses `ReviewAnalyticsScreen` from exam history (not immediately post-submission)
- **THEN** `ReviewRoutePayload.exam` SHALL be `null`
- **AND** the analytics screen SHALL handle this gracefully by showing `-` for any metric that requires exam-level configuration

### Requirement: Submitting State Loader
The system SHALL render a full-screen loading screen when the exam attempt state transitions to `ExamAttemptStatus.submitting` to prevent user interaction and show that the test submission is in progress.

#### Scenario: Displaying submitting loader screen
- **WHEN** the exam attempt status is `ExamAttemptStatus.submitting`
- **THEN** the system SHALL render a blocking loading indicator screen with text indicating that the exam is being submitted
- **AND** the loading indicator screen text SHALL be retrieved from localizations (e.g. `l10n.testSubmitting`)
- **AND** the user SHALL NOT be able to interact with the question card, timer, or exit options
- **AND** the loading indicator screen SHALL block system back-navigation (e.g. using `PopScope(canPop: false)`) to prevent premature exit during submission

### Requirement: Unified Review Entry Point
The system SHALL present a single "Review" button in the `TestResultView` upon successful exam submission, replacing the previous separate "Review Answers" and "View Analytics" buttons.

#### Scenario: Navigating to Review Analytics from results screen
- **WHEN** the user submits the exam and the `TestResultView` is shown
- **THEN** the system SHALL display a single primary button labeled "Review"
- **AND** the button SHALL be implemented using the core `AppButton.primary` primitive
- **AND** the button SHALL be wrapped with `AppSemantics.button` for accessibility
- **AND** the button label and accessibility text SHALL be localized using a shared translation key (e.g. `l10n.testReview`)
- **AND** WHEN the user taps the "Review" button
- **THEN** the system SHALL navigate the user to the landing page of the review analytics (`ReviewAnalyticsScreen`)
- **AND** the navigation SHALL resolve the GoRouter path dynamically (e.g. by replacing '/player' with '/review-analytics' on the active route context) to ensure correct routing in both `/exams/` and `/study/` contexts

#### Scenario: Close button accessibility and touch target
- **WHEN** the `TestResultView` is shown
- **THEN** the Close icon button SHALL be wrapped with `AppSemantics.button` using the `l10n.commonCloseButton` translation key
- **AND** the button SHALL have a minimum touch target size of 48dp by wrapping the `LucideIcons.x` icon with padding (e.g., 12dp padding around a 24dp icon)

#### Scenario: Score result localization
- **WHEN** the exam is submitted and a score is available
- **THEN** the score message SHALL be retrieved from localizations using a translation key containing a parameter placeholder (e.g. `l10n.testScoreResult(score)`) to avoid hardcoded English text

### Requirement: Simplified Review Analytics Landing Page
The system SHALL display only the general performance overview metrics cards and the "Explore More Details" navigation options card on the main `ReviewAnalyticsScreen`.

#### Scenario: Displaying simplified landing page
- **WHEN** the user navigates to the `ReviewAnalyticsScreen`
- **THEN** the system SHALL display the `MetricsGrid` containing total score, attempted questions, percentile, accuracy, and time taken
- **AND** the system SHALL display the `ExploreDetailsCard` containing options for further analytics and reviews
- **AND** the system SHALL NOT render the overall performance bar chart (`OverallPerformanceCard`), subject-wise donut charts (`SectionDonutList`), or subject tabular report (`SectionTable`) directly on this page
- **AND** the section header "Performance Overview" SHALL be retrieved from localizations using a translation key (e.g. `l10n.reviewPerformanceOverviewTitle`) instead of hardcoded text
- **AND** all user-visible labels, headers, and descriptions inside `ExploreDetailsCard` (including the section header "Explore More Details", and descriptions/titles for both "Subject-wise Performance" and "Exam Review") SHALL be retrieved from localizations (e.g. using `l10n.reviewExploreDetailsTitle`, `l10n.reviewSubjectPerformanceTileDesc`, `l10n.reviewExamReviewTitle`, and `l10n.reviewExamReviewDesc`) to avoid hardcoded English text

### Requirement: Subject-wise Performance Detail Screen
The system SHALL show a dedicated sub-screen/page containing the detailed graphs, performance bar, and tabular subject reports when the user requests "Subject-wise Performance".

#### Scenario: Navigating to Subject-wise Performance details
- **WHEN** the user selects the "Subject-wise Performance" option in the `ExploreDetailsCard`
- **THEN** the system SHALL navigate the user to a dedicated details view containing:
  - The overall performance bar chart (`OverallPerformanceCard`)
  - The subject-wise donut charts/rings (`SectionDonutList` / `HeroDonutCard`) with the corresponding `DonutLegend`
  - The subject-wise tabular report (`SectionTable`)

#### Scenario: Localization and layout constraints
- **WHEN** the `ReviewSubjectPerformanceScreen` is rendered
- **THEN** all user-visible text (header title, card labels, descriptions, and error states) SHALL be retrieved from localizations (e.g. using `l10n.reviewSubjectPerformanceTitle`, `l10n.labelOverallPerformance`, `l10n.labelSectionPerformance`, `l10n.reviewSubjectPerformanceDesc`, `l10n.reviewSubjectAnalyticsError`)
- **AND** the layout padding/margin SHALL use design spacing context tokens (e.g. `design.spacing.md`) instead of hardcoded raw dimensions
- **AND** the navigation actions (such as `onExamReviewTap`) SHALL resolve GoRouter paths dynamically using the active route context rather than hardcoding static paths

### Requirement: Header — Replace "Back" text with the screen title

The header SHALL replace the "Back" text and chevron with the inline screen title and standard arrow, removing the large title below.

#### Scenario: Viewing the header
- Given the user is on a review analytics screen
- When they look at the top app bar
- Then they SHALL see a standard back arrow
- And they SHALL see the screen title inline next to the arrow
- And the large screen title below the app bar SHALL be removed

---

### Requirement: "Performance Overview" title — Reduce size

The "Performance Overview" heading SHALL be sized appropriately as a standard section heading.

#### Scenario: Viewing the Performance Overview section
- Given the user is on the Review Analytics landing screen
- When they view the Performance Overview section
- Then the heading SHALL be visually smaller than the header title

---

### Requirement: "Explore More Details" — Break out of the box

The "Explore More Details" section SHALL display its label as a standalone heading outside of any box, and its items SHALL be rendered as independent cards.

#### Scenario: Viewing the Explore More Details section
- Given the user is on the Review Analytics landing screen
- When they scroll to the Explore More Details section
- Then the section label SHALL be displayed outside and above the cards
- And the two action items SHALL be rendered as separate, independent cards

---

### Requirement: Subject-wise Performance — Reduce section title sizes

The "Overall Performance" and "Section Performance" headings SHALL be sized consistently with standard app section headings.

#### Scenario: Viewing Subject-wise Performance
- Given the user is on the Subject-wise Performance screen
- When they view the Overall or Section performance areas
- Then the section headings SHALL use a standard smaller heading size

---

### Requirement: Subject-wise Performance — Center the donut chart(s)

The section donut charts SHALL be dynamically centered if they fit on screen, or left-aligned if they overflow.

#### Scenario: Viewing section donut charts
- Given the user is viewing the Section Performance list
- When all donut cards fit within the screen width
- Then the list of cards SHALL be centered horizontally
- When the donut cards exceed the screen width
- Then the list SHALL be horizontally scrollable and left-aligned

### Requirement: Time Analytics visibility
The exam review SHALL offer Time Analytics only when the attempt is completed, an attempt identifier is available, and the exam explicitly enables analytics.

#### Scenario: Analytics is enabled for a completed attempt
- **WHEN** the learner opens the review of a completed attempt with an identifier and `show_analytics` is `true`
- **THEN** the review SHALL offer the Time Analytics action

#### Scenario: The attempt is ineligible
- **WHEN** the attempt is incomplete, its identifier is missing, or `show_analytics` is false or absent
- **THEN** the review SHALL omit the Time Analytics action
- **AND** opening the time report directly SHALL show an unavailable state without fetching the report

#### Scenario: Restore a report from its URL
- **WHEN** the report route is restored with a content identifier and attempt identifier but its navigation payload is absent
- **THEN** the report SHALL check the exam's current analytics setting and look for the completed attempt in that content's learner history before fetching timing results
- **AND** it SHALL show the unavailable state if eligibility cannot be confirmed

### Requirement: Per-question Time Analytics
The report SHALL display all questions returned by the attempt review in review order. Each question SHALL show the learner's time, average time, best time, and the percentage who answered correctly when available. The report SHALL display a placeholder for unavailable values and preserve recorded zeroes.

#### Scenario: Open the report
- **WHEN** the learner opens Time Analytics
- **THEN** the report SHALL load the attempt's review questions and show the timing summaries with details initially collapsed
- **AND** the report header SHALL be titled **Time Analytics**
- **AND** it SHALL highlight Correct and Incorrect results and leave unanswered questions without a status badge
- **AND** durations of at least one minute SHALL display as minutes and seconds

#### Scenario: The report is loading
- **WHEN** the report is waiting for its initial review data
- **THEN** the report SHALL show placeholders that resemble collapsed question cards
- **AND** assistive technology SHALL announce loading without exposing the placeholder cards

#### Scenario: Expand the question details
- **WHEN** the learner expands a question
- **THEN** the report SHALL show the question, available answers, and any explanation from the loaded review data
- **AND** it SHALL mark correct answers with a tick and any incorrect selection with an X
- **AND** it SHALL close any other expanded question

### Requirement: Accessible Time Analytics navigation
The report SHALL expose the total question count to assistive technology and group each question's summary and details under its question label.

#### Scenario: Navigate the report with a screen reader
- **WHEN** the report displays review questions
- **THEN** the list SHALL have an accessible name and item count
- **AND** each question SHALL have a labeled semantic group and an operable control that exposes its expanded or collapsed state

