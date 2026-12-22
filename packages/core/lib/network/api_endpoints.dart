class ApiEndpoints {
  ApiEndpoints._();

  static const String registerDevice = '/api/v2.2/devices/register/';

  static const String instituteSettings = '/api/v2.3/settings/';

  static const String login = '/api/v2.5/auth-token/';
  static const String socialAuth = '/api/v2.2/social-auth/';
  static const String register = '/api/v2.3/register/';
  static const String registrationForm = '/api/v2.3/registration-form/';
  static const String verifyRegistration = '/api/v2.3/verify/';
  static const String generateOtp = '/api/v2.5/auth/generate-otp/';
  static const String verifyOtp = '/api/v2.5/auth/otp-login/';
  static const String logout = '/api/v2.4/auth/logout/';
  static const String logoutDevices = '/api/v2.4/auth/logout_devices/';
  static const String resetPassword = '/api/v2.3/password/reset/';
  static const String presignedSsoUrl = '/api/v2.3/presigned_sso_url/';
  static const String userProfile = '/api/v2.5/me/';
  static const String checkStudentDataPermission =
      '/api/v2.3/me/check_permission/';
  static const String loginActivity = '/api/v2.3/me/login_activity/';
  static const String productCategories = '/api/v2.5/products/categories/';
  static const String products = '/api/v3/products/';
  static String product(String slug) => '/api/v3/products/$slug/';
  static const String createOrder = '/api/v3/orders/';
  static String confirmOrder(int orderId) =>
      '/api/v2.4/orders/$orderId/confirm/';
  static String verifyAppleIap(int orderId) =>
      '/api/v3/orders/$orderId/verify-apple-iap/';
  static const String restoreAppleIap = '/api/v3/orders/restore-apple-iap/';
  static String refreshOrder(String orderId) =>
      '/api/v2.5/orders/$orderId/refresh/';
  static const String payuDynamicHash = '/api/v2.5/payu/dynamic_hash/';
  static String applyCoupon(int orderId) =>
      '/api/v3/orders/$orderId/apply-discount/';
  static const String discountQuote = '/api/v3/orders/discount-quote/';
  static String installmentPlans(String slug) =>
      '/api/v3/products/$slug/installment-plans/';
  static const String courseList = '/api/v3/courses/';
  static String courseDetail(String id) => '/api/v3/courses/$id/';
  static String courseChapters(String id) => '/api/v3/courses/$id/chapters/';
  static String courseContents(String id) => '/api/v3/courses/$id/contents/';
  static String customTestConfig(String id) =>
      '/api/v3/courses/$id/custom-test-config/';
  static String generateCustomExam(String id) =>
      '/api/v3/courses/$id/custom-test/';
  static String customTestHistory(String id) =>
      '/api/v3/courses/$id/custom-test/';
  static String renameCustomTest(String courseId, String customTestId) =>
      '/api/v3/courses/$courseId/custom-test/$customTestId/';
  static String runningContents(String id) =>
      '/api/v2.5/courses/$id/running_contents/';
  static String upcomingContents(String id) =>
      '/api/v2.5/courses/$id/upcoming_contents/';
  static String contentAttempts(String id) =>
      '/api/v2.5/courses/$id/content_attempts/';
  static String chapterContents(String id) =>
      '/api/v2.5/chapters/$id/contents/';
  static String chapterDetail(String slug) => '/api/v2.4/chapters/$slug/';
  static String lessonDetail(String id) => '/api/v2.4/contents/$id/';
  static String lessonAttempts(String id) => '/api/v2.3/contents/$id/attempts/';
  static String markCompleted(String id) =>
      '/api/v2.5/chapter_contents/$id/attempts/';
  static const String updateVideoAttempt =
      '/api/v2.5/chapter_content_attempts/videos/update/';

  /// Note: user_videos is only exposed under v2.4 on the backend (matches Native Android).
  static String userVideo(int id) => '/api/v2.4/user_videos/$id/';
  static const String dashboard = '/api/v3/dashboard/';
  static const String liveClasses = '/api/v3/live-classes/';
  static String liveClassDetail(String id) =>
      '/api/v3/live-classes/contents/$id/';
  static String liveClassLearningSessionDetail(String id) =>
      '/api/v3/live-classes/learning-sessions/$id/';

  // Posts / Announcements
  static const String posts = '/api/v3/posts/';
  static String postDetail(String slug) => '/api/v3/posts/$slug/';
  static const String postCategories = '/api/v2.3/posts/categories/';

  // Student Announcements
  static const String studentAnnouncements = '/api/v3/student-announcements/';
  static String studentAnnouncementDetail(String id) =>
      '/api/v3/student-announcements/${Uri.encodeComponent(id)}/';
  static String studentAnnouncementRead(String id) =>
      '/api/v3/student-announcements/${Uri.encodeComponent(id)}/read/';

  static const String leaderboard = '/api/v2.3/leaderboard/';
  static const String myRank = '/api/v2.3/me/rank/';
  static const String competitorTargets = '/api/v2.3/me/targets/';
  static const String competitorThreats = '/api/v2.3/me/threats/';

  // Exams
  static const String subjectReports =
      '/api/v3/analytics/overall-subject-analytics/';
  static String subjectAnalytics(String attemptId) =>
      '/api/v2.3/attempts/$attemptId/review/subjects/';
  static String contentAttemptEnd(String id) =>
      '/api/v2.3/content_attempts/$id/end/';

  static String solutionsReview(String attemptId) =>
      '/api/v2.2.1/attempts/$attemptId/review/';
  static String reportQuestion(String questionId) =>
      '/api/v2.5/questions/$questionId/reportees/';

  // Exam Routing (v3 and v2.x hardcoded)
  static String examLanguages(String slug) =>
      '/api/v2.3/exams/${Uri.encodeComponent(slug)}/languages/';
  static String translatedAttemptQuestions(String attemptId) =>
      '/api/v2.2/attempts/$attemptId/questions/?page_size=1000';
  static String examQuestions(String attemptId) =>
      '/api/v3/attempts/$attemptId/user_answers/?page_size=1000';
  static String submitAnswer(String attemptId, String questionId) =>
      '/api/v3/attempts/$attemptId/user_answers/$questionId/';
  static String examFileAnswer(String attemptId, String userAnswerId) =>
      '/api/v2.3/attempts/$attemptId/questions/$userAnswerId/';
  static String submitOfflineExamAnswers(String examId) =>
      '/api/v3/exams/$examId/submit-offline-exam-answers/';
  static String offlineExamQuestions(String examId) =>
      '/api/v2.4/exams/$examId/questions/';
  static String startAttempt(String attemptId) =>
      '/api/v2.3/attempts/$attemptId/start/';
  static String endAttempt(String attemptId) =>
      '/api/v2.2/attempts/$attemptId/end/';
  static String attemptPdf(String attemptId) =>
      '/api/v2.5/attempts/$attemptId/pdf/';
  static String reviewAttempt(String attemptId) =>
      '/api/v2.5/attempts/$attemptId/review/';
  static String startSection(String attemptId, String sectionOrder) =>
      '/api/v3/attempts/$attemptId/section/$sectionOrder/start/';
  static String endSection(String attemptId, String sectionOrder) =>
      '/api/v3/attempts/$attemptId/section/$sectionOrder/end/';
  static String heartbeat(String attemptId) =>
      '/api/v2.3/attempts/$attemptId/heartbeat/';
  static String sectionHeartbeat(String attemptId, String sectionOrder) =>
      '/api/v2.3/attempts/$attemptId/section/$sectionOrder/heartbeat/';

  // Forum
  static const String forumCategories = '/api/v2.3/forum/categories/';
  static const String forumThreads = '/api/v2.5/discussions/';
  static String forumThreadDetail(String slug) =>
      '/api/v2.5/discussions/$slug/';
  static String forumComments(int threadId) =>
      '/api/v2.5/discussions/$threadId/comments/';

  // Uploads
  static const String imageUpload = '/api/v2.3/image_upload/';

  // Bookmarks
  static const String bookmarkFolders = '/api/v2.5/folders/';
  static const String createBookmarkFolder = '/api/v3/bookmarks/folders/';
  static String updateBookmarkFolder(String id) => '/api/v2.5/folders/$id/';
  static String deleteBookmarkFolder(String id) => '/api/v2.5/folders/$id/';
  static const String bookmarks = '/api/v3/bookmarks/';
  static const String bookmarksV2_4 = '/api/v2.4/bookmarks/';
  static String deleteBookmark(String id) => '/api/v3/bookmarks/$id/';

  // Helpdesk / Doubts
  static const String helpdeskTopics = '/api/v2.5/helpdesk/topics/';
  static const String helpdeskTickets = '/api/v3/helpdesk/';
  static String helpdeskTicketDetail(String id) => '/api/v3/helpdesk/$id/';
  static String helpdeskTicketFollowup(String id) =>
      '/api/v3/helpdesk/$id/followup/';
  static const String imageUploadV3 = '/api/v3/upload-image/';

  // LearnLens
  static String learnLensChat(String orgUuid, String assetId) =>
      '/api/v2/$orgUuid/assets/$assetId/chat/';
  static String learnLensQuiz(String orgUuid, String assetId) =>
      '/api/v2/$orgUuid/assets/$assetId/quiz/';

  static String createAiSession(int contentId) =>
      '/api/v3/contents/$contentId/ai-sessions/create/';
  static const String genericAiChatSessionCreate =
      '/api/v3/ai-chat/sessions/create/';
}
