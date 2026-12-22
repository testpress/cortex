# Tasks

- [x] 1. Update `openspec/specs/lms-study-chapters-list/spec.md` requirements for folder content search.
- [x] 2. Add `String? search` to `RemoteDataSource.getCourseContents`, `HttpDataSource.getCourseContents`, and `MockDataSource.getCourseContents`, and regenerate Mockito mocks in `packages/core`.
- [x] 3. Add `searchCourseContents` / `getSearchLessonsController` to `CourseRepository` and `folderContentSearchProvider` in `packages/courses`.
- [x] 4. Add L10n strings for folder search hint and no-results empty state in `packages/core/lib/l10n/app_en.arb` and regenerate L10n.
- [x] 5. Integrate `AppSearchBar` with 300ms debounce, clear/reset, combined filter, empty/loading states, pull-to-refresh, and scroll pagination in `ChaptersListPage`.
- [x] 6. Add unit, repository/provider, and widget tests covering all search, filter, pagination, and edge-case behaviors.
- [x] 7. Run static analysis (`flutter analyze`) and complete code-review workflow & git diff inspection.
