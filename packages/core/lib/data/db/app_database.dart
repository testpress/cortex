import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/courses_table.dart';
import 'tables/chapters_table.dart';
import 'tables/lessons_table.dart';
import 'tables/live_classes_table.dart';
import 'tables/forum_threads_table.dart';
import 'tables/user_progress_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/users_table.dart';
import 'tables/downloads_table.dart';
import 'tables/doubts_table.dart';
import 'tables/bookmarks_table.dart';
import 'tables/posts_table.dart';
import 'tables/offline_exam_tables.dart';
import 'package:core/data/data.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    CoursesTable,
    ChaptersTable,
    LessonsTable,
    LiveClassesTable,
    ForumThreadsTable,
    ForumCommentsTable,
    UserProgressTable,
    AppSettingsTable,
    UsersTable,
    DashboardBannersTable,
    WeeklyLeaderboardTable,
    MonthlyLeaderboardTable,
    AllTimeLeaderboardTable,
    DashboardContentsTable,
    DashboardProductsTable,
    DownloadsTable,
    DoubtsTable,
    DoubtRepliesTable,
    DoubtTopicsTable,
    BookmarkFoldersTable,
    BookmarkItemsTable,
    PostCategoriesTable,
    PostsTable,
    SubjectAnalyticsTable,
    OfflineExamDownloadsTable,
    OfflineExamAnswersTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      // Fetch all existing tables from sqlite_master
      final existingTables = await customSelect(
        "SELECT name FROM sqlite_master WHERE type='table'",
      ).get().then((rows) => rows.map((r) => r.read<String>('name')).toSet());

      // Safe minimum: create any tables that don't exist yet without dropping existing ones.
      for (final table in allTables) {
        if (!existingTables.contains(table.actualTableName)) {
          await m.createTable(table);
        }
      }

      if (from < 2) {
        await m.addColumn(coursesTable, coursesTable.externalContentLink);
        await m.addColumn(coursesTable, coursesTable.externalLinkLabel);
      }

      if (from < 5) {
        if (existingTables.contains(
          offlineExamDownloadsTable.actualTableName,
        )) {
          await m.addColumn(
            offlineExamDownloadsTable,
            offlineExamDownloadsTable.enableExplicitSkipOption,
          );
        }
        if (existingTables.contains(offlineExamAnswersTable.actualTableName)) {
          await m.addColumn(
            offlineExamAnswersTable,
            offlineExamAnswersTable.explicitlySkipped,
          );
          await customStatement(
            'DELETE FROM offline_exam_answers_table '
            'WHERE id NOT IN ('
            'SELECT MAX(id) FROM offline_exam_answers_table '
            'GROUP BY download_id, question_id'
            ')',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS '
            'idx_offline_exam_answers_download_question '
            'ON offline_exam_answers_table (download_id, question_id)',
          );
        }
      }

      if (from < 4 &&
          existingTables.contains(dashboardProductsTable.actualTableName)) {
        await m.addColumn(
          dashboardProductsTable,
          dashboardProductsTable.appleIapEnabled,
        );
        await m.addColumn(
          dashboardProductsTable,
          dashboardProductsTable.appleProductId,
        );
        await m.addColumn(
          dashboardProductsTable,
          dashboardProductsTable.appleFormattedPrice,
        );
      }
    },
  );

  // ── User Profiling ───────────────────────────────────────────────────────

  /// Fetch a user from the local cache.
  Future<UsersTableData?> getUserById(String id) =>
      (select(usersTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watch a user's metadata for live updates.
  Stream<UsersTableData?> watchUserById(String id) =>
      (select(usersTable)..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Insert or replace user metadata.
  Future<void> upsertUser(UsersTableCompanion companion) =>
      into(usersTable).insertOnConflictUpdate(companion);

  /// Wipe all data from all local tables.
  /// Typically used during logout for a clean factory-reset state.
  Future<void> purgeAllData() {
    return transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }

  // ── App Settings ─────────────────────────────────────────────────────────

  /// Fetch the singleton settings row.
  Future<AppSettingsTableData> getAppSettings() async {
    return transaction(() async {
      await into(appSettingsTable).insert(
        const AppSettingsTableCompanion(id: Value(1)),
        mode: InsertMode.insertOrIgnore,
      );
      return await select(appSettingsTable).getSingle();
    });
  }

  /// Watch settings for live updates.
  Stream<AppSettingsTableData> watchAppSettings() {
    return select(appSettingsTable).watchSingleOrNull().map((entry) {
      if (entry == null) {
        // Initial insert happens out-of-band to establish the row.
        // Returning a default until the watchdog picks up the new row.
        return const AppSettingsTableData(
          id: 1,
          appearanceMode: AppSettingsDefaults.appearanceMode,
          videoQuality: AppSettingsDefaults.videoQuality,
          autoPlayNext: AppSettingsDefaults.autoPlayNext,
          textSize: AppSettingsDefaults.textSize,
          highContrast: AppSettingsDefaults.highContrast,
          appLanguage: AppSettingsDefaults.appLanguage,
          rememberPlaybackSpeed: AppSettingsDefaults.rememberPlaybackSpeed,
        );
      }
      return entry;
    });
  }

  /// Update app settings.
  Future<void> updateSettings(AppSettingsTableCompanion companion) async {
    // Ensure the singleton row exists before applying a partial update,
    // otherwise an UPDATE would affect zero rows.
    await into(appSettingsTable).insert(
      const AppSettingsTableCompanion(id: Value(1)),
      mode: InsertMode.insertOrIgnore,
    );
    return (update(
      appSettingsTable,
    )..where((t) => t.id.equals(1))).write(companion).then((_) {});
  }

  /// Toggle whether the last-used playback speed is remembered globally.
  Future<void> setRememberPlaybackSpeed(bool enabled) {
    return updateSettings(
      AppSettingsTableCompanion(rememberPlaybackSpeed: Value(enabled)),
    );
  }

  /// Persist the last-used global playback speed (only while the toggle is on).
  Future<void> setGlobalPlaybackSpeed(double speed) {
    return updateSettings(
      AppSettingsTableCompanion(globalPlaybackSpeed: Value(speed)),
    );
  }

  /// Marks an attempt ID as quiz-mode in the DB.
  Future<void> setQuizModeAttempt(String attemptId) async {
    final settings = await getAppSettings();
    final existing = settings.quizModeAttemptsJson;
    final Map<String, dynamic> map = existing != null
        ? Map<String, dynamic>.from(jsonDecode(existing) as Map)
        : {};
    map[attemptId] = true;
    await (update(appSettingsTable)..where((t) => t.id.equals(1))).write(
      AppSettingsTableCompanion(quizModeAttemptsJson: Value(jsonEncode(map))),
    );
  }

  /// Returns true if an attempt was originally started in quiz mode.
  Future<bool> isQuizModeAttempt(String attemptId) async {
    final settings = await getAppSettings();
    final existing = settings.quizModeAttemptsJson;
    if (existing == null) return false;
    final map = jsonDecode(existing) as Map;
    return map[attemptId] == true;
  }

  // ── Courses ──────────────────────────────────────────────────────────────

  /// Watch all courses as a live stream.
  Stream<List<CoursesTableData>> watchAllCourses() => (select(
    coursesTable,
  )..orderBy([(t) => OrderingTerm.asc(t.orderIndex)])).watch();

  /// Insert or replace a list of courses.
  Future<void> upsertCourses(List<CoursesTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(coursesTable, rows));

  // ── Chapters ─────────────────────────────────────────────────────────────

  /// Watch chapters for a given course, ordered by index.
  Stream<List<ChaptersTableData>> watchChaptersForCourse(String courseId) =>
      (select(chaptersTable)
            ..where((t) => t.courseId.equals(courseId))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .watch();

  Future<void> upsertChapters(List<ChaptersTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(chaptersTable, rows));

  // ── Lessons ───────────────────────────────────────────────────────────────

  /// Watch all lessons in the database.
  /// Used for mapping the overall course structure.
  Stream<List<LessonsTableData>> watchAllLessons() => (select(
    lessonsTable,
  )..orderBy([(t) => OrderingTerm.asc(t.orderIndex)])).watch();

  /// Watch all lessons for a specific course.
  Stream<List<LessonsTableData>> watchLessonsForCourse(String courseId) {
    return (select(
      lessonsTable,
    )..where((t) => t.courseId.equals(courseId))).watch();
  }

  /// Watch lessons for a given chapter, ordered by index.
  Stream<List<LessonsTableData>> watchLessonsForChapter(String chapterId) =>
      (select(lessonsTable)
            ..where((t) => t.chapterId.equals(chapterId))
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .watch();

  /// Fetch a single lesson by its primary ID.
  Future<LessonsTableData?> getLessonById(String id) =>
      (select(lessonsTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Watch a single lesson's data.
  Stream<LessonsTableData?> watchLesson(String id) =>
      (select(lessonsTable)..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Toggles the bookmark status of a lesson.
  Future<void> toggleLessonBookmark(String id) async {
    final lesson = await getLessonById(id);
    if (lesson == null) return;
    final isCurrentlyBookmarked = lesson.bookmarkId != null;
    await (update(lessonsTable)..where((t) => t.id.equals(id))).write(
      LessonsTableCompanion(
        bookmarkId: Value(
          isCurrentlyBookmarked ? null : 1,
        ), // Local toggle / dummy ID
      ),
    );
  }

  /// Updates the progress status of a lesson and keeps the parent course's
  /// [CoursesTable.completedLessons] and [CoursesTable.progress] in sync.
  Future<void> updateLessonProgress(
    String id,
    LessonProgressStatus status,
  ) async {
    await transaction(() async {
      final lesson = await getLessonById(id);
      if (lesson == null) return;

      final wasCompleted =
          lesson.progressStatus == LessonProgressStatus.completed.name;
      final isNowCompleted = status == LessonProgressStatus.completed;
      final delta = (isNowCompleted ? 1 : 0) - (wasCompleted ? 1 : 0);

      await (update(lessonsTable)..where((t) => t.id.equals(id))).write(
        LessonsTableCompanion(
          progressStatus: Value(status.name),
          hasAttempts: isNowCompleted
              ? const Value(true)
              : const Value.absent(),
        ),
      );

      if (delta == 0) return;

      final courseId = await _resolveCourseIdForLesson(lesson);
      if (courseId == null) return;

      await _applyCourseProgressDelta(courseId, delta);
    });
  }

  Future<String?> _resolveCourseIdForLesson(LessonsTableData lesson) async {
    final directCourseId = lesson.courseId;
    if (directCourseId != null && directCourseId.isNotEmpty) {
      return directCourseId;
    }

    final chapter = await (select(
      chaptersTable,
    )..where((t) => t.id.equals(lesson.chapterId))).getSingleOrNull();
    final chapterCourseId = chapter?.courseId;
    if (chapterCourseId == null || chapterCourseId.isEmpty) return null;
    return chapterCourseId;
  }

  Future<void> _applyCourseProgressDelta(String courseId, int delta) async {
    final course = await (select(
      coursesTable,
    )..where((t) => t.id.equals(courseId))).getSingleOrNull();
    if (course == null) return;

    // Chapters/lessons are lazily cached per-folder, so lessonsTable may be
    // partial. We adjust the server-seeded completedLessons/totalContents
    // counters by delta rather than recounting local lesson rows.
    final rawCompleted = course.completedLessons + delta;
    final updatedCompleted = course.totalContents > 0
        ? rawCompleted.clamp(0, course.totalContents)
        : (rawCompleted < 0 ? 0 : rawCompleted);

    // CourseDto.progress and /api/v3/courses/ (course_completion_percentage)
    // use a 0.0–100.0 percentage scale.
    final updatedProgress = course.totalContents > 0
        ? (updatedCompleted / course.totalContents) * 100.0
        : course.progress;

    await (update(coursesTable)..where((t) => t.id.equals(courseId))).write(
      CoursesTableCompanion(
        completedLessons: Value(updatedCompleted),
        progress: Value(updatedProgress),
      ),
    );
  }

  Future<void> upsertLessons(List<LessonsTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(lessonsTable, rows));

  /// Deletes all lessons for a specific chapter.
  /// Useful during synchronization to clear out old or incorrectly associated data.
  Future<void> deleteLessonsForChapter(String chapterId) =>
      (delete(lessonsTable)..where((t) => t.chapterId.equals(chapterId))).go();

  /// Deletes lessons by their IDs.
  /// Useful for pruning orphaned records.
  Future<void> deleteLessonsByIds(Iterable<String> ids) =>
      (delete(lessonsTable)..where((t) => t.id.isIn(ids))).go();

  /// Watch just the exam metadata JSON for a lesson by its slug.
  Stream<String?> watchLessonExamMetadataBySlug(String slug) {
    return (select(lessonsTable)..where((t) => t.slug.equals(slug)))
        .watchSingleOrNull()
        .map((row) => row?.examMetadataJson);
  }

  /// Update the exam metadata JSON for a lesson by its slug.
  Future<void> updateLessonExamMetadata(String slug, String json) async {
    await (update(lessonsTable)..where((t) => t.slug.equals(slug))).write(
      LessonsTableCompanion(examMetadataJson: Value(json)),
    );
  }

  // ── Live Classes ──────────────────────────────────────────────────────────

  Stream<List<LiveClassesTableData>> watchAllLiveClasses() =>
      select(liveClassesTable).watch();

  Future<void> upsertLiveClasses(List<LiveClassesTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(liveClassesTable, rows));

  // ── Forum Threads ─────────────────────────────────────────────────────────

  Stream<List<ForumThreadsTableData>> watchAllThreads() =>
      select(forumThreadsTable).watch();

  Stream<ForumThreadsTableData?> watchThreadBySlug(String slug) => (select(
    forumThreadsTable,
  )..where((t) => t.id.equals(slug))).watchSingleOrNull();

  Stream<List<ForumThreadsTableData>> watchThreadsForCourse(String courseId) =>
      (select(
        forumThreadsTable,
      )..where((t) => t.courseId.equals(courseId))).watch();

  Stream<ForumThreadsTableData?> watchThreadById(String threadId) => (select(
    forumThreadsTable,
  )..where((t) => t.id.equals(threadId))).watchSingleOrNull();

  Future<void> upsertForumThreads(List<ForumThreadsTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(forumThreadsTable, rows));

  // ── Forum Comments ─────────────────────────────────────────────────────────

  Stream<List<ForumCommentsTableData>> watchCommentsForThread(int threadId) =>
      (select(forumCommentsTable)
            ..where((t) => t.threadId.equals(threadId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<void> upsertForumComments(List<ForumCommentsTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(forumCommentsTable, rows));

  // ── User Progress ─────────────────────────────────────────────────────────

  Stream<List<UserProgressTableData>> watchProgressForUser(String userId) =>
      (select(
        userProgressTable,
      )..where((t) => t.userId.equals(userId))).watch();

  Future<void> upsertProgress(List<UserProgressTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(userProgressTable, rows));

  // ── Dashboard Banners ─────────────────────────────────────────────────────

  Stream<List<DashboardBannersTableData>> watchDashboardBanners() =>
      select(dashboardBannersTable).watch();

  Future<void> upsertDashboardBanners(
    List<DashboardBannersTableCompanion> rows,
  ) => batch((b) => b.insertAllOnConflictUpdate(dashboardBannersTable, rows));

  // ── Leaderboard Cache ─────────────────────────────────────────────────────

  Stream<List<WeeklyLeaderboardData>> watchWeeklyLeaderboard({int? limit}) {
    final query = select(weeklyLeaderboardTable)
      ..orderBy([(t) => OrderingTerm.asc(t.rank)]);
    if (limit != null) {
      query.limit(limit);
    }
    return query.watch();
  }

  Stream<List<MonthlyLeaderboardData>> watchMonthlyLeaderboard({int? limit}) {
    final query = select(monthlyLeaderboardTable)
      ..orderBy([(t) => OrderingTerm.asc(t.rank)]);
    if (limit != null) {
      query.limit(limit);
    }
    return query.watch();
  }

  Stream<List<AllTimeLeaderboardData>> watchAllTimeLeaderboard({int? limit}) {
    final query = select(allTimeLeaderboardTable)
      ..orderBy([(t) => OrderingTerm.asc(t.rank)]);
    if (limit != null) {
      query.limit(limit);
    }
    return query.watch();
  }

  Future<void> saveLeaderboardPage({
    required LeaderboardTimeline timeline,
    required int page,
    required List<Insertable> rows,
  }) {
    return transaction(() async {
      switch (timeline) {
        case LeaderboardTimeline.thisWeek:
          if (page == 1) {
            await delete(weeklyLeaderboardTable).go();
          }
          await batch(
            (b) => b.insertAllOnConflictUpdate(
              weeklyLeaderboardTable,
              rows.cast<WeeklyLeaderboardTableCompanion>(),
            ),
          );
          break;
        case LeaderboardTimeline.thisMonth:
          if (page == 1) {
            await delete(monthlyLeaderboardTable).go();
          }
          await batch(
            (b) => b.insertAllOnConflictUpdate(
              monthlyLeaderboardTable,
              rows.cast<MonthlyLeaderboardTableCompanion>(),
            ),
          );
          break;
        case LeaderboardTimeline.allTime:
          if (page == 1) {
            await delete(allTimeLeaderboardTable).go();
          }
          await batch(
            (b) => b.insertAllOnConflictUpdate(
              allTimeLeaderboardTable,
              rows.cast<AllTimeLeaderboardTableCompanion>(),
            ),
          );
          break;
      }
    });
  }

  // ── Dashboard Feed Management ─────────────────────────────────────────────

  /// Watch a specific dashboard section.
  Stream<List<DashboardContentData>> watchDashboardSection(
    DashboardSectionType sectionType,
  ) {
    final query = select(dashboardContentsTable)
      ..where((t) => t.sectionType.equalsValue(sectionType))
      ..orderBy([(t) => OrderingTerm.asc(t.displayOrder)]);

    return query.watch();
  }

  /// Watch a dashboard section joined with local LessonsTable for real-time progress updates.
  Stream<List<({DashboardContentData content, LessonsTableData? lesson})>>
  watchDashboardSectionWithLessons(DashboardSectionType sectionType) {
    final query =
        select(dashboardContentsTable).join([
            leftOuterJoin(
              lessonsTable,
              lessonsTable.id.equalsExp(dashboardContentsTable.lessonId),
            ),
          ])
          ..where(dashboardContentsTable.sectionType.equalsValue(sectionType))
          ..orderBy([OrderingTerm.asc(dashboardContentsTable.displayOrder)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          content: row.readTable(dashboardContentsTable),
          lesson: row.readTableOrNull(lessonsTable),
        );
      }).toList();
    });
  }

  /// Wipe and refresh a specific dashboard section.
  Future<void> wipeAndInsertDashboardSection(
    DashboardSectionType sectionType,
    List<DashboardContentsTableCompanion> rows,
  ) {
    return transaction(() async {
      await (delete(
        dashboardContentsTable,
      )..where((t) => t.sectionType.equalsValue(sectionType))).go();
      await batch((b) => b.insertAll(dashboardContentsTable, rows));
    });
  }

  // ── Dashboard Products ────────────────────────────────────────────────────

  Stream<List<DashboardProductData>> watchDashboardProducts(
    DashboardProductSectionType sectionType,
  ) {
    return (select(dashboardProductsTable)
          ..where((t) => t.sectionType.equalsValue(sectionType))
          ..orderBy([(t) => OrderingTerm.asc(t.displayOrder)]))
        .watch();
  }

  Future<void> wipeAndInsertDashboardProducts(
    DashboardProductSectionType sectionType,
    List<DashboardProductsTableCompanion> rows,
  ) {
    return transaction(() async {
      await (delete(
        dashboardProductsTable,
      )..where((t) => t.sectionType.equalsValue(sectionType))).go();
      await batch((b) => b.insertAll(dashboardProductsTable, rows));
    });
  }

  // ── Combined Lookups ──────────────────────────────────────────────────────

  /// Efficiently fetches lesson, chapter, and course data for a single lesson.
  Future<TypedResult?> getLessonDetails(String lessonId) {
    final query = select(lessonsTable).join([
      innerJoin(
        chaptersTable,
        chaptersTable.id.equalsExp(lessonsTable.chapterId),
      ),
      innerJoin(
        coursesTable,
        coursesTable.id.equalsExp(chaptersTable.courseId),
      ),
    ])..where(lessonsTable.id.equals(lessonId));

    return query.getSingleOrNull();
  }

  // ── Doubts ────────────────────────────────────────────────────────────────

  SimpleSelectStatement<$DoubtRepliesTableTable, DoubtRepliesTableData>
  _repliesForDoubtQuery(String doubtId) => select(doubtRepliesTable)
    ..where((t) => t.doubtId.equals(doubtId))
    ..orderBy([
      (t) => OrderingTerm.asc(t.createdAt),
      (t) => OrderingTerm.asc(t.id),
    ]);

  /// Watches cached replies for [doubtId] ordered chronologically.
  Stream<List<DoubtRepliesTableData>> watchRepliesForDoubt(String doubtId) =>
      _repliesForDoubtQuery(doubtId).watch();

  /// Returns cached replies for [doubtId] ordered chronologically.
  Future<List<DoubtRepliesTableData>> getRepliesForDoubt(String doubtId) =>
      _repliesForDoubtQuery(doubtId).get();

  Future<void> upsertDoubtReplies(List<DoubtRepliesTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(doubtRepliesTable, rows));

  Stream<List<DoubtTopicsTableData>> watchDoubtTopics({int? parentId}) {
    final query = select(doubtTopicsTable);
    if (parentId != null) {
      query.where((t) => t.parentId.equals(parentId));
    } else {
      query.where((t) => t.parentId.isNull());
    }
    return query.watch();
  }

  Future<void> upsertDoubtTopics(List<DoubtTopicsTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(doubtTopicsTable, rows));

  // ── Posts / Announcements ──────────────────────────────────────────────────

  Stream<List<PostData>> watchPosts() => (select(
    postsTable,
  )..orderBy([(t) => OrderingTerm.desc(t.publishedDate)])).watch();

  Stream<PostData?> watchPostBySlug(String slug, {bool isShortLink = false}) =>
      (select(postsTable)
            ..where(
              (t) =>
                  isShortLink ? t.shortLink.equals(slug) : t.slug.equals(slug),
            )
            ..limit(1))
          .watchSingleOrNull();

  Future<PostData?> getPostBySlug(String slug, {bool isShortLink = false}) =>
      (select(postsTable)
            ..where(
              (t) =>
                  isShortLink ? t.shortLink.equals(slug) : t.slug.equals(slug),
            )
            ..limit(1))
          .getSingleOrNull();

  Future<int> upsertPost(PostsTableCompanion row) =>
      into(postsTable).insertOnConflictUpdate(row);

  Future<void> upsertPosts(List<PostsTableCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(postsTable, rows));

  /// Replaces all posts — used on page 1 / pull-to-refresh.
  /// Runs in a single transaction so the stream emits only once.
  Future<void> replacePosts(List<PostsTableCompanion> rows) =>
      transaction(() async {
        await delete(postsTable).go();
        await batch((b) => b.insertAllOnConflictUpdate(postsTable, rows));
      });

  Stream<List<PostCategoryData>> watchPostCategories() => (select(
    postCategoriesTable,
  )..orderBy([(t) => OrderingTerm.asc(t.displayOrder)])).watch();

  /// Replaces all post categories — categories aren't paginated.
  Future<void> replacePostCategories(List<PostCategoriesTableCompanion> rows) =>
      transaction(() async {
        await delete(postCategoriesTable).go();
        await batch(
          (b) => b.insertAllOnConflictUpdate(postCategoriesTable, rows),
        );
      });

  // ── Offline Exams ─────────────────────────────────────────────────────────

  /// Upsert an offline exam download.
  Future<int> upsertDownload(OfflineExamDownloadsTableCompanion companion) {
    return into(offlineExamDownloadsTable).insertOnConflictUpdate(companion);
  }

  /// Upsert an item (question/answer) keyed by (downloadId, questionId).
  Future<int> upsertAnswer(OfflineExamAnswersTableCompanion companion) {
    return into(offlineExamAnswersTable).insert(
      companion,
      onConflict: DoUpdate(
        (_) => companion,
        target: [
          offlineExamAnswersTable.downloadId,
          offlineExamAnswersTable.questionId,
        ],
      ),
    );
  }

  /// Get a download record by content ID.
  Future<OfflineExamDownloadsTableData?> getDownloadByContentId(
    String contentId,
  ) {
    return (select(offlineExamDownloadsTable)
          ..where((t) => t.contentId.equals(contentId))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Watch a download record by content ID for reactive UI updates.
  Stream<OfflineExamDownloadsTableData?> watchDownloadByContentId(
    String contentId,
  ) {
    return (select(offlineExamDownloadsTable)
          ..where((t) => t.contentId.equals(contentId))
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Get all saved items (answers) for a specific download.
  Future<List<OfflineExamAnswersTableData>> getAnswersForDownload(
    int downloadId,
  ) {
    return (select(offlineExamAnswersTable)
          ..where((t) => t.downloadId.equals(downloadId))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
  }

  /// Get all pending synced downloads.
  Future<List<OfflineExamDownloadsTableData>> getPendingSyncDownloads() {
    return (select(offlineExamDownloadsTable)..where(
          (t) => t.status.equals('PENDING_SYNC') | t.status.equals('SYNCING'),
        ))
        .get();
  }

  /// Watch all downloaded offline exams for reactive UI updates.
  Stream<List<OfflineExamDownloadsTableData>> watchAllOfflineExams() {
    return select(offlineExamDownloadsTable).watch();
  }

  /// Delete an entire download and cascade its answers.
  Future<void> deleteDownload(int downloadId) {
    return transaction(() async {
      await (delete(
        offlineExamAnswersTable,
      )..where((t) => t.downloadId.equals(downloadId))).go();
      await (delete(
        offlineExamDownloadsTable,
      )..where((t) => t.id.equals(downloadId))).go();
    });
  }

  /// Clear all saved answers for a specific download.
  Future<void> clearAnswersForDownload(int downloadId) {
    return (delete(
      offlineExamAnswersTable,
    )..where((t) => t.downloadId.equals(downloadId))).go();
  }
}

/// Opens the SQLite database from the app documents directory.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'lms.db'));
    return NativeDatabase(file, logStatements: false);
  });
}
