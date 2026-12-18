## MODIFIED Requirements

### Requirement: Home Screen Lesson Thumbnail Row Layout
The system SHALL display 3 lesson thumbnail tiles per row across the `Resume Learning`, `What's New`, and `Recently Completed` sections on the Home screen.

#### Scenario: Three tiles per row with symmetric horizontal insets
- **WHEN** `LessonCardsSectionWidget` renders `Resume Learning`, `What's New`, or `Recently Completed` with 3 or more items
- **THEN** 3 tiles MUST fit within the available row width with symmetric leading and trailing horizontal padding (`design.spacing.lg`) and uniform inter-tile spacing (`design.spacing.sm`)
- **AND** additional items beyond 3 MUST remain horizontally scrollable.

#### Scenario: Consistent card geometry and height parity
- **WHEN** cards in a row have varying title lengths (single-line vs. multi-line), optional chapter subtitles, or missing thumbnails
- **THEN** all cards in that row MUST render with identical width, identical height, identical internal padding, and a `16:9` thumbnail aspect ratio.

#### Scenario: Overflow-safe typography and badges under compact widths and text scaling
- **WHEN** the section is rendered on compact viewports (e.g., 320px width) or with elevated system text scaling
- **THEN** lesson titles MUST clamp to at most 2 lines with ellipsis, chapter subtitles and duration captions MUST clamp to 1 line with ellipsis, overlay badges MUST not overflow thumbnail bounds, and card content MUST NOT cause bottom overflow errors.

#### Scenario: Partial rows, empty sections, and skeleton parity
- **WHEN** a section has 0 items and is not loading
- **THEN** the section MUST collapse to `SizedBox.shrink()`
- **WHEN** a section has 1 or 2 items
- **THEN** it MUST render those items at the same 3-column tile width without stretching
- **WHEN** a section is in its initial skeleton loading state
- **THEN** it MUST render 3 skeleton tiles matching the exact width and height of loaded tiles.
