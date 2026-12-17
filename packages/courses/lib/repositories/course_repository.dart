import 'dart:async';
import 'dart:collection';
import 'package:async/async.dart';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'package:core/data/data.dart';

/// Repository for all course-related operations.
/// Owns the bridge between [DataSource] (network/mock) and [AppDatabase] (local cache).
/// UI should only interact with [watchCourses], [watchChapters], [watchLessons] streams.
class CourseRepository {
  final AppDatabase _db;
  final DataSource _source;

  /// In-flight structural syncs to prevent duplicate network requests.
  final Map<String, Future<CourseCurriculumDto>> _activeStructuralSyncs = {};
  final Map<String, Future<List<ChapterDto>>> _activeChapterSyncs = {};
  final Map<String, Future<CourseDto?>> _activeDetailSyncs = {};
  final Map<String, Future<List<LessonDto>>> _activeContentSyncs = {};

  /// Session-scoped in-memory cache of resolved video attempt IDs to avoid
  /// redundant network lookups during playback. Intentionally kept in-memory
  /// rather than persisted to Drift, as attempt sessions are ephemeral to the active play session.
  final Map<int, int> _videoAttemptIds = {};
  final Map<int, Future<int?>> _activeVideoAttemptSyncs = {};

  /// Stream controller for sync status updates
  final _syncStatusController = StreamController<Set<String>>.broadcast();
  final Set<String> _activeSyncIds = {};

  /// Stream of course IDs currently being synced.
  Stream<Set<String>> get activeSyncsStream => _syncStatusController.stream;

  /// Returns true if a specific course is currently syncing.
  bool isSyncing(String courseId) => _activeSyncIds.contains(courseId);

  void _updateSyncStatus(String courseId, bool isSyncing) {
    if (isSyncing) {
      _activeSyncIds.add(courseId);
    } else {
      _activeSyncIds.remove(courseId);
    }
    if (!_syncStatusController.isClosed) {
      _syncStatusController.add(Set.unmodifiable(_activeSyncIds));
    }
  }

  final SentryService _sentryService;

  CourseRepository(this._db, this._source, this._sentryService);

  void clearCaches() {
    _activeStructuralSyncs.clear();
    _activeChapterSyncs.clear();
    _activeDetailSyncs.clear();
    _activeContentSyncs.clear();
    _activeSyncIds.clear();
    _activeVideoAttemptSyncs.clear();
    _videoAttemptIds.clear();
  }

  void dispose() {
    _syncStatusController.close();
  }

  // ── Courses ──────────────────────────────────────────────────────────────

  /// Live stream of all courses from the local DB (single source of truth).
  Stream<List<CoursesTableData>> watchCourses() {
    return _db.watchAllCourses();
  }

  /// Live stream of courses filtered for the Exams tab.
  ///
  /// Tag and device filtering operates directly on the raw JSON strings stored
  /// in the DB (e.g. [tags] = '["exams","study"]') using [String.contains].
  /// This is safe because [_courseDtoToCompanion] always serializes via
  /// [jsonEncode], which produces compact, double-quoted output with no
  /// whitespace. If the serialization format ever changes, these checks must
  /// be updated accordingly.
  Stream<List<CoursesTableData>> watchExamCourses() {
    return _db.watchAllCourses().map((courses) {
      return courses
          .where((course) => course.isExamCourse && course.hasMobileAccess)
          .toList();
    });
  }

  /// Live stream of courses filtered for the Info (Learning Resources) tab.
  Stream<List<CoursesTableData>> watchInfoCourses() {
    return _db.watchAllCourses().map((courses) {
      return courses
          .where((course) => course.isInfoCourse && course.hasMobileAccess)
          .toList();
    });
  }

  /// Live stream of courses filtered for the Study tab.
  /// Excludes exams and info courses to maintain tab independence.
  Stream<List<CoursesTableData>> watchStudyCourses() {
    return _db.watchAllCourses().map((courses) {
      return courses.where((course) {
        if (AppConfig.showExamTab && course.isExamCourse) return false;
        if (AppConfig.showInfoTab && course.isInfoCourse) return false;
        return true;
      }).toList();
    });
  }

  /// Live stream of a specific course with its chapters.
  Stream<CourseDto?> watchCourse(String courseId) async* {
    CourseDto? localStreamCache;

    // Combine course and chapter streams by reacting to both table changes
    final combinedWatcher = StreamGroup.merge([
      Stream.value(null), // Initial trigger
      (_db.select(
        _db.coursesTable,
      )..where((t) => t.id.equals(courseId)))
          .watch(),
      (_db.select(
        _db.chaptersTable,
      )..where((t) => t.courseId.equals(courseId)))
          .watch(),
    ]);

    yield* combinedWatcher.asyncMap((_) async {
      final courseData = await (_db.select(
        _db.coursesTable,
      )..where((t) => t.id.equals(courseId)))
          .getSingleOrNull();

      CourseDto course;
      if (courseData != null) {
        course = rowToCourseDto(courseData);
      } else {
        // Search result fallback: Fetch from network but DON'T persist
        // to avoid cluttering the user's course list.
        if (localStreamCache != null) {
          course = localStreamCache!;
        } else {
          final lockKey = 'detail_$courseId';
          if (!_activeDetailSyncs.containsKey(lockKey)) {
            _activeDetailSyncs[lockKey] =
                _source.getCourseDetail(courseId).whenComplete(() {
              _activeDetailSyncs.remove(lockKey);
            });
          }
          try {
            final fetchedCourse = await _activeDetailSyncs[lockKey]!;
            if (fetchedCourse == null) return null;
            course = fetchedCourse;
            localStreamCache = course; // Cache for the lifetime of this stream
          } catch (e, st) {
            _sentryService.captureException(e, stackTrace: st);
            rethrow;
          }
        }
      }

      final chaptersData = await (_db.select(_db.chaptersTable)
            ..where(
              (t) => t.courseId.equals(courseId) & t.parentId.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
          .get();

      return course.copyWith(
        chapters: chaptersData.map(rowToChapterDto).toList(),
      );
    });
  }

  /// Fetch courses for a specific [page] from [DataSource] and persist to local DB.
  /// Supports optional [tags] filter for server-side filtering.
  Future<PaginatedResponseDto<CourseDto>> refreshCourses({
    int page = 1,
    dynamic tags,
  }) async {
    final response = await _source.getCourses(page: page, tags: tags);

    await _db.transaction(() async {
      if (page == 1) {
        final allCourses = await _db.select(_db.coursesTable).get();
        final idsToDelete = allCourses
            .where((row) {
              final dto = rowToCourseDto(row);
              final isExam = dto.tags.any((t) {
                final tag = t.trim().toLowerCase();
                return tag == 'exam' || tag == 'exams';
              });
              final isInfo =
                  dto.tags.any((t) => t.trim().toLowerCase() == 'info');

              if (tags == 'exams' || tags == 'exam') return isExam;
              if (tags == 'info' || tags == 'info_page') return isInfo;
              if (tags == null) return !isExam && !isInfo;
              return dto.tags
                  .any((t) => t.toLowerCase() == tags.toString().toLowerCase());
            })
            .map((r) => r.id)
            .toList();

        if (idsToDelete.isNotEmpty) {
          await (_db.delete(_db.chaptersTable)
                ..where((t) => t.courseId.isIn(idsToDelete)))
              .go();
          await (_db.delete(_db.lessonsTable)
                ..where((t) => t.courseId.isIn(idsToDelete)))
              .go();
          await (_db.delete(_db.coursesTable)
                ..where((t) => t.id.isIn(idsToDelete)))
              .go();
        }
      }

      if (response.results.isNotEmpty) {
        final companions = response.results.map(_courseDtoToCompanion).toList();
        await _db.upsertCourses(companions);
      }
    });

    return response;
  }

  /// Searches courses from the API without persisting them to the local DB.
  Future<PaginatedResponseDto<CourseDto>> searchCourses({
    required String query,
    int page = 1,
  }) async {
    return _source.getCourses(page: page, search: query);
  }

  // ── Chapters ─────────────────────────────────────────────────────────────

  Stream<List<ChaptersTableData>> watchChapters(
    String courseId, {
    String? parentId,
  }) {
    final query = _db.select(_db.chaptersTable)
      ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]);

    if (parentId == null) {
      query.where((t) => t.courseId.equals(courseId) & t.parentId.isNull());
    } else {
      query.where((t) => t.parentId.equals(parentId));
    }

    return query.watch();
  }

  /// Live stream of ALL chapters for a course (regardless of depth).
  /// Used for hierarchical filtering and breadcrumb calculations.
  Stream<List<ChaptersTableData>> watchAllChapters(String courseId) {
    return (_db.select(_db.chaptersTable)
          ..where((t) => t.courseId.equals(courseId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .watch();
  }

  Future<CourseDto?> refreshCourseDetail(String courseId) async {
    final lockKey = 'detail_$courseId';
    if (_activeDetailSyncs.containsKey(lockKey)) {
      return _activeDetailSyncs[lockKey]!;
    }

    final syncFuture = () async {
      try {
        final dto = await _source.getCourseDetail(courseId);
        return await _db.transaction(() async {
          final existingRow = await (_db.select(_db.coursesTable)
                ..where((t) => t.id.equals(courseId)))
              .getSingleOrNull();
          final existing =
              existingRow != null ? rowToCourseDto(existingRow) : null;
          final merged = dto.mergeWith(existing);
          await _db.upsertCourses([_courseDtoToCompanion(merged)]);
          return merged;
        });
      } finally {
        _activeDetailSyncs.remove(lockKey);
      }
    }();

    _activeDetailSyncs[lockKey] = syncFuture;
    return syncFuture;
  }

  /// Checks if chapters/subjects for a course or folder are already in the DB.
  Future<bool> isChaptersSynced(String courseId, {String? parentId}) async {
    final rowId = parentId ?? courseId;
    final isChapter = parentId != null;

    if (isChapter) {
      final chapter = await (_db.select(
        _db.chaptersTable,
      )..where((t) => t.id.equals(rowId)))
          .getSingleOrNull();
      return chapter?.isChaptersSynced ?? false;
    } else {
      final course = await (_db.select(
        _db.coursesTable,
      )..where((t) => t.id.equals(rowId)))
          .getSingleOrNull();
      return course?.isChaptersSynced ?? false;
    }
  }

  /// Refreshes chapters for a course or folder and marks it as synced.
  Future<List<ChapterDto>> refreshChapters(
    String courseId, {
    String? parentId,
  }) async {
    final lockKey = 'chapters_${courseId}_${parentId ?? "root"}';
    if (_activeChapterSyncs.containsKey(lockKey)) {
      return _activeChapterSyncs[lockKey]!;
    }

    final syncFuture = () async {
      try {
        final chapters = await _source.getChapters(
          courseId,
          parentId: parentId,
        );
        final companions = chapters.map(_chapterDtoToCompanion).toList();

        if (companions.isNotEmpty) {
          await _db.upsertChapters(companions);
        }
        await _markAsSynced(courseId: courseId, folderId: parentId);
        return chapters;
      } finally {
        _activeChapterSyncs.remove(lockKey);
      }
    }();

    _activeChapterSyncs[lockKey] = syncFuture;
    return syncFuture;
  }

  // ── Internal Helpers ─────────────────────────────────────────────────────

  Future<void> _markAsSynced({
    required String courseId,
    String? folderId,
  }) async {
    if (folderId != null) {
      await (_db.update(_db.chaptersTable)..where((t) => t.id.equals(folderId)))
          .write(const ChaptersTableCompanion(isChaptersSynced: Value(true)));
    } else {
      await (_db.update(_db.coursesTable)..where((t) => t.id.equals(courseId)))
          .write(const CoursesTableCompanion(isChaptersSynced: Value(true)));
    }
  }

  // ── Lessons ───────────────────────────────────────────────────────────────

  Stream<List<LessonsTableData>> watchLessons(String chapterId) {
    return _db.watchLessonsForChapter(chapterId);
  }

  /// Watch all lessons belonging to any chapter within a course.
  /// Uses a projection layer to decouple relational truth from SQL.
  Stream<CourseCurriculumDto> watchLessonsForCourse(String courseId) {
    return watchCourseCurriculum(courseId);
  }

  /// Watches the curriculum for a course by combining the structure snapshot
  /// with live database state. This does not depend on SQL joins.
  /// Watches the curriculum for a specific course, yielding local cache first
  /// then initiating a background refresh.
  Stream<CourseCurriculumDto> watchCourseCurriculum(String courseId) async* {
    final combinedWatcher = StreamGroup.merge([
      Stream.value(null),
      (_db.select(_db.chaptersTable)..where((t) => t.courseId.equals(courseId)))
          .watch(),
      (_db.select(_db.lessonsTable)..where((t) => t.courseId.equals(courseId)))
          .watch(),
    ]);

    yield* combinedWatcher.asyncMap((_) => getLocalCourseCurriculum(courseId));
  }

  /// Builds a curriculum snapshot directly from the local database.
  Future<CourseCurriculumDto> getLocalCourseCurriculum(String courseId) async {
    final chaptersData = await (_db.select(_db.chaptersTable)
          ..where((t) => t.courseId.equals(courseId)))
        .get();

    final chapterIds = chaptersData.map((c) => c.id).toSet();
    final lessonsData = await (_db.select(_db.lessonsTable)
          ..where((t) => t.chapterId.isIn(chapterIds)))
        .get();

    return CourseCurriculumDto(
      chapters: chaptersData.map(rowToChapterDto).toList(),
      lessons: lessonsData.map(rowToLessonDto).toList(),
    );
  }

  /// Direct fetch of a course by ID from the database or network fallback.
  Future<CourseDto?> getCourse(String courseId) async {
    return watchCourse(courseId).first;
  }

  /// Watches filtered lessons directly from the local database.
  ///
  /// Uses a manual switchMap via [StreamController] instead of [asyncExpand].
  /// [asyncExpand] would block on the infinite inner DB stream, silently
  /// dropping any chapter updates emitted while a query is active. The
  /// switchMap pattern cancels the previous inner subscription on each new
  /// outer event so the lesson results always reflect the latest chapter
  /// hierarchy.
  Stream<List<LessonDto>> watchFilteredLessonsLocal(String courseId,
      {String? chapterId, String? type}) {
    if (chapterId != null && chapterId.isNotEmpty) {
      // ignore: close_sinks — closed inside onCancel below
      late StreamController<List<LessonDto>> controller;
      StreamSubscription<List<ChaptersTableData>>? outerSub;
      StreamSubscription<List<LessonDto>>? innerSub;

      void cancelInner() {
        innerSub?.cancel();
        innerSub = null;
      }

      controller = StreamController<List<LessonDto>>(
        onListen: () {
          outerSub = watchAllChapters(courseId).listen(
            (allChapters) {
              // Cancel the previous inner subscription before creating a new one.
              cancelInner();

              final descendantIds = _collectDescendants(allChapters, chapterId);
              final query = _db.select(_db.lessonsTable).join([
                leftOuterJoin(_db.chaptersTable,
                    _db.chaptersTable.id.equalsExp(_db.lessonsTable.chapterId)),
              ]);

              query.where(_db.lessonsTable.chapterId.isIn(descendantIds));

              if (type != null && type.isNotEmpty) {
                if (type == LessonType.notes.name) {
                  query.where(_db.lessonsTable.type.isIn(
                      [LessonType.notes.name, LessonType.embedContent.name]));
                } else {
                  query.where(_db.lessonsTable.type.equals(type));
                }
              }

              innerSub = query.watch().map((rows) {
                return rows.map((row) {
                  final lessonRow = row.readTable(_db.lessonsTable);
                  final chapterRow = row.readTableOrNull(_db.chaptersTable);
                  var dto = rowToLessonDto(lessonRow);
                  if ((dto.chapterTitle == null || dto.chapterTitle!.isEmpty) &&
                      chapterRow != null) {
                    dto = dto.copyWith(chapterTitle: chapterRow.title);
                  }
                  return dto;
                }).toList();
              }).listen(
                controller.add,
                onError: controller.addError,
              );
            },
            onError: controller.addError,
          );
        },
        onCancel: () {
          cancelInner();
          outerSub?.cancel();
        },
      );

      return controller.stream;
    }

    final query = _db.select(_db.lessonsTable).join([
      leftOuterJoin(_db.chaptersTable,
          _db.chaptersTable.id.equalsExp(_db.lessonsTable.chapterId)),
    ]);

    query.where(_db.lessonsTable.courseId.equals(courseId));

    if (type != null && type.isNotEmpty) {
      if (type == LessonType.notes.name) {
        query.where(_db.lessonsTable.type
            .isIn([LessonType.notes.name, LessonType.embedContent.name]));
      } else {
        query.where(_db.lessonsTable.type.equals(type));
      }
    }

    return query.watch().map((rows) {
      return rows.map((row) {
        final lessonRow = row.readTable(_db.lessonsTable);
        final chapterRow = row.readTableOrNull(_db.chaptersTable);

        var dto = rowToLessonDto(lessonRow);
        if ((dto.chapterTitle == null || dto.chapterTitle!.isEmpty) &&
            chapterRow != null) {
          dto = dto.copyWith(chapterTitle: chapterRow.title);
        }
        return dto;
      }).toList();
    });
  }

  List<String> _collectDescendants(
      List<ChaptersTableData> allChapters, String rootId) {
    final childrenMap = <String, List<String>>{};
    for (final chapter in allChapters) {
      if (chapter.parentId != null) {
        childrenMap.putIfAbsent(chapter.parentId!, () => []).add(chapter.id);
      }
    }
    final result = <String>[];
    final visited = <String>{};
    final queue = Queue<String>()..add(rootId);
    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (!visited.add(current)) continue;
      result.add(current);
      queue.addAll(childrenMap[current] ?? []);
    }
    return result;
  }

  String? _getApiCompatibleType(String? type) {
    if (type == 'test') return 'exam';
    if (type == 'assessment') return 'quiz';
    return type;
  }

  String? _buildAncestorChapterIds(
    String chapterId,
    Map<String, ChaptersTableData> chapterById,
  ) {
    if (chapterId.isEmpty) return null;
    final chain = <String>[];
    final visited = <String>{};
    String? current = chapterId;
    while (
        current != null && current.isNotEmpty && !visited.contains(current)) {
      visited.add(current);
      chain.add(current);
      current = chapterById[current]?.parentId;
    }
    if (chain.isEmpty) return ',$chapterId,';
    return ',${chain.reversed.join(',')},'; // reversed: add() builds leaf→root, this restores root→leaf
  }

  /// Returns a clean pagination controller that internally coordinates the
  /// local database stream and the background paginated API stream.
  LessonPaginationController getFilteredLessonsController(
    String courseId, {
    String? chapterId,
    String? type,
  }) {
    final lessonsController = StreamController<List<LessonDto>>.broadcast();
    final dbSub = watchFilteredLessonsLocal(
      courseId,
      chapterId: chapterId,
      type: type,
    ).listen((lessons) {
      if (!lessonsController.isClosed) {
        lessonsController.add(lessons);
      }
    });

    return _createApiPaginationController(
      lessonsController: lessonsController,
      streamFactory: () => streamFilteredContents(
        courseId,
        chapterId: chapterId,
        type: type,
      ),
      onDispose: dbSub.cancel,
    );
  }

  /// Returns a pagination controller that queries the backend search endpoint
  /// directly without reading from or writing to the local Drift cache.
  LessonPaginationController getSearchLessonsController(
    String courseId, {
    String? chapterId,
    String? type,
    required String query,
  }) {
    final lessonsController = StreamController<List<LessonDto>>.broadcast();
    return _createApiPaginationController(
      lessonsController: lessonsController,
      streamFactory: () => searchCourseContents(
        courseId,
        chapterId: chapterId,
        type: type,
        query: query,
      ),
      emitPageToLessons: true,
    );
  }

  LessonPaginationController _createApiPaginationController({
    required StreamController<List<LessonDto>> lessonsController,
    required Stream<List<LessonDto>> Function() streamFactory,
    bool emitPageToLessons = false,
    VoidCallback? onDispose,
  }) {
    final isLoadingMoreController = StreamController<bool>.broadcast();
    final hasMoreController = StreamController<bool>.broadcast();
    final errorController = StreamController<Object?>.broadcast();

    bool isApiSyncing = false;
    bool hasMore = true;
    bool hasEmittedLessons = false;
    StreamSubscription<List<LessonDto>>? apiSub;

    Future<void> startApiSync() async {
      final completer = Completer<void>();
      if (isApiSyncing) {
        await apiSub?.cancel();
      }
      isApiSyncing = true;
      hasMore = true;
      hasEmittedLessons = false;
      if (!errorController.isClosed) {
        errorController.add(null);
      }
      if (!isLoadingMoreController.isClosed) {
        isLoadingMoreController.add(true);
      }

      final apiStream = streamFactory();

      apiSub = apiStream.listen(
        (lessons) {
          if (!errorController.isClosed) {
            errorController.add(null);
          }
          if (emitPageToLessons && !lessonsController.isClosed) {
            hasEmittedLessons = true;
            lessonsController.add(lessons);
          }
          apiSub?.pause();
          isApiSyncing = false;
          if (!isLoadingMoreController.isClosed) {
            isLoadingMoreController.add(false);
          }
          if (!completer.isCompleted) completer.complete();
        },
        onError: (e, st) {
          _sentryService.captureException(e, stackTrace: st);
          isApiSyncing = false;
          if (!errorController.isClosed) {
            errorController.add(e);
          }
          if (!isLoadingMoreController.isClosed) {
            isLoadingMoreController.add(false);
          }
          if (!completer.isCompleted) completer.completeError(e, st);
        },
        onDone: () {
          isApiSyncing = false;
          hasMore = false;
          if (emitPageToLessons &&
              !hasEmittedLessons &&
              !lessonsController.isClosed) {
            // Ensure initial loading clears even if stream completes empty.
            lessonsController.add(const []);
          }
          if (!isLoadingMoreController.isClosed) {
            isLoadingMoreController.add(false);
          }
          if (!hasMoreController.isClosed) {
            hasMoreController.add(false);
          }
          if (!completer.isCompleted) completer.complete();
        },
      );

      return completer.future;
    }

    // Start background sync on next loop tick; swallow initial error here
    // since onError already updated state and reported to Sentry.
    Future.microtask(() => startApiSync().catchError((_) {}));

    void fetchNextPage() {
      if (!hasMore || isApiSyncing) return;
      if (apiSub != null && apiSub!.isPaused) {
        isApiSyncing = true;
        if (!isLoadingMoreController.isClosed) {
          isLoadingMoreController.add(true);
        }
        apiSub!.resume();
      }
    }

    void dispose() {
      onDispose?.call();
      apiSub?.cancel();
      lessonsController.close();
      isLoadingMoreController.close();
      hasMoreController.close();
      errorController.close();
    }

    return LessonPaginationController(
      lessonsStream: lessonsController.stream,
      isLoadingMoreStream: isLoadingMoreController.stream,
      hasMoreStream: hasMoreController.stream,
      errorStream: errorController.stream,
      fetchNextPage: fetchNextPage,
      refresh: startApiSync,
      dispose: dispose,
    );
  }

  /// Streams keyword search results for a course/folder directly from the API
  /// without persisting to the local Drift cache.
  Stream<List<LessonDto>> searchCourseContents(
    String courseId, {
    String? chapterId,
    String? type,
    required String query,
  }) async* {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final apiType = _getApiCompatibleType(type);
    final accumulated = <LessonDto>[];
    final stream = _source.getCourseContents(
      courseId,
      chapterId: chapterId,
      type: apiType,
      search: trimmed,
    );
    await for (final page in stream) {
      accumulated.addAll(page.lessons);
      yield List<LessonDto>.unmodifiable(accumulated);
    }
  }

  /// Streams filtered content from the API and persists results to DB.
  /// Used by filter tabs (Videos/Assessments/Tests) for direct API results.
  /// Lessons are yielded incrementally as pages arrive.
  Stream<List<LessonDto>> streamFilteredContents(String courseId,
      {String? chapterId, String? type}) {
    String? mergeScopedAncestor(String? existing, String scopedChapterId) {
      final token = ',$scopedChapterId,';
      if (existing == null || existing.isEmpty) return token;
      if (existing.contains(token)) return existing;
      final trimmed = existing.replaceAll(RegExp(r'^,|,$'), '');
      if (trimmed.isEmpty) return token;
      return ',$trimmed,$scopedChapterId,';
    }

    return () async* {
      final apiType = _getApiCompatibleType(type);
      final stream = _source.getCourseContents(courseId,
          chapterId: chapterId, type: apiType);
      await for (final page in stream) {
        final lessonIds = page.lessons.map((l) => l.id).toList();
        final existingLessons = await (_db.select(_db.lessonsTable)
              ..where((t) => t.id.isIn(lessonIds)))
            .get();

        final existingById = {
          for (final row in existingLessons) row.id: rowToLessonDto(row)
        };

        final enrichedLessons = page.lessons.map((lesson) {
          final existingDbLesson = existingById[lesson.id];
          final existingAncestry =
              existingDbLesson?.ancestorChapterIds ?? lesson.ancestorChapterIds;

          final seededAncestor = chapterId != null && chapterId.isNotEmpty
              ? mergeScopedAncestor(existingAncestry, chapterId)
              : existingAncestry;

          // Merge with existing DB lesson to preserve local progress and bookmarks
          var enriched = existingDbLesson != null
              ? lesson.mergeWith(existingDbLesson)
              : lesson;

          // Apply the newly computed ancestry and courseId
          return enriched.copyWith(
            courseId: lesson.courseId ?? courseId,
            ancestorChapterIds: seededAncestor,
          );
        }).toList();

        final companions = enrichedLessons.map(_lessonDtoToCompanion).toList();

        if (companions.isNotEmpty) {
          await _db.upsertLessons(companions);
        }

        yield enrichedLessons;
      }
    }();
  }

  /// Synchronizes all data needed for a specific chapter view.
  /// Handles the complexity of checking if it's a leaf and coordinating status refreshes.
  Future<List<LessonDto>> syncChapterContents(
    String courseId,
    String chapterId,
  ) async {
    // Only refresh the specific chapter lessons to ensure lazy-loading performance.
    // We no longer trigger a global course sync here.
    return await refreshLessons(courseId, chapterId);
  }

  Future<List<LessonDto>> refreshLessons(
      String courseId, String chapterId) async {
    if (_activeContentSyncs.containsKey(chapterId)) {
      return _activeContentSyncs[chapterId]!;
    }

    final syncFuture = () async {
      try {
        final lessons = await _source.getLessons(chapterId);
        final chapterRows = await (_db.select(_db.chaptersTable)
              ..where((t) => t.courseId.equals(courseId)))
            .get();
        final chapterById = {for (final row in chapterRows) row.id: row};

        final remoteIds = lessons.map((l) => l.id).toSet();

        await _db.transaction(() async {
          final localLessons = await getLessons(chapterId);
          final localIds = localLessons.map((l) => l.id).toSet();
          final existingById = {
            for (final row in localLessons) row.id: rowToLessonDto(row)
          };

          final idsToDelete = localIds.difference(remoteIds).toList();
          if (idsToDelete.isNotEmpty) {
            await _db.deleteLessonsByIds(idsToDelete);
          }

          // Merge each remote lesson with its local counterpart before persisting.
          // This preserves locally-enriched fields (e.g. duration, contentUrl, videoSubtitleUrl)
          // that the list API may return as empty/null.
          final companions = lessons.map((lesson) {
            final enriched = lesson.copyWith(
              courseId: lesson.courseId ?? courseId,
              ancestorChapterIds: lesson.ancestorChapterIds ??
                  _buildAncestorChapterIds(lesson.chapterId, chapterById),
            );
            final existing = existingById[lesson.id];
            return _lessonDtoToCompanion(enriched.mergeWith(existing));
          }).toList();

          await _db.upsertLessons(companions);
        });

        return lessons;
      } finally {
        _activeContentSyncs.remove(chapterId);
      }
    }();

    _activeContentSyncs[chapterId] = syncFuture;
    return syncFuture;
  }

  /// Synchronizes curriculum contents for a course or a specific chapter.
  /// Uses a Stream to persist pages incrementally, enabling real-time UI population.
  Future<CourseCurriculumDto> refreshCourseContents(
    String courseId, {
    String? chapterId,
  }) async {
    // Request Deduplication: Avoid duplicate pagination loops.
    final syncKey = chapterId ?? courseId;
    if (_activeStructuralSyncs.containsKey(syncKey)) {
      return _activeStructuralSyncs[syncKey]!;
    }

    final syncFuture = () async {
      try {
        _updateSyncStatus(courseId, true);

        final curriculumStream = _source.getCourseContents(
          courseId,
          chapterId: chapterId,
        );

        CourseCurriculumDto finalSnapshot = const CourseCurriculumDto();

        // 1. Process and persist each page incrementally.
        await for (final pageCurriculum in curriculumStream) {
          await _persistCurriculumPage(courseId, pageCurriculum);

          // Collect for the final return value
          finalSnapshot = finalSnapshot.copyWith(
            chapters: [...finalSnapshot.chapters, ...pageCurriculum.chapters],
            lessons: [...finalSnapshot.lessons, ...pageCurriculum.lessons],
          );
        }

        // 2. Trigger secondary status refreshes ONLY during a full global sync.
        // For chapter-scoped syncs, we keep it lightweight.
        if (chapterId == null) {
          refreshContentStatuses(courseId).ignore();
        }

        return finalSnapshot;
      } catch (e, st) {
        _sentryService.captureException(e, stackTrace: st);
        rethrow;
      } finally {
        _activeStructuralSyncs.remove(syncKey);
        _updateSyncStatus(courseId, false);
      }
    }();

    _activeStructuralSyncs[syncKey] = syncFuture;
    return syncFuture;
  }

  /// Persists a single page of curriculum data to the local database.
  Future<void> _persistCurriculumPage(
    String courseId,
    CourseCurriculumDto curriculum,
  ) async {
    final chapterRows = await (_db.select(_db.chaptersTable)
          ..where((t) => t.courseId.equals(courseId)))
        .get();
    final chapterById = {for (final row in chapterRows) row.id: row};

    final lessonIds = curriculum.lessons.map((l) => l.id).toList();
    final existingLessons = await (_db.select(_db.lessonsTable)
          ..where((t) => t.id.isIn(lessonIds)))
        .get();
    final existingById = {
      for (final row in existingLessons) row.id: rowToLessonDto(row)
    };

    final lessonCompanions = curriculum.lessons.map((lesson) {
      final ancestry = lesson.ancestorChapterIds ??
          _buildAncestorChapterIds(lesson.chapterId, chapterById);
      final enriched = lesson.copyWith(
        courseId: lesson.courseId ?? courseId,
        ancestorChapterIds: ancestry,
      );
      final existing = existingById[lesson.id];
      return _lessonDtoToCompanion(enriched.mergeWith(existing));
    }).toList();
    final chapterCompanions =
        curriculum.chapters.map(_chapterDtoToCompanion).toList();

    await _db.transaction(() async {
      if (lessonCompanions.isNotEmpty) {
        await _db.upsertLessons(lessonCompanions);
      }
      if (chapterCompanions.isNotEmpty) {
        await _db.upsertChapters(chapterCompanions);
      }
    });
  }

  /// Background refresh for lesson progress/lifecycle statuses.
  Future<void> refreshContentStatuses(String courseId,
      {String? chapterId}) async {
    try {
      final results = await Future.wait([
        _source.getRunningContents(courseId, chapterId: chapterId),
        _source.getUpcomingContents(courseId, chapterId: chapterId),
        _source.getContentAttempts(courseId, chapterId: chapterId),
      ]);

      final remote = (
        all: const CourseCurriculumDto(), // We only need the statuses here
        running: results[0],
        upcoming: results[1],
        attempts: results[2],
      );

      // Scoped reload: Only get lessons that we actually need to update.
      // If chapterId is null, we fall back to the full course curriculum.
      final List<LessonDto> localLessons;
      if (chapterId != null) {
        final rows = await getLessons(chapterId);
        localLessons = rows.map(rowToLessonDto).toList();
      } else {
        final snapshot = await getLocalCourseCurriculum(courseId);
        localLessons = snapshot.lessons;
      }

      final enrichedCompanions = _applyContentStatuses(localLessons, remote);

      if (enrichedCompanions.isNotEmpty) {
        await _db.upsertLessons(enrichedCompanions);
      }
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      if (e is ApiException &&
          (e.type == ApiErrorType.forbidden ||
              e.type == ApiErrorType.unauthorized ||
              e.type == ApiErrorType.notFound)) {
        rethrow;
      }
    }
  }

  @visibleForTesting
  List<LessonsTableCompanion> applyContentStatusesForTest(
    List<LessonDto> lessons,
    ({
      CourseCurriculumDto all,
      CourseCurriculumDto running,
      CourseCurriculumDto upcoming,
      CourseCurriculumDto attempts,
    }) remote,
  ) =>
      _applyContentStatuses(lessons, remote);

  List<LessonsTableCompanion> _applyContentStatuses(
    List<LessonDto> lessons,
    ({
      CourseCurriculumDto all,
      CourseCurriculumDto running,
      CourseCurriculumDto upcoming,
      CourseCurriculumDto attempts,
    }) remote,
  ) {
    final runningIds = remote.running.lessons.map((l) => l.id).toSet();
    final upcomingIds = remote.upcoming.lessons.map((l) => l.id).toSet();
    final attemptsById = {for (final l in remote.attempts.lessons) l.id: l};

    return lessons.map((dto) {
      final isVideoOrStream =
          dto.type == LessonType.video || dto.type == LessonType.liveStream;

      bool hasAttempts = dto.hasAttempts;
      LessonProgressStatus progressStatus = dto.progressStatus;

      final remoteLesson = attemptsById[dto.id];
      if (remoteLesson != null) {
        hasAttempts = remoteLesson.hasAttempts;
        progressStatus = remoteLesson.progressStatus;
      } else if (!isVideoOrStream) {
        hasAttempts = false;
        progressStatus = LessonProgressStatus.notStarted;
      }

      return _lessonDtoToCompanion(dto).copyWith(
        isRunning: Value(runningIds.contains(dto.id)),
        isUpcoming: Value(upcomingIds.contains(dto.id)),
        hasAttempts: Value(hasAttempts),
        progressStatus: Value(progressStatus.name),
      );
    }).toList();
  }

  /// Direct fetch of a lesson by ID.
  Future<LessonDto?> getLesson(String id) async {
    final row = await _db.getLessonById(id);
    return row != null ? rowToLessonDto(row) : null;
  }

  Future<void> _hydrateParentsBackground(String courseId) async {
    try {
      final existingCourse = await (_db.select(_db.coursesTable)
            ..where((t) => t.id.equals(courseId)))
          .getSingleOrNull();

      if (existingCourse == null) {
        await refreshCourseDetail(courseId);
      }

      final areChaptersSynced = await isChaptersSynced(courseId);
      if (!areChaptersSynced) {
        await refreshChapters(courseId);
      }
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
    }
  }

  Future<void> _hydrateNestedChapterBackground(
      String chapterId, String chapterSlug) async {
    try {
      final existingChapter = await getChapter(chapterId);
      if (existingChapter == null) {
        final chapterDto = await _source.getChapterDetail(chapterSlug);
        await _db.upsertChapters([_chapterDtoToCompanion(chapterDto)]);
      }
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
    }
  }

  /// Refetches a single lesson's full metadata from the v2.4 API and persists it.
  Future<LessonDto> refreshLesson(String id) async {
    final existing = await getLesson(id);
    final isKnownNonVideo =
        existing != null && existing.type != LessonType.video;

    final detailFuture = _source.getLessonDetail(id);

    final attemptsFuture = isKnownNonVideo
        ? Future<String?>.value(null)
        : _source
            .getLastWatchedPosition(ApiEndpoints.lessonAttempts(id))
            .catchError((e, st) {
            _sentryService.captureException(e, stackTrace: st);
            return null;
          });

    final results = await Future.wait<dynamic>([detailFuture, attemptsFuture]);
    final dto = results[0] as LessonDto;
    final lastWatched = results[1] as String?;

    // Pre-fill parent course and chapter rows so getLessonDetails JOIN has data to return
    if (dto.courseId != null) {
      _hydrateParentsBackground(dto.courseId!).ignore();
    }

    // Hydrate the missing nested chapter in the background (non-blocking)
    if (dto.chapterSlug?.isNotEmpty == true) {
      _hydrateNestedChapterBackground(dto.chapterId, dto.chapterSlug!).ignore();
    }

    LessonDto dtoWithAttempts = dto;
    if (dto.type == LessonType.video && lastWatched != null) {
      dtoWithAttempts = dto.copyWith(
        lastWatchedDuration: lastWatched,
      );
    }

    final updated = dtoWithAttempts.copyWith(isDetailFetched: true);
    final merged = updated.mergeWith(existing);

    await _db.upsertLessons([_lessonDtoToCompanion(merged)]);
    return merged;
  }

  /// Refetches a single live class's full metadata from the v3 API and persists it.
  Future<LessonDto> refreshLiveClass(String id) async {
    final dto = await _source.getLiveClassDetail(id);

    // Pre-fill parent course and chapter rows if present
    if (dto.courseId != null) {
      _hydrateParentsBackground(dto.courseId!).ignore();
    }

    if (dto.chapterSlug?.isNotEmpty == true) {
      _hydrateNestedChapterBackground(dto.chapterId, dto.chapterSlug!).ignore();
    }

    final existing = await getLesson(id);
    final updated = dto.copyWith(isDetailFetched: true);
    final merged = updated.mergeWith(existing);

    await _db.upsertLessons([_lessonDtoToCompanion(merged)]);

    final hasChatAlready = merged.chatEmbedUrl?.trim().isNotEmpty == true;
    if (dto.isChapterContent && !hasChatAlready) {
      refreshLesson(id).ignore();
    }

    return merged;
  }

  /// Watch a single lesson by its ID.
  Stream<LessonsTableData?> watchLesson(String id) {
    return _db.watchLesson(id);
  }

  /// Watch a single chapter by its ID.
  Stream<ChaptersTableData?> watchChapter(String id) {
    return (_db.select(
      _db.chaptersTable,
    )..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  /// Direct fetch of a chapter by ID.
  Future<ChaptersTableData?> getChapter(String id) async {
    return (_db.select(
      _db.chaptersTable,
    )..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Direct fetch of lessons for a chapter from DB.
  Future<List<LessonsTableData>> getLessons(String chapterId) async {
    return (_db.select(
      _db.lessonsTable,
    )
          ..where((t) => t.chapterId.equals(chapterId))
          ..orderBy([(t) => OrderingTerm.asc(t.orderIndex)]))
        .get();
  }

  /// Toggles the bookmark status locally.
  Future<void> toggleLessonBookmark(String id) async {
    await _db.toggleLessonBookmark(id);
  }

  /// Updates lesson progress locally and on the server if completed.
  Future<void> updateLessonProgress(
    String id,
    LessonProgressStatus status,
  ) async {
    // 1. Update locally for immediate UI feedback
    await _db.updateLessonProgress(id, status);

    // 2. Sync with server if marked as completed
    if (status == LessonProgressStatus.completed) {
      try {
        await _source.markLessonCompleted(id);
      } catch (e, st) {
        _sentryService.captureException(e, stackTrace: st);
      }
    }
  }

  /// Retrieves or initializes the video attempt ID for an active video lesson.
  Future<int?> getVideoAttemptId(int chapterContentId) async {
    if (_videoAttemptIds.containsKey(chapterContentId)) {
      return _videoAttemptIds[chapterContentId];
    }
    if (_activeVideoAttemptSyncs.containsKey(chapterContentId)) {
      return _activeVideoAttemptSyncs[chapterContentId]!;
    }

    final syncFuture = () async {
      try {
        final id = await _source.getVideoAttemptId(chapterContentId);
        if (id != null) {
          _videoAttemptIds[chapterContentId] = id;
        }
        return id;
      } finally {
        _activeVideoAttemptSyncs.remove(chapterContentId);
      }
    }();

    _activeVideoAttemptSyncs[chapterContentId] = syncFuture;
    return syncFuture;
  }

  /// Updates video attempt with watched time ranges
  Future<void> updateVideoAttempt({
    required int chapterContentId,
    required String lastWatchPosition,
    required List<List<double>> watchedTimeRanges,
  }) async {
    // Always persist last watched position locally first so resume position is never lost on network failure
    try {
      final existing = await getLesson(chapterContentId.toString());
      if (existing != null) {
        final updated =
            existing.copyWith(lastWatchedDuration: lastWatchPosition);
        await _db.upsertLessons([_lessonDtoToCompanion(updated)]);
      }
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
    }

    int? attemptId;
    try {
      attemptId = await getVideoAttemptId(chapterContentId);
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      rethrow;
    }

    if (attemptId != null) {
      try {
        await _source.updateUserVideo(
          videoAttemptId: attemptId,
          lastPosition: lastWatchPosition,
          timeRanges: watchedTimeRanges,
        );
      } catch (e, st) {
        _videoAttemptIds.remove(chapterContentId);
        _sentryService.captureException(e, stackTrace: st);
        rethrow;
      }
    } else {
      await _source.updateVideoAttempt(
        chapterContentId: chapterContentId,
        lastWatchPosition: lastWatchPosition,
        watchedTimeRanges: watchedTimeRanges,
      );
    }
  }

  /// Downloads a file via the data source.
  Future<void> downloadFile({
    required String url,
    required String savePath,
    void Function(int count, int total)? onReceiveProgress,
    dynamic cancelToken,
    bool requireAuth = true,
  }) async {
    await _source.downloadFile(
      url: url,
      savePath: savePath,
      onReceiveProgress: onReceiveProgress,
      cancelToken: cancelToken,
      requireAuth: requireAuth,
    );
  }

  /// Efficiently fetches lesson and parent titles by lesson ID.
  Future<
      ({
        String lessonTitle,
        String chapterTitle,
        String courseTitle,
        String? image,
      })?> getLessonDetails(String lessonId) async {
    final result = await _db.getLessonDetails(lessonId);
    if (result == null) return null;

    final lesson = result.readTable(_db.lessonsTable);
    final chapter = result.readTable(_db.chaptersTable);
    final course = result.readTable(_db.coursesTable);

    return (
      lessonTitle: lesson.title,
      chapterTitle: chapter.title,
      courseTitle: course.title,
      image: lesson.image,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Mapping helpers
  // ─────────────────────────────────────────────────────────────────────────

  CourseDto rowToCourseDto(CoursesTableData row) => CourseDto(
        id: row.id,
        title: row.title,
        colorIndex: row.colorIndex,
        chapterCount: row.chapterCount,
        totalContents: row.totalContents,
        progress: row.progress,
        completedLessons: row.completedLessons,
        image: row.image,
        tags: _safeDecodeList<String>(row.tags),
        allowedDevices: _safeDecodeList<String>(row.allowedDevices),
        examsCount: row.examsCount,
        isChaptersSynced: row.isChaptersSynced,
        externalContentLink: row.externalContentLink,
        externalLinkLabel: row.externalLinkLabel,
      );

  List<T> _safeDecodeList<T>(String? json) {
    if (json == null || json.isEmpty) return const [];
    try {
      return List<T>.from(jsonDecode(json));
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      return const [];
    }
  }

  CoursesTableCompanion _courseDtoToCompanion(CourseDto dto) =>
      CoursesTableCompanion(
        id: Value(dto.id),
        title: Value(dto.title),
        colorIndex: Value(dto.colorIndex),
        chapterCount: Value(dto.chapterCount),
        totalContents: Value(dto.totalContents),
        progress: Value.absentIfNull(dto.progress),
        completedLessons: Value.absentIfNull(dto.completedLessons),
        image: dto.image != null ? Value(dto.image) : const Value.absent(),
        tags: dto.tags.isNotEmpty
            ? Value(jsonEncode(dto.tags))
            : const Value.absent(),
        allowedDevices: dto.allowedDevices.isNotEmpty
            ? Value(jsonEncode(dto.allowedDevices))
            : const Value.absent(),
        examsCount: Value(dto.examsCount),
        orderIndex: Value(dto.order),
        isChaptersSynced: Value(dto.isChaptersSynced),
        externalContentLink: Value(dto.externalContentLink),
        externalLinkLabel: Value(dto.externalLinkLabel),
      );

  ChapterDto rowToChapterDto(ChaptersTableData row) => ChapterDto(
        id: row.id,
        courseId: row.courseId,
        title: row.title,
        lessonCount: row.lessonCount,
        assessmentCount: row.assessmentCount,
        orderIndex: row.orderIndex,
        parentId: row.parentId,
        isLeaf: row.isLeaf,
        isChaptersSynced: row.isChaptersSynced,
        image: row.image,
      );

  ChaptersTableCompanion _chapterDtoToCompanion(ChapterDto dto) =>
      ChaptersTableCompanion(
        id: Value(dto.id),
        courseId: Value(dto.courseId),
        title: Value(dto.title),
        lessonCount: Value(dto.lessonCount),
        assessmentCount: Value(dto.assessmentCount),
        orderIndex: Value(dto.orderIndex),
        parentId:
            dto.parentId != null ? Value(dto.parentId) : const Value.absent(),
        isLeaf: Value(dto.isLeaf),
        isChaptersSynced: Value(dto.isChaptersSynced),
        image: dto.image != null ? Value(dto.image) : const Value.absent(),
      );

  LessonDto rowToLessonDto(LessonsTableData row) => LessonDto(
        id: row.id,
        chapterId: row.chapterId,
        courseId: row.courseId,
        ancestorChapterIds: row.ancestorChapterIds,
        title: row.title,
        type: _parseType(row.type),
        duration: row.duration,
        progressStatus: _parseStatus(row.progressStatus),
        isLocked: row.isLocked,
        orderIndex: row.orderIndex,
        chapterTitle: row.chapterTitle,
        uuid: row.uuid,
        contentUrl: row.contentUrl,
        subtitle: row.subtitle,
        subjectName: row.subjectName,
        subjectIndex: row.subjectIndex,
        lessonNumber: row.lessonNumber,
        totalLessons: row.totalLessons,
        bookmarkId: row.bookmarkId,
        isRunning: row.isRunning,
        isUpcoming: row.isUpcoming,
        hasAttempts: row.hasAttempts,
        image: row.image,
        start: row.start,
        end: row.end,
        hasEnded: row.hasEnded,
        nextContentId: row.nextContentId,
        previousContentId: row.previousContentId,
        htmlContent: row.htmlContent,
        isDetailFetched: row.isDetailFetched,
        chatEmbedUrl: row.chatEmbedUrl,
        streamStatus: row.streamStatus,
        showRecordedVideo: row.showRecordedVideo,
        liveStreamProvider: row.liveStreamProvider,
        conferenceId: row.conferenceId,
        password: row.password,
        accessToken: row.accessToken,
        isScheduled: row.isScheduled,
        scheduledMessage: row.scheduledMessage,
        attemptsUrl: row.attemptsUrl,
        slug: row.slug,
        description: row.description,
        enableTranscript: row.enableTranscript,
        videoSubtitleUrl: row.videoSubtitleUrl,
        isAiEnabled: row.isAiEnabled,
        canEnableLearnlensAi: row.canEnableLearnlensAi,
        learnlensAssetId: row.learnlensAssetId,
        learnlensAssetStatus: row.learnlensAssetStatus,
        aiNotesUrl: row.aiNotesUrl,
        lastWatchedDuration: row.lastWatchedDuration,
        allowDownload: row.allowDownload,
        watermarkBeforeDownload: row.watermarkBeforeDownload,
        transcodingStatus: row.transcodingStatus,
        exam: (() {
          final jsonStr = row.examMetadataJson;
          if (jsonStr == null || jsonStr.isEmpty) return null;
          try {
            final decoded = jsonDecode(jsonStr);
            if (decoded is Map<String, dynamic>) {
              return ExamDto.fromJson(decoded);
            }
          } catch (e, st) {
            _sentryService.captureException(e, stackTrace: st);
          }
          return null;
        })(),
      );

  LessonsTableCompanion _lessonDtoToCompanion(LessonDto dto) =>
      LessonsTableCompanion(
        id: Value(dto.id),
        chapterId: Value(dto.chapterId),
        courseId: Value.absentIfNull(dto.courseId),
        ancestorChapterIds: Value.absentIfNull(dto.ancestorChapterIds),
        title: Value(dto.title),
        type: Value(dto.type.name),
        duration: Value(dto.duration),
        progressStatus: Value(dto.progressStatus.name),
        isLocked: Value(dto.isLocked),
        orderIndex: Value(dto.orderIndex),
        chapterTitle: Value.absentIfNull(dto.chapterTitle),
        uuid: Value.absentIfNull(dto.uuid),
        contentUrl: Value.absentIfNull(dto.contentUrl),
        subtitle: Value.absentIfNull(dto.subtitle),
        subjectName: Value.absentIfNull(dto.subjectName),
        subjectIndex: Value.absentIfNull(dto.subjectIndex),
        lessonNumber: Value.absentIfNull(dto.lessonNumber),
        totalLessons: Value.absentIfNull(dto.totalLessons),
        bookmarkId: Value(dto.bookmarkId),
        isRunning: Value(dto.isRunning),
        isUpcoming: Value(dto.isUpcoming),
        hasAttempts: Value(dto.hasAttempts),
        image: Value.absentIfNull(dto.image),
        start: Value.absentIfNull(dto.start),
        end: Value.absentIfNull(dto.end),
        hasEnded: Value(dto.hasEnded),
        nextContentId: Value.absentIfNull(dto.nextContentId),
        previousContentId: Value.absentIfNull(dto.previousContentId),
        htmlContent: Value.absentIfNull(dto.htmlContent),
        isDetailFetched: Value(dto.isDetailFetched),
        chatEmbedUrl: Value.absentIfNull(dto.chatEmbedUrl),
        streamStatus: Value.absentIfNull(dto.streamStatus),
        showRecordedVideo: Value(dto.showRecordedVideo),
        liveStreamProvider: Value.absentIfNull(dto.liveStreamProvider),
        conferenceId: Value.absentIfNull(dto.conferenceId),
        password: Value.absentIfNull(dto.password),
        accessToken: Value.absentIfNull(dto.accessToken),
        isScheduled: Value(dto.isScheduled),
        scheduledMessage: Value.absentIfNull(dto.scheduledMessage),
        attemptsUrl: Value.absentIfNull(dto.attemptsUrl),
        slug: Value.absentIfNull(dto.slug),
        description: Value.absentIfNull(dto.description),
        enableTranscript: Value(dto.enableTranscript),
        videoSubtitleUrl: Value.absentIfNull(dto.videoSubtitleUrl),
        isAiEnabled: Value(dto.isAiEnabled),
        canEnableLearnlensAi: Value(dto.canEnableLearnlensAi),
        learnlensAssetId: Value.absentIfNull(dto.learnlensAssetId),
        learnlensAssetStatus: Value.absentIfNull(dto.learnlensAssetStatus),
        aiNotesUrl: Value.absentIfNull(dto.aiNotesUrl),
        lastWatchedDuration: Value.absentIfNull(dto.lastWatchedDuration),
        allowDownload: Value(dto.allowDownload),
        watermarkBeforeDownload: Value(dto.watermarkBeforeDownload),
        transcodingStatus: Value.absentIfNull(dto.transcodingStatus),
        examMetadataJson: Value.absentIfNull(
          dto.exam == null ? null : jsonEncode(dto.exam!.toJson()),
        ),
      );

  LessonType _parseType(String s) {
    try {
      return LessonType.values.byName(s);
    } catch (_) {
      // Compatibility with old DB strings or fuzzy inputs
      if (s.contains('live')) return LessonType.liveStream;
      if (s.contains('notes')) return LessonType.notes;
      if (s.contains('embed')) return LessonType.embedContent;
      if (s.contains('attachment')) return LessonType.attachment;
      if (s.contains('video')) return LessonType.video;
      if (s.contains('pdf')) return LessonType.pdf;
      if (s.contains('test')) return LessonType.test;
      if (s.contains('assessment')) return LessonType.assessment;
      if (s.contains('assignment')) return LessonType.assignment;
      _sentryService
          .captureException(FormatException('Unknown LessonType: $s'));
      return LessonType.unknown;
    }
  }

  LessonProgressStatus _parseStatus(String s) {
    try {
      return LessonProgressStatus.values.byName(s);
    } catch (_) {
      return LessonProgressStatus.values.firstWhere(
        (e) => e.name.toLowerCase() == s.toLowerCase(),
        orElse: () {
          _sentryService.captureException(
              FormatException('Unknown LessonProgressStatus: $s'));
          return LessonProgressStatus.notStarted;
        },
      );
    }
  }
}

/// Controller returned by the repository to encapsulate paginated data fetching and DB watching.
class LessonPaginationController {
  final Stream<List<LessonDto>> lessonsStream;
  final Stream<bool> isLoadingMoreStream;
  final Stream<bool> hasMoreStream;
  final Stream<Object?>? errorStream;
  final VoidCallback fetchNextPage;
  final Future<void> Function() refresh;
  final VoidCallback dispose;

  LessonPaginationController({
    required this.lessonsStream,
    required this.isLoadingMoreStream,
    required this.hasMoreStream,
    this.errorStream,
    required this.fetchNextPage,
    required this.refresh,
    required this.dispose,
  });
}

extension CoursesTableDataX on CoursesTableData {
  static final _examTagPattern = RegExp(r'"\s*exams?\s*"');
  static final _infoTagPattern = RegExp(r'"\s*info\s*"');

  String get devicesStr => (allowedDevices ?? '').toLowerCase();
  String get tagsStr => (tags ?? '').toLowerCase();

  bool get hasMobileAccess => devicesStr.contains('mobile');
  bool get isEmptyTags => tagsStr.isEmpty || tagsStr == '[]';

  bool get isExamCourse => _examTagPattern.hasMatch(tagsStr);

  bool get isInfoCourse => _infoTagPattern.hasMatch(tagsStr);
}
