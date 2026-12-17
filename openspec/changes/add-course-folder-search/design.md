# Design: Course Folder Content Search

## Backend Contract
- Endpoint: `GET /api/v3/courses/<course_id>/contents/`
- Query parameters: `chapter=<folder_id>`, `type=<api_type>`, `search=<trimmed_keyword>`, `page=<n>` (via `next` URL).
- `search` filters `ChapterContent.title` across the folder and all descendant subfolders (`TreeNodeMultipleChoiceFilter`). Empty/whitespace `search` is ignored. `next` preserves `chapter`, `type`, and `search`.

## Data & State Architecture
1. `RemoteDataSource.getCourseContents` (`HttpDataSource`, `MockDataSource`) accepts optional `String? search` and sends `queryParameters['search'] = search.trim()` on the initial request when non-empty.
2. `CourseRepository.getSearchLessonsController` reuses `LessonPaginationController` (paused-stream pagination pattern) backed by `searchCourseContents` (streaming directly from `_source.getCourseContents` without reading/writing `_db.lessonsTable`), so search works across un-synced pages without corrupting the cached folder items.
3. `FolderContentSearch` (`folderContentSearchProvider(courseId, {chapterId, type, required query})`) wraps `getSearchLessonsController` with `FilteredLessonsState`, giving automatic Riverpod disposal when `(courseId, chapterId, type, query)` changes and preventing stale/out-of-order responses from earlier queries or filters.

## UI (`ChaptersListPage`)
- `AppSearchBar` rendered in the sticky header when `widget.showFilters` is `true`, between `CurriculumHeader` and `ChaptersFilterTabBar`.
- `300ms` `Timer` debounce on `onChanged`.
- Trimming whitespace: if empty/cleared via clear (`X`) button, cancel timer immediately and set `_searchQuery = ''` to restore the normal folder/filter view without extra network calls.
- When `_searchQuery.isNotEmpty`, `showLessons = true` even in non-leaf folders, reading `folderContentSearchProvider` with the active `type` and `_searchQuery`.
- Scroll pagination (`maxScrollExtent - 200`) and pull-to-refresh route to `folderContentSearchProvider.notifier` when `_searchQuery.isNotEmpty`.
- Dedicated no-results empty state when search returns 0 items.
