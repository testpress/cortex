# Delta Spec: lms-study-chapters-list

## ADDED Requirements

### Requirement: Course Folder Content Search
When `showFilters` is enabled on `ChaptersListPage`, the sticky header SHALL include an `AppSearchBar` allowing students to search learning materials (`ChapterContent.title`) within the current folder (and its descendant subfolders) via the backend API.

#### Scenario: Debounced keyword search inside a folder
- **WHEN** the user types a non-empty keyword in the course folder search bar
- **THEN** the system SHALL debounce input for 300ms before querying `GET /api/v3/courses/<id>/contents/` with `chapter`, active `type` (if any), and trimmed `search`
- **AND** the system SHALL display matching learning materials without modifying the local Drift cache

#### Scenario: Combining search with content-type filters and pagination
- **WHEN** the user has both a search keyword and a content-type filter active (e.g., Videos) and scrolls to load more
- **THEN** subsequent pages SHALL preserve both `search` and `type` parameters
- **AND** stale responses from superseded queries or filters SHALL NOT overwrite current results

#### Scenario: Clearing or emptying search query
- **WHEN** the user clears the search bar or enters only whitespace
- **THEN** any pending debounce timer SHALL be cancelled immediately
- **AND** the screen SHALL immediately restore the normal folder or active filter view without firing a search request

#### Scenario: No matching learning materials
- **WHEN** a search query returns zero matching learning materials
- **THEN** the screen SHALL display a dedicated no-results empty state
