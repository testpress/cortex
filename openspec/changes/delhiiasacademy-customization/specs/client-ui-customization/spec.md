## ADDED Requirements

### Requirement: Configurable Live Classes and Offline Exams Visibility
The app SHALL allow suppressing Live Classes and Offline Exams via compile-time environment flags.

#### Scenario: Suppress Live Classes
- **WHEN** `SHOW_LIVE_CLASSES_CALENDAR` is false
- **THEN** Live Classes drawer item is hidden from the drawer menu

#### Scenario: Suppress Offline Exams
- **WHEN** `SHOW_OFFLINE_EXAMS` is false
- **THEN** Offline Exams drawer item is hidden from the drawer menu

### Requirement: Configurable Section Titles
The app SHALL support custom titles for dashboard sections.

#### Scenario: Custom What's New Title
- **WHEN** `WHATS_NEW_TITLE` is set to "Posts"
- **THEN** The dashboard lessons carousel header displays "Posts"

#### Scenario: Custom Top Learners Title
- **WHEN** `TOP_LEARNERS_TITLE` is set to "Our Achievers"
- **THEN** The dashboard top learners section and leaderboard header display "Our Achievers"

### Requirement: Configurable Bottom Navigation Sequence and Labels
The app SHALL support custom ordering of bottom navigation tabs and custom tab labels.

#### Scenario: Custom Tab Ordering and Renaming
- **WHEN** `BOTTOM_NAV_TABS` is set to `home,store,study,doubt,profile` and `STUDY_TAB_LABEL` is set to "My Course"
- **THEN** The bottom bar renders the tabs in that order and displays "My Course" for the study tab
