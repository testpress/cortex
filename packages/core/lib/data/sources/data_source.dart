import 'dart:io';
import 'package:core/data/data.dart';

/// Abstract data source — implemented by [MockDataSource] and [HttpDataSource].
/// Repositories call these methods to populate the local Drift DB.
abstract class DataSource {
  /// Fetch all courses available to the current user.
  Future<PaginatedResponseDto<CourseDto>> getCourses({
    int page = 1,
    int? pageSize,
    String? search,
    dynamic tags,
    bool? allowCustomTest,
  });

  /// Fetch full metadata for a single course from `/api/v3/courses/{id}/`.
  Future<CourseDto> getCourseDetail(String courseId);

  /// Fetch chapters for a specific course, optionally filtered by parentId.
  Future<List<ChapterDto>> getChapters(String courseId, {String? parentId});

  /// Fetch all chapters for a course tree (unfiltered by parentId).
  Future<List<ChapterDto>> getCourseChapters(String courseId);

  /// Fetch contents for a specific chapter in a course.
  Future<List<LessonDto>> getChapterContents(String courseId, String chapterId);

  /// Fetch full metadata for a single chapter by slug.
  Future<ChapterDto> getChapterDetail(String slug);

  /// Fetch all course contents for a specific course (V3 flat list).
  /// [chapterId] is an optional filter to fetch only a specific branch.
  /// [type] is an optional filter to scope results to a content type (video, assessment, test, etc).
  /// [search] is an optional keyword filter matched against content title.
  /// Returns a Stream to support incremental/paginated updates.
  Stream<CourseCurriculumDto> getCourseContents(
    String courseId, {
    String? chapterId,
    String? type,
    String? search,
  });

  /// Fetch running contents for a specific course.
  Future<CourseCurriculumDto> getRunningContents(
    String courseId, {
    String? chapterId,
  });

  /// Fetch upcoming contents for a specific course.
  Future<CourseCurriculumDto> getUpcomingContents(
    String courseId, {
    String? chapterId,
  });

  /// Fetch content attempts (History) for a specific course.
  Future<CourseCurriculumDto> getContentAttempts(
    String courseId, {
    String? chapterId,
  });

  /// Fetch lessons for a specific chapter (Legacy/Sub-fetch).
  Future<List<LessonDto>> getLessons(String chapterId);

  /// Fetch full metadata for a single lesson from `/api/v2.4/contents/{id}/`.
  Future<LessonDto> getLessonDetail(String lessonId);

  /// Fetch full metadata for a single live class from `/api/v3/live-classes/contents/{id}/`.
  Future<LessonDto> getLiveClassDetail(String id);

  /// Fetch live class schedule with pagination and query parameters.
  Future<PaginatedResponseDto<LiveClassDto>> getLiveClasses({
    int page = 1,
    String? status,
    String? ordering,
    String? listRangeFrom,
    String? listRangeTo,
  });

  /// Fetch all forum categories (global, not course-scoped).
  Future<List<ForumCategoryDto>> getForumCategories();

  /// Fetch paginated global forum threads, optionally filtered by category.
  Future<PaginatedResponseDto<ForumThreadDto>> getForumThreads({
    int page = 1,
    int? categoryId,
    String? searchQuery,
    String? sortString,
    bool? postedByMe,
    bool? commentedByMe,
    bool? likedByMe,
    bool? bookmarkedByMe,
  });

  /// Fetch a single forum thread by slug.
  Future<ForumThreadDto> getForumThread(String slug);

  // ── Forum Comments ─────────────────────────────────────────────────────────

  Future<PaginatedResponseDto<ForumCommentDto>> getForumComments({
    required int threadId,
    int page = 1,
  });

  Future<ForumCommentDto> postForumComment({
    required int threadId,
    required String content,
  });

  Future<ForumThreadDto> postForumThread({
    required String title,
    required String contentHtml,
    required String categorySlug,
    String? courseId,
  });

  Future<String> uploadImage(File file);

  Future<String> uploadFile(File file);

  /// Fetch per-lesson progress for a user.
  Future<List<UserProgressDto>> getUserProgress(String userId);

  /// Fetch product categories for the Store page.
  Future<PaginatedResponseDto<ProductCategoryDto>> getProductCategories({
    int page = 1,
    String? search,
  });

  /// Fetch products for the Store page.
  Future<PaginatedResponseDto<ProductDto>> getProducts({
    int page = 1,
    String? category,
    String? categoryName,
    String? tag,
    String? search,
    bool appleIap = false,
  });

  Future<ProductDto> getProduct(String slug);

  /// Create a draft order for a product
  Future<OrderDto> createOrder(
    String productSlug, {
    int? priceId,
    int? planDetailId,
    int? installmentPlanId,
    String? paymentMethod,
  });

  /// Confirm an order to get payment gateway keys
  Future<OrderDto> confirmOrder(
    int orderId,
    Map<String, dynamic> billingDetails,
  );

  /// Verify an Apple StoreKit 2 JWS transaction and complete the pending order
  Future<OrderDto> verifyAppleIap(
    int orderId, {
    required String signedTransactionInfo,
  });

  /// Restore or recover Apple StoreKit transactions without a pending orderId
  Future<AppleIapRestoreResultDto> restoreAppleIap({
    required List<String> signedTransactions,
  });

  /// Refresh order status after payment completion
  Future<OrderDto> refreshOrderStatus(String orderId);

  /// Generate PayU hash from the backend
  Future<String> generatePayUHash(String hashString);

  /// Apply a coupon to an existing order (pass null or empty string to remove coupon)
  Future<OrderDto> applyCoupon(int orderId, String? couponCode);

  /// Preview a coupon discount quote without creating an order
  Future<DiscountQuoteDto> quoteDiscount({
    required String productSlug,
    required String code,
    int? planDetailId,
  });

  /// Fetch installment plans for a product
  Future<InstallmentPlansResponseDto> getInstallmentPlans(String slug);

  /// Fetch the unified dashboard data.
  Future<DashboardResponseDto> getDashboard({bool appleIap = false});

  /// Fetch leaderboards from `/api/v2.3/leaderboard/` for a specific timeline and page.
  Future<List<LearnerDto>> fetchLeaderboard({
    required LeaderboardTimeline timeline,
    int limit = 10,
    int page = 1,
  });

  /// Fetch the authenticated user's current rank and leaderboard stats.
  Future<LearnerDto> fetchMyRank();

  /// Fetch users strictly ranked above the current user.
  Future<List<LearnerDto>> fetchCompetitorTargets();

  /// Fetch users ranked equal to or below the current user.
  Future<List<LearnerDto>> fetchCompetitorThreats();

  // ── Posts / Announcements ────────────────────────────────────────────────

  /// Fetch a paginated list of posts/announcements.
  Future<PaginatedResponseDto<PostDto>> getPosts({
    int page = 1,
    String? categorySlug,
  });

  /// Fetch a single post/announcement by slug or shortLink code.
  Future<PostDto> getPost(String slug, {bool isShortLink = false});

  /// Fetch a list of post categories.
  Future<List<PostCategoryDto>> getPostCategories();

  /// Fetch paginated student announcements.
  Future<PaginatedResponseDto<AnnouncementSummary>> getStudentAnnouncements({
    int page = 1,
  });

  /// Fetch a single student announcement detail by [id].
  Future<AnnouncementDetail> getStudentAnnouncement(String id);

  /// Mark a student announcement as read by [id].
  Future<void> markStudentAnnouncementRead(String id);

  // ── Exams ───────────────────────────────────────────────────────────────

  /// Fetch the custom test configuration for a specific course.
  Future<CustomTestConfigDto> getCustomTestConfig(String courseId);

  /// Generate a custom exam.
  Future<AttemptDto> generateCustomExam(CustomExamGenerationRequestDto request);

  /// Fetch list of custom test attempts for a course.
  Future<List<CustomExamAttemptDto>> getCustomTestHistory(String courseId);

  /// Rename a custom test attempt title.
  Future<CustomExamAttemptDto> renameCustomTest(
    String courseId,
    String customTestId,
    String title,
  );

  /// Fetch list of historical attempts.
  Future<List<AttemptDto>> getAttempts(String attemptsUrl);

  /// Create a standalone exam attempt
  Future<AttemptDto> createAttempt(
    String attemptsUrl, {
    Map<String, dynamic>? data,
  });

  /// Create a course-linked exam attempt (which tracks course progress)
  Future<AttemptDto> createContentAttempt(
    String contentAttemptsUrl, {
    Map<String, dynamic>? data,
  });

  /// Resume an existing attempt through its v2.3 start endpoint.
  Future<AttemptDto> startAttempt(String attemptId);

  /// Fetches the language codes and titles offered before an attempt starts.
  Future<Map<String, String>> getExamLanguages(String examSlug);

  /// Fetches language variants keyed by the attempt's user answer IDs.
  Future<Map<String, QuestionDto>> getTranslatedAttemptQuestions(
    String attemptId,
  );

  /// Fetch all questions for an attempt using v3 unified endpoint.
  Future<List<QuestionDto>> getQuestions(String attemptId);

  /// Fetches the storage paths for a saved file answer.
  /// Throws [ApiException] when the lookup fails.
  Future<List<String>> getExamFilePaths(String attemptId, String answerId);

  /// Fetch all questions directly for an offline exam using v2.4 endpoint without creating an attempt.
  Future<List<QuestionDto>> getOfflineExamQuestions(String examId);

  /// Submit offline exam answers in bulk.
  Future<void> submitOfflineExamAnswers(
    String examId,
    Map<String, dynamic> payload,
  );

  /// Submit a single answer to the backend.
  Future<QuizReviewResultDto?> submitAnswer(
    String attemptId,
    String questionId,
    AnswerDto answer,
  );

  /// Report a question for errors (e.g. incorrect answer, unclear).
  Future<void> reportQuestion(String questionId, Map<String, dynamic> payload);

  /// Send a heartbeat to maintain the attempt session.
  Future<AttemptDto> sendHeartbeat(String attemptId);

  /// Fetch last watched position from an attempts URL.
  Future<String?> getLastWatchedPosition(String attemptsUrl);

  /// Update video attempt with new time ranges
  Future<void> updateVideoAttempt({
    required int chapterContentId,
    required String lastWatchPosition,
    required List<List<double>> watchedTimeRanges,
  });

  /// Get existing video attempt ID or create a new attempt session if none exists.
  Future<int?> getVideoAttemptId(int chapterContentId);

  /// Update an existing user video attempt with new playback position and watched intervals.
  Future<void> updateUserVideo({
    required int videoAttemptId,
    required String lastPosition,
    required List<List<double>> timeRanges,
  });

  /// End the exam attempt and finalize results.
  Future<AttemptDto> endExam(String attemptId, {bool isContentExam = false});

  /// Trigger generation/emailing of the review PDF for a completed attempt.
  Future<void> triggerAttemptPdf(String attemptId);

  /// Fetch all review items / solution details for an attempt.
  Future<List<ReviewItemDto>> getReviewItems(String reviewUrl);

  /// Fetch subject-wise analytics for a specific attempt.
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(String analyticsUrl);

  /// Fetch subject analytics for the root dashboard screen or nested subtopics.
  Future<PaginatedResponseDto<SubjectAnalyticsDto>> getAnalyticsData({
    int page = 1,
    int? parentId,
  });

  /// Start an attempt section.
  Future<SectionDto> startSection(String attemptId, String sectionOrder);

  /// End an attempt section.
  Future<SectionDto> endSection(String attemptId, String sectionOrder);

  /// Fetch the authenticated user's profile.
  Future<UserDto> getProfile();

  /// Update the authenticated user's profile with the given fields (supports multipart image updates).
  Future<UserDto> updateProfile(Map<String, dynamic> data);

  /// Fetch the authenticated user's login activity.
  Future<PaginatedLoginActivityDto> getLoginActivity({int page = 1});

  /// Generates a presigned SSO URL path for authenticated web content loading.
  Future<String> getPresignedSsoUrl();

  /// Register the FCM device token on the server.
  Future<void> registerDeviceToken({
    required String token,
    required String hardwareId,
  });

  /// Fetch personal doubts for the current user.
  Future<PaginatedResponseDto<DoubtDto>> getDoubts({
    int page = 1,
    String? searchQuery,
    int? chapterContentId,
    String? queryType,
  });

  /// Fetch the detail for a specific doubt, including its replies.
  /// Returns both the [DoubtDto] (with fresh status/content) and its [DoubtReplyDto] list.
  Future<({DoubtDto doubt, List<DoubtReplyDto> replies})> getDoubtReplies(
    String doubtId,
  );

  /// Fetch dynamic doubt categories/topics hierarchy.
  Future<List<DoubtTopicDto>> getDoubtTopics({int? parentId});

  /// Create a new doubt on the server.
  Future<DoubtDto> createDoubt({
    required String title,
    required String description,
    int? topicId,
    int? chapterContentId,
    int? questionId,
    int? queryType,
  });

  /// Post a reply comment to a doubt, optionally resolving or closing it.
  Future<DoubtReplyDto> postDoubtReply({
    required String doubtId,
    String? comment,
    bool? shouldClose,
  });

  /// Upload an image specifically for doubts attachments storage.
  Future<String> uploadDoubtImage(File file, {int? ticketId});

  /// Mark a lesson as completed on the server.
  Future<void> markLessonCompleted(String lessonId);

  /// Directly downloads a file to the [savePath].
  Future<void> downloadFile({
    required String url,
    required String savePath,
    void Function(int count, int total)? onReceiveProgress,
    dynamic cancelToken,
    bool requireAuth = true,
  });

  // ── Bookmarks ───────────────────────────────────────────────────────────

  /// Fetch user's bookmark folders.
  Future<List<BookmarkFolderDto>> getBookmarkFolders();

  /// Fetch a paginated list of bookmarks (v2.4).
  Future<PaginatedResponseDto<BookmarkDto>> getBookmarks({
    int page = 1,
    String? folder,
    String? order,
    String? filter,
  });

  /// Create a new bookmark folder.
  Future<BookmarkFolderDto> createBookmarkFolder(String name);

  /// Update an existing bookmark folder.
  Future<BookmarkFolderDto> updateBookmarkFolder(int id, String name);

  /// Delete an existing bookmark folder.
  Future<void> deleteBookmarkFolder(int id);

  /// Create a new bookmark for a lesson.
  Future<BookmarkDto> createBookmark({
    required String category,
    required int lessonId,
    String? folder,
    String? bookmarkType,
  });

  /// Delete a bookmark by its server-side ID.
  Future<void> deleteBookmark(String bookmarkId);

  // ── Question of the Day ──────────────────────────────────────────────────

  /// Fetch the list of daily questions.
  Future<List<QotdDto>> getQotdQuestions();

  /// Submit an answer to a specific QOTD.
  Future<QotdSubmitResponseDto> submitQotdAttempt(
    int questionId,
    List<int> optionIds,
  );

  /// Fetch overall QOTD statistics/summary.
  Future<QotdSummaryDto> getQotdSummary();
}

extension ExamLanguageDiscovery on DataSource {
  Future<Map<String, String>> discoverExamLanguages(
    ExamDto? exam, {
    String? fallbackSlug,
  }) async {
    final slug = exam?.slug ?? fallbackSlug;
    final known = exam?.languages ?? const <String, String>{};
    if (slug == null || slug.isEmpty || known.length > 1) return known;
    try {
      return {
        ...known,
        ...await getExamLanguages(slug).timeout(const Duration(seconds: 10)),
      };
    } on ApiException catch (error) {
      if (error.type == ApiErrorType.notFound) return known;
      rethrow;
    }
  }
}
