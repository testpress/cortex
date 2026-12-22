# Proposal: Add Course Folder Search Bar

## Summary
Add a search bar inside course folders (`ChaptersListPage`) so students can search learning materials (`ChapterContent.title`) by keyword while matching the web search experience and consuming the backend `search` query parameter on `GET /api/v3/courses/<pk>/contents/`.

## Motivation
Currently, students inside a course folder on `cortex` can only browse subfolders or filter by content type (`ChaptersFilterTabBar`). Web already provides a debounced (`300ms`) search bar inside the course curriculum that searches learning materials by title and combines with content-type filters. Adding this to `cortex` brings parity with web and unblocks Brilliant Pala students searching large course folders.

## Scope
- **In Scope:**
  - Pass `search` query parameter in `RemoteDataSource.getCourseContents` / `HttpDataSource.getCourseContents` / `MockDataSource.getCourseContents` to `GET /api/v3/courses/<pk>/contents/`.
  - Server-backed folder content search in `CourseRepository` / `folderContentSearchProvider` (without relying on incomplete local Drift cache or wiping cached folder items).
  - `AppSearchBar` in `ChaptersListPage` sticky header (when `showFilters` is true), `300ms` debounce, whitespace trimming, immediate restore on clear/empty, combined content-type filter + search across all pages, stale-response guarding, loading state, no-results empty state, pull-to-refresh, and scroll pagination (`maxScrollExtent - 200`).
- **Out of Scope:**
  - Searching chapter/subfolder names (`Chapter.name`), matching web `SearchContentsPartialView` behavior.
  - Adding search to `ExamsRoutes` (`showFilters: false`).
