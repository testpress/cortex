import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:core/data/data.dart';
import '../../network/network_utils.dart';
import 'curriculum_parser.dart';
import 'live_session_routing_cache.dart';

/// HTTP data source stub — to be implemented when a real backend is available.
/// All methods throw [UnimplementedError] to surface accidental usage in tests.
///
/// Activate via: flutter run --dart-define=USE_MOCK=false
class HttpDataSource implements DataSource {
  final Dio _dio;
  final LiveSessionRoutingCache _liveSessionCache;

  HttpDataSource({required Dio dio, LiveSessionRoutingCache? liveSessionCache})
    : _dio = dio,
      _liveSessionCache = liveSessionCache ?? LiveSessionRoutingCache();

  @override
  Future<PaginatedResponseDto<CourseDto>> getCourses({
    int page = 1,
    int? pageSize,
    String? search,
    dynamic tags,
    bool? allowCustomTest,
  }) async {
    try {
      return await performNetworkRequest(
        _dio.get(
          ApiEndpoints.courseList,
          queryParameters: {
            'page': page,
            'page_size': ?pageSize,
            if (search != null && search.isNotEmpty) 'q': search,
            'tags': tags,
            if (allowCustomTest != null)
              'allow_custom_test': allowCustomTest.toString(),
          },
        ),
        fromJson: CourseDto.fromListResponse,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404 && page > 1) {
        // A 404 on a paginated request (page > 1) typically means the total
        // number of items shrunk. We return an empty response to cleanly
        // terminate the pagination (hasMore: false) without throwing an error.
        // We do NOT swallow 404s on page 1, as that would trigger DB wipe logic.
        return PaginatedResponseDto<CourseDto>(
          count: 0,
          next: null,
          previous: null,
          results: [],
        );
      }
      rethrow;
    }
  }

  @override
  Future<CourseDto> getCourseDetail(String courseId) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.courseDetail(courseId)),
      fromJson: CourseDto.fromJson,
    );
  }

  @override
  Future<Map<String, String>> getExamLanguages(String examSlug) =>
      performNetworkRequest(
        _dio.get(ApiEndpoints.examLanguages(examSlug)),
        fromJson: (json) => ExamDto.parseLanguages(json['results']),
      );

  @override
  Future<Map<String, QuestionDto>> getTranslatedAttemptQuestions(
    String attemptId,
  ) async {
    final endpoint = ApiEndpoints.translatedAttemptQuestions(attemptId);
    final attemptUri = _dio.options.baseUrl.isEmpty
        ? Uri.parse(endpoint)
        : Uri.parse(_dio.options.baseUrl).resolve(endpoint);
    final questions = <String, QuestionDto>{};
    final visited = <Uri>{};
    Uri? page = attemptUri;
    while (page != null && visited.add(page)) {
      final response = await performNetworkRequest<Map<String, dynamic>>(
        _dio.get(page.toString()),
        fromJson: (json) => json as Map<String, dynamic>,
      );
      for (final row in (response['results'] as List? ?? const [])) {
        if (row is Map &&
            row['id'] != null &&
            row['question'] is Map<String, dynamic>) {
          questions[row['id'].toString()] = QuestionDto.fromJson(
            row['question'],
          );
        }
      }
      final next = response['next'] as String?;
      page = next == null ? null : attemptUri.resolve(next);
      if (page != null &&
          (page.scheme != attemptUri.scheme ||
              page.authority != attemptUri.authority)) {
        break;
      }
    }
    return questions;
  }

  @override
  Future<List<QuestionDto>> getQuestions(String attemptId) async {
    final responseData = await performNetworkRequest<Map<String, dynamic>>(
      _dio.get(ApiEndpoints.examQuestions(attemptId)),
      fromJson: (json) => json as Map<String, dynamic>,
    );

    final questions = QuestionDto.parseV3List(responseData);
    return Future.wait(
      questions.map((question) async {
        if (question.type != 'fileUpload') return question;
        try {
          final files = await getExamFilePaths(attemptId, question.id);
          return question.copyWith(files: files);
        } on ApiException {
          // A null file list means the saved attachments are still unknown.
          return question;
        }
      }),
    );
  }

  @override
  Future<List<QuestionDto>> getOfflineExamQuestions(String examId) async {
    final String initialUrl = ApiEndpoints.offlineExamQuestions(examId);
    String? nextUrl = initialUrl;

    final List<QuestionDto> allQuestions = [];

    while (nextUrl != null) {
      final response = await performNetworkRequest<OfflineQuestionsResponseDto>(
        _dio.get(nextUrl),
        fromJson: (json) => OfflineQuestionsResponseDto.fromJson(json),
      );

      allQuestions.addAll(response.questions);

      final next = response.nextUrl;
      if (next != null && !next.startsWith('http')) {
        nextUrl = '${AppConfig.apiBaseUrl}$next';
      } else {
        nextUrl = next;
      }
    }

    return allQuestions;
  }

  @override
  Future<List<ChapterDto>> getChapters(
    String courseId, {
    String? parentId,
  }) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.courseChapters(courseId),
        queryParameters: {'parent_id': parentId ?? 'null'},
      ),
      fromJson: (data) {
        final results = data['results'] as Map<String, dynamic>?;
        final chaptersList = results?['chapters'] as List<dynamic>?;

        return chaptersList
                ?.map((e) => ChapterDto.fromJson(e as Map<String, dynamic>))
                .toList() ??
            [];
      },
    );
  }

  @override
  Future<List<ChapterDto>> getCourseChapters(String courseId) {
    return _getCourseChaptersRecursively(courseId, parentId: null);
  }

  Future<List<ChapterDto>> _getCourseChaptersRecursively(
    String courseId, {
    String? parentId,
    Set<String>? expandedFolderIds,
  }) async {
    final expanded = expandedFolderIds ?? <String>{};
    final chapters = await getChapters(courseId, parentId: parentId);
    final allChapters = <ChapterDto>[...chapters];

    final nonLeafChapters = chapters
        .where((chapter) => !chapter.isLeaf && expanded.add(chapter.id))
        .toList();

    if (nonLeafChapters.isNotEmpty) {
      final childrenLists = await Future.wait(
        nonLeafChapters.map(
          (chapter) => _getCourseChaptersRecursively(
            courseId,
            parentId: chapter.id,
            expandedFolderIds: expanded,
          ),
        ),
      );

      for (final children in childrenLists) {
        allChapters.addAll(children);
      }
    }

    return allChapters;
  }

  @override
  Future<List<LessonDto>> getChapterContents(
    String courseId,
    String chapterId,
  ) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.courseContents(courseId),
        queryParameters: {'chapter': chapterId},
      ),
      fromJson: (data) =>
          CurriculumParser.mapLessons(data, chapterId: chapterId),
    );
  }

  @override
  Future<ChapterDto> getChapterDetail(String slug) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.chapterDetail(slug)),
      fromJson: ChapterDto.fromJson,
    );
  }

  @override
  Stream<CourseCurriculumDto> getCourseContents(
    String courseId, {
    String? chapterId,
    String? type,
    String? search,
  }) async* {
    final String initialUrl = ApiEndpoints.courseContents(courseId);
    String? nextUrl = initialUrl;
    final Map<String, dynamic> queryParameters = {};
    if (chapterId != null) queryParameters['chapter'] = chapterId;
    if (type != null) queryParameters['type'] = type;
    final trimmedSearch = search?.trim();
    if (trimmedSearch != null && trimmedSearch.isNotEmpty) {
      queryParameters['search'] = trimmedSearch;
    }

    while (nextUrl != null) {
      final responseData = await performNetworkRequest(
        _dio.get(
          nextUrl,
          queryParameters: nextUrl == initialUrl ? queryParameters : null,
        ),
        fromJson: (data) => data,
      );

      final curriculum = CurriculumParser.parseFullCurriculum(responseData);
      yield curriculum;

      // Extract next page URL, handling both absolute and relative paths.
      final next = responseData['next'] as String?;
      if (next != null && !next.startsWith('http')) {
        nextUrl = '${AppConfig.apiBaseUrl}$next';
      } else {
        nextUrl = next;
      }
    }
  }

  @override
  Future<CourseCurriculumDto> getRunningContents(
    String courseId, {
    String? chapterId,
  }) async {
    return _fetchFullCurriculum(
      ApiEndpoints.runningContents(courseId),
      queryParameters: {'chapter': chapterId},
    );
  }

  @override
  Future<CourseCurriculumDto> getUpcomingContents(
    String courseId, {
    String? chapterId,
  }) async {
    return _fetchFullCurriculum(
      ApiEndpoints.upcomingContents(courseId),
      queryParameters: {'chapter': chapterId},
    );
  }

  @override
  Future<CourseCurriculumDto> getContentAttempts(
    String courseId, {
    String? chapterId,
  }) async {
    return _fetchFullCurriculum(
      ApiEndpoints.contentAttempts(courseId),
      queryParameters: {'chapter': chapterId},
    );
  }

  /// Helper to fetch and merge all pages of a curriculum endpoint into a single DTO.
  Future<CourseCurriculumDto> _fetchFullCurriculum(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final List<LessonDto> lessons = [];
    final List<ChapterDto> chapters = [];
    String? nextUrl = url;

    while (nextUrl != null) {
      final responseData = await performNetworkRequest(
        _dio.get(
          nextUrl,
          queryParameters: nextUrl == url ? queryParameters : null,
        ),
        fromJson: (data) => data,
      );

      final curriculum = CurriculumParser.parseFullCurriculum(responseData);
      lessons.addAll(curriculum.lessons);
      chapters.addAll(curriculum.chapters);

      final next = responseData['next'] as String?;
      if (next != null && !next.startsWith('http')) {
        nextUrl = '${AppConfig.apiBaseUrl}$next';
      } else {
        nextUrl = next;
      }
    }

    return CourseCurriculumDto(lessons: lessons, chapters: chapters);
  }

  @override
  Future<List<LessonDto>> getLessons(String chapterId) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.chapterContents(chapterId)),
      fromJson: (data) =>
          CurriculumParser.mapLessons(data, chapterId: chapterId),
    );
  }

  @override
  Future<LessonDto> getLessonDetail(String lessonId) async {
    try {
      return await performNetworkRequest(
        _dio.get(ApiEndpoints.lessonDetail(lessonId)),
        fromJson: LessonDto.fromJson,
      );
    } on ApiException catch (e) {
      final data = e.data;
      if (data is Map<String, dynamic> && data['error_code'] == 'scheduled') {
        return LessonDto.fromJson(data);
      }
      rethrow;
    }
  }

  Future<LessonDto> _fetchLiveClassDetail(String uri) async {
    try {
      return await performNetworkRequest(
        _dio.get(uri),
        fromJson: LessonDto.fromJson,
      );
    } on ApiException catch (e) {
      final data = e.data;
      if (data is Map<String, dynamic> && data['error_code'] == 'scheduled') {
        return LessonDto.fromJson(data);
      }
      rethrow;
    }
  }

  @override
  Future<LessonDto> getLiveClassDetail(String id) async {
    if (_liveSessionCache.isKnownOneOnOne(id)) {
      return _fetchLiveClassDetail(
        ApiEndpoints.liveClassLearningSessionDetail(id),
      );
    }

    try {
      return await _fetchLiveClassDetail(ApiEndpoints.liveClassDetail(id));
    } on ApiException catch (originalError) {
      final isNotFound =
          originalError.statusCode == 404 ||
          originalError.type == ApiErrorType.notFound;

      if (isNotFound && !_liveSessionCache.isNonexistent(id)) {
        try {
          final result = await _fetchLiveClassDetail(
            ApiEndpoints.liveClassLearningSessionDetail(id),
          );
          _liveSessionCache.markOneOnOne(id);
          return result;
        } on ApiException catch (fallbackError) {
          if (fallbackError.statusCode == 404 ||
              fallbackError.type == ApiErrorType.notFound) {
            _liveSessionCache.markNonexistent(id);
            throw originalError;
          }
          rethrow;
        }
      }
      rethrow;
    }
  }

  @override
  Future<PaginatedResponseDto<LiveClassDto>> getLiveClasses({
    int page = 1,
    String? status,
    String? ordering,
    String? listRangeFrom,
    String? listRangeTo,
  }) async {
    final response = await performNetworkRequest(
      _dio.get(
        ApiEndpoints.liveClasses,
        queryParameters: {
          'page': page,
          if (status != null && status.isNotEmpty) 'status': status,
          if (ordering != null && ordering.isNotEmpty) 'ordering': ordering,
          if (listRangeFrom != null && listRangeFrom.isNotEmpty)
            'list_range__from': listRangeFrom,
          if (listRangeTo != null && listRangeTo.isNotEmpty)
            'list_range_to': listRangeTo,
        },
      ),
      fromJson: LiveClassDto.fromListResponse,
    );

    for (final item in response.results) {
      if (item.isOneOnOne) {
        _liveSessionCache.markOneOnOne(item.id);
      }
    }

    return response;
  }

  @override
  Future<List<ForumCategoryDto>> getForumCategories() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.forumCategories),
      fromJson: (data) {
        final results = data['results'] as List<dynamic>? ?? [];
        return results
            .map((e) => ForumCategoryDto.fromJson(e as Map<String, dynamic>))
            .toList();
      },
    );
  }

  @override
  Future<PaginatedResponseDto<ForumThreadDto>> getForumThreads({
    int page = 1,
    int? categoryId,
    String? searchQuery,
    String? sortString,
    bool? postedByMe,
    bool? commentedByMe,
    bool? likedByMe,
    bool? bookmarkedByMe,
  }) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.forumThreads,
        queryParameters: {
          'page': page,
          'category': ?categoryId,
          if (searchQuery != null && searchQuery.isNotEmpty)
            'search': searchQuery,
          'sort': ?sortString,
          'posted_by_me': ?postedByMe,
          'commented_by_me': ?commentedByMe,
          'liked_by_me': ?likedByMe,
          'bookmarked_by_me': ?bookmarkedByMe,
        },
      ),
      fromJson: (json) => PaginatedResponseDto<ForumThreadDto>.fromJson(
        json,
        (item) => ForumThreadDto.fromJson(item),
      ),
    );
  }

  @override
  Future<ForumThreadDto> getForumThread(String slug) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.forumThreadDetail(slug)),
      fromJson: (data) => ForumThreadDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<PaginatedResponseDto<ForumCommentDto>> getForumComments({
    required int threadId,
    int page = 1,
  }) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.forumComments(threadId),
        queryParameters: {'page': page, 'o': '-created'},
      ),
      fromJson: (json) => PaginatedResponseDto<ForumCommentDto>.fromJson(
        json,
        (item) => ForumCommentDto.fromJson(item),
      ),
    );
  }

  @override
  Future<ForumCommentDto> postForumComment({
    required int threadId,
    required String content,
  }) async {
    return performNetworkRequest(
      _dio.post(
        ApiEndpoints.forumComments(threadId),
        data: {'comment': content},
      ),
      fromJson: (json) => ForumCommentDto.fromJson(json),
    );
  }

  @override
  Future<String> uploadImage(File file) async {
    final fileName = file.path.split('/').last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
    });

    return performNetworkRequest(
      _dio.post(ApiEndpoints.imageUpload, data: formData),
      fromJson: (json) => json['url'] as String,
    );
  }

  // Reuses ApiEndpoints.imageUpload as a fallback because the backend lacks a separate generic uploader route.
  // Keeping uploadFile as a separate signature decouples client logic if endpoints are split in the future.
  @override
  Future<String> uploadFile(File file) async {
    final fileName = file.path.split('/').last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(file.path, filename: fileName),
    });

    return performNetworkRequest(
      _dio.post(ApiEndpoints.imageUpload, data: formData),
      fromJson: (json) => json['url'] as String,
    );
  }

  @override
  Future<ForumThreadDto> postForumThread({
    required String title,
    required String contentHtml,
    required String categorySlug,
    String? courseId,
  }) async {
    return performNetworkRequest(
      _dio.post(
        ApiEndpoints.forumThreads,
        data: {
          'title': title,
          'content_html': contentHtml,
          'category': categorySlug,
          'course_id': ?courseId,
        },
      ),
      fromJson: (json) => ForumThreadDto.fromJson(json),
    );
  }

  // TODO: Implement user progress retrieval (Deferred to follow-up feature ticket)
  @override
  Future<List<UserProgressDto>> getUserProgress(String userId) =>
      throw UnimplementedError(
        'HttpDataSource.getUserProgress is not yet implemented.',
      );

  @override
  Future<PaginatedResponseDto<ProductCategoryDto>> getProductCategories({
    int page = 1,
    String? search,
  }) async {
    final queryParameters = <String, dynamic>{'page': page};
    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.productCategories,
        queryParameters: queryParameters,
      ),
      fromJson: (data) => PaginatedResponseDto<ProductCategoryDto>.fromJson(
        data,
        (json) => ProductCategoryDto.fromJson(json),
      ),
    );
  }

  @override
  Future<PaginatedResponseDto<ProductDto>> getProducts({
    int page = 1,
    String? category,
    String? categoryName,
    String? tag,
    String? search,
    bool appleIap = false,
  }) async {
    final queryParameters = <String, dynamic>{'page': page};
    if (category != null && category.isNotEmpty) {
      queryParameters['category'] = category;
    }
    if (categoryName != null && categoryName.isNotEmpty) {
      queryParameters['category_name'] = categoryName;
    }
    if (tag != null && tag.isNotEmpty) {
      queryParameters['tag'] = tag;
    }
    if (search != null && search.isNotEmpty) {
      queryParameters['search'] = search;
    }
    if (appleIap) {
      queryParameters['apple_iap'] = 'true';
    }

    return performNetworkRequest(
      _dio.get(ApiEndpoints.products, queryParameters: queryParameters),
      fromJson: (data) =>
          StoreProductsResponseDto.fromJson(data).toPaginatedResponse(),
    );
  }

  @override
  Future<ProductDto> getProduct(String slug) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.product(slug)),
      fromJson: (data) => ProductDto.fromJson(data),
    );
  }

  @override
  Future<OrderDto> createOrder(
    String productSlug, {
    int? priceId,
    int? planDetailId,
    int? installmentPlanId,
    String? paymentMethod,
    Map<String, Object?>? customFields,
    Map<String, CustomFormUpload>? customFieldFiles,
  }) async {
    final orderItems = [
      {'product': productSlug, 'quantity': 1, 'price': ?priceId},
    ];
    final hasFiles = customFieldFiles != null && customFieldFiles.isNotEmpty;
    final Object requestData;
    if (hasFiles) {
      final formMap = <String, dynamic>{
        'order_items': jsonEncode(orderItems),
        'plan_detail_id': ?planDetailId,
        'installment_plan_id': ?installmentPlanId,
        'payment_method': ?paymentMethod,
        'custom_fields': jsonEncode(customFields ?? const <String, Object?>{}),
        for (final entry in customFieldFiles.entries)
          entry.key: MultipartFile.fromBytes(
            entry.value.bytes,
            filename: entry.value.name,
          ),
      };
      requestData = FormData.fromMap(formMap);
    } else {
      requestData = <String, dynamic>{
        'order_items': orderItems,
        'plan_detail_id': ?planDetailId,
        'installment_plan_id': ?installmentPlanId,
        'payment_method': ?paymentMethod,
        'custom_fields': ?customFields,
      };
    }
    return performNetworkRequest(
      _dio.post(ApiEndpoints.createOrder, data: requestData),
      fromJson: (data) => OrderDto.fromJson(data),
    );
  }

  @override
  Future<OrderDto> confirmOrder(
    int orderId,
    Map<String, dynamic> billingDetails,
  ) async {
    return performNetworkRequest(
      _dio.put(ApiEndpoints.confirmOrder(orderId), data: billingDetails),
      fromJson: (data) => OrderDto.fromJson(data),
    );
  }

  @override
  Future<OrderDto> verifyAppleIap(
    int orderId, {
    required String signedTransactionInfo,
  }) async {
    return performNetworkRequest(
      _dio.post(
        ApiEndpoints.verifyAppleIap(orderId),
        data: {'signed_transaction_info': signedTransactionInfo},
      ),
      fromJson: (data) => OrderDto.fromJson(data),
    );
  }

  @override
  Future<AppleIapRestoreResultDto> restoreAppleIap({
    required List<String> signedTransactions,
  }) async {
    return performNetworkRequest(
      _dio.post(
        ApiEndpoints.restoreAppleIap,
        data: {'signed_transactions': signedTransactions},
      ),
      fromJson: (data) => AppleIapRestoreResultDto.fromJson(data),
    );
  }

  @override
  Future<OrderDto> refreshOrderStatus(String orderId) async {
    return performNetworkRequest(
      _dio.post(ApiEndpoints.refreshOrder(orderId)),
      fromJson: (data) => OrderDto.fromJson(data),
    );
  }

  @override
  Future<String> generatePayUHash(String hashString) async {
    return performNetworkRequest(
      _dio.post(ApiEndpoints.payuDynamicHash, data: {'data': hashString}),
      fromJson: (data) => data['hash'] as String,
    );
  }

  @override
  Future<OrderDto> applyCoupon(int orderId, String? couponCode) async {
    return performNetworkRequest(
      _dio.patch(ApiEndpoints.applyCoupon(orderId), data: {'code': couponCode}),
      fromJson: (data) => OrderDto.fromJson(data),
    );
  }

  @override
  Future<DiscountQuoteDto> quoteDiscount({
    required String productSlug,
    required String code,
    int? planDetailId,
  }) async {
    final data = <String, dynamic>{
      'product': productSlug,
      'code': code,
      'plan_detail_id': ?planDetailId,
    };
    return performNetworkRequest(
      _dio.post(ApiEndpoints.discountQuote, data: data),
      fromJson: (json) => DiscountQuoteDto.fromJson(json),
    );
  }

  @override
  Future<InstallmentPlansResponseDto> getInstallmentPlans(String slug) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.installmentPlans(slug)),
      fromJson: (data) => InstallmentPlansResponseDto.fromJson(data),
    );
  }

  @override
  Future<DashboardResponseDto> getDashboard({bool appleIap = false}) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.dashboard,
        queryParameters: appleIap ? const {'apple_iap': 'true'} : null,
      ),
      fromJson: (data) =>
          DashboardResponseDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<List<LearnerDto>> fetchLeaderboard({
    required LeaderboardTimeline timeline,
    int limit = 10,
    int page = 1,
  }) async {
    final Map<String, dynamic> params = {'limit': limit, 'page': page};
    final timelineStr = timeline.timelineQuery;
    if (timelineStr != null) {
      params['timeline'] = timelineStr;
    }

    return performNetworkRequest(
      _dio.get(ApiEndpoints.leaderboard, queryParameters: params),
      fromJson: (data) {
        final results = data['results'] as List<dynamic>?;
        if (results == null) return [];
        final learners = <LearnerDto>[];
        for (var i = 0; i < results.length; i++) {
          final calculatedRank = (page - 1) * limit + i + 1;
          learners.add(
            LearnerDto.fromJson(
              results[i] as Map<String, dynamic>,
              calculatedRank,
            ),
          );
        }
        return learners;
      },
    );
  }

  @override
  Future<LearnerDto> fetchMyRank() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.myRank),
      fromJson: (data) => LearnerDto.fromJson(
        data as Map<String, dynamic>,
        data['rank'] as int? ?? 0,
      ),
    );
  }

  @override
  Future<List<LearnerDto>> fetchCompetitorTargets() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.competitorTargets),
      fromJson: (data) {
        final list = data is List ? data : (data['results'] as List? ?? []);
        return list
            .map((e) => LearnerDto.fromJson(e as Map<String, dynamic>, 0))
            .toList();
      },
    );
  }

  @override
  Future<List<LearnerDto>> fetchCompetitorThreats() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.competitorThreats),
      fromJson: (data) {
        final list = data is List ? data : (data['results'] as List? ?? []);
        return list
            .map((e) => LearnerDto.fromJson(e as Map<String, dynamic>, 0))
            .toList();
      },
    );
  }

  // ── Posts / Announcements ────────────────────────────────────────────────

  @override
  Future<PaginatedResponseDto<PostDto>> getPosts({
    int page = 1,
    String? categorySlug,
  }) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.posts,
        queryParameters: {
          'ordering': '-published_date',
          'page': page,
          if (categorySlug != null && categorySlug.isNotEmpty)
            'category': categorySlug,
        },
      ),
      fromJson: (data) =>
          PostDto.fromListResponse(data as Map<String, dynamic>),
    );
  }

  @override
  Future<PostDto> getPost(String slug, {bool isShortLink = false}) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.postDetail(slug),
        queryParameters: isShortLink ? {'short_link': 'true'} : null,
      ),
      fromJson: (data) => PostDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<List<PostCategoryDto>> getPostCategories() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.postCategories),
      fromJson: (data) {
        List<dynamic> list;
        if (data is Map<String, dynamic> && data['results'] is List) {
          list = data['results'] as List<dynamic>;
        } else if (data is List<dynamic>) {
          list = data;
        } else {
          list = [];
        }
        return list
            .whereType<Map<String, dynamic>>()
            .map(PostCategoryDto.fromJson)
            .toList();
      },
    );
  }

  @override
  Future<PaginatedLoginActivityDto> getLoginActivity({int page = 1}) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.loginActivity, queryParameters: {'page': page}),
      fromJson: (data) =>
          PaginatedLoginActivityDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<String> getPresignedSsoUrl() async {
    return performNetworkRequest(
      _dio.post(ApiEndpoints.presignedSsoUrl),
      fromJson: (data) {
        if (data is Map<String, dynamic> && data['sso_url'] != null) {
          return data['sso_url'] as String;
        }
        throw const FormatException('Invalid SSO URL response');
      },
    );
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String hardwareId,
  }) async {
    await performNetworkRequest(
      _dio.post(
        ApiEndpoints.registerDevice,
        data: {'registration_id': token, 'device_id': hardwareId},
      ),
      fromJson: (_) => null,
    );
  }

  @override
  Future<UserDto> getProfile() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.userProfile),
      fromJson: UserDto.fromJson,
    );
  }

  @override
  Future<UserDto> updateProfile(Map<String, dynamic> data) async {
    final dynamic body;
    // If the data contains a 'photo' key with a file path, we use FormData for multipart upload
    if (data.containsKey('photo') && data['photo'] is String) {
      final map = Map<String, dynamic>.from(data);
      map['photo'] = await MultipartFile.fromFile(
        map['photo'] as String,
        filename: 'profile_image.jpg',
      );
      body = FormData.fromMap(map);
    } else {
      body = data;
    }

    return performNetworkRequest(
      _dio.patch(ApiEndpoints.userProfile, data: body),
      fromJson: UserDto.fromJson,
    );
  }

  @override
  Future<PaginatedResponseDto<DoubtDto>> getDoubts({
    int page = 1,
    String? searchQuery,
    int? chapterContentId,
    String? queryType,
  }) async {
    final queryParameters = <String, dynamic>{'page': page};
    if (searchQuery != null && searchQuery.isNotEmpty) {
      queryParameters['search'] = searchQuery;
    }
    if (chapterContentId != null) {
      queryParameters['chapter_content_id'] = chapterContentId;
    }
    if (queryType != null) {
      queryParameters['query_type'] = queryType;
    }

    return performNetworkRequest(
      _dio.get(ApiEndpoints.helpdeskTickets, queryParameters: queryParameters),
      fromJson: (data) =>
          DoubtDto.fromListResponse(data as Map<String, dynamic>),
    );
  }

  @override
  Future<({DoubtDto doubt, List<DoubtReplyDto> replies})> getDoubtReplies(
    String doubtId,
  ) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.helpdeskTicketDetail(doubtId)),
      fromJson: (data) {
        final map = data as Map<String, dynamic>;
        return (
          doubt: DoubtDto.fromDetailJson(map),
          replies: DoubtReplyDto.fromDetailResponse(map, doubtId),
        );
      },
    );
  }

  @override
  Future<List<DoubtTopicDto>> getDoubtTopics({int? parentId}) async {
    return performNetworkRequest(
      _dio.get(
        ApiEndpoints.helpdeskTopics,
        queryParameters: parentId != null ? {'parent_id': parentId} : null,
      ),
      fromJson: DoubtTopicDto.fromListResponse,
    );
  }

  @override
  Future<DoubtDto> createDoubt({
    required String title,
    required String description,
    int? topicId,
    int? chapterContentId,
    int? questionId,
    int? queryType,
  }) async {
    final Map<String, dynamic> body = {
      'title': title,
      'description': description,
    };
    if (topicId != null) body['topic'] = topicId;
    if (chapterContentId != null) body['chapter_content'] = chapterContentId;
    if (questionId != null) body['question'] = questionId;
    if (queryType != null) body['query_type'] = queryType;

    return performNetworkRequest(
      _dio.post(ApiEndpoints.helpdeskTickets, data: body),
      fromJson: (data) => DoubtDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<DoubtReplyDto> postDoubtReply({
    required String doubtId,
    String? comment,
    bool? shouldClose,
  }) async {
    final Map<String, dynamic> body = {};
    if (comment != null) body['comment'] = comment;
    if (shouldClose != null) body['should_close'] = shouldClose;

    return performNetworkRequest(
      _dio.post(ApiEndpoints.helpdeskTicketFollowup(doubtId), data: body),
      fromJson: (data) =>
          DoubtReplyDto.fromJson(data as Map<String, dynamic>, doubtId),
    );
  }

  @override
  Future<String> uploadDoubtImage(File file, {int? ticketId}) async {
    final fileName = file.path.split('/').last;
    final Map<String, dynamic> map = {
      'image': await MultipartFile.fromFile(file.path, filename: fileName),
      'uploaded_for': 'doubts',
    };
    if (ticketId != null) {
      map['uploaded_for_object_id'] = ticketId;
    }
    final formData = FormData.fromMap(map);

    return performNetworkRequest(
      _dio.post(ApiEndpoints.imageUploadV3, data: formData),
      fromJson: (json) => json['url'] as String,
    );
  }

  @override
  Future<void> markLessonCompleted(String lessonId) async {
    await performNetworkRequest(
      _dio.post(ApiEndpoints.markCompleted(lessonId)),
      fromJson: (data) => null,
    );
  }

  // --- Exam Attendance ---

  @override
  Future<SectionDto> endSection(String attemptId, String sectionOrder) async {
    return performNetworkRequest(
      _dio.put(ApiEndpoints.endSection(attemptId, sectionOrder)),
      fromJson: SectionDto.fromJson,
    );
  }

  @override
  Future<SectionDto> startSection(String attemptId, String sectionOrder) async {
    return performNetworkRequest(
      _dio.put(ApiEndpoints.startSection(attemptId, sectionOrder)),
      fromJson: SectionDto.fromJson,
    );
  }

  @override
  Future<List<AttemptDto>> getAttempts(String attemptsUrl) async {
    return performNetworkRequest(
      _dio.get(attemptsUrl),
      fromJson: (json) =>
          PaginatedResponseDto<AttemptDto>.fromJson(json, AttemptDto.fromJson),
    ).then((response) => response.results);
  }

  @override
  Future<AttemptDto> createAttempt(
    String attemptsUrl, {
    Map<String, dynamic>? data,
  }) async {
    return performNetworkRequest(
      _dio.post(attemptsUrl, data: data),
      fromJson: AttemptDto.fromJson,
    );
  }

  @override
  Future<AttemptDto> createContentAttempt(
    String contentAttemptsUrl, {
    Map<String, dynamic>? data,
  }) async {
    return performNetworkRequest(
      _dio.post(contentAttemptsUrl, data: data),
      fromJson: AttemptDto.fromJson,
    );
  }

  @override
  Future<AttemptDto> startAttempt(String attemptId) async {
    // The v2.3 StartAttemptView updates an existing attempt. New attempts use POST.
    return performNetworkRequest(
      _dio.patch(ApiEndpoints.startAttempt(attemptId)),
      fromJson: AttemptDto.fromJson,
    );
  }

  @override
  Future<QuizReviewResultDto?> submitAnswer(
    String attemptId,
    String questionId,
    AnswerDto answer,
  ) async {
    final files = answer.files;
    if (files != null) {
      final saved = await performNetworkRequest<List<String>>(
        _dio.put(
          ApiEndpoints.examFileAnswer(attemptId, questionId),
          data: answer.toJson(),
        ),
        fromJson: _examFilePaths,
      );
      if (saved.length != files.length || !saved.toSet().containsAll(files)) {
        throw StateError('The exam answer did not save the requested files.');
      }
      return null;
    }

    return performNetworkRequest(
      _dio.patch(
        ApiEndpoints.submitAnswer(attemptId, questionId),
        data: answer.toJson(),
      ),
      fromJson: (data) => QuizReviewResultDto.fromJson(data),
    );
  }

  @override
  Future<List<String>> getExamFilePaths(String attemptId, String answerId) {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.examFileAnswer(attemptId, answerId)),
      fromJson: _examFilePaths,
    );
  }

  static List<String> _examFilePaths(Map<String, dynamic> data) {
    final files = data['files'] as List<dynamic>;
    return files.map((file) {
      final url = (file as Map<String, dynamic>)['url'] as String;
      return AnswerDto.fileStoragePath(url);
    }).toList();
  }

  @override
  Future<void> reportQuestion(
    String questionId,
    Map<String, dynamic> payload,
  ) async {
    await performNetworkRequest(
      _dio.post(ApiEndpoints.reportQuestion(questionId), data: payload),
      fromJson: (_) => null,
    );
  }

  @override
  Future<AttemptDto> endExam(
    String attemptId, {
    bool isContentExam = false,
  }) async {
    final endpoint = isContentExam
        ? ApiEndpoints.contentAttemptEnd(attemptId)
        : ApiEndpoints.endAttempt(attemptId);
    return performNetworkRequest(
      _dio.put(endpoint),
      fromJson: AttemptDto.fromJson,
    );
  }

  @override
  Future<void> triggerAttemptPdf(String attemptId) async {
    await performNetworkRequest(
      _dio.post(ApiEndpoints.attemptPdf(attemptId)),
      fromJson: (_) => null,
    );
  }

  @override
  Future<void> submitOfflineExamAnswers(
    String examId,
    Map<String, dynamic> payload,
  ) async {
    await performNetworkRequest(
      _dio.post(ApiEndpoints.submitOfflineExamAnswers(examId), data: payload),
      fromJson: (data) => null,
    );
  }

  @override
  Future<AttemptDto> sendHeartbeat(String attemptId) async {
    return performNetworkRequest(
      _dio.put(ApiEndpoints.heartbeat(attemptId)),
      fromJson: AttemptDto.fromJson,
    );
  }

  @override
  Future<String?> getLastWatchedPosition(String attemptsUrl) async {
    final dynamic data = await performNetworkRequest(
      _dio.get(attemptsUrl),
      fromJson: (json) => json,
    );
    if (data is Map<String, dynamic>) {
      if (data['results'] is List) {
        final results = data['results'] as List;
        if (results.isNotEmpty) {
          final attempt = results.first;
          if (attempt is Map<String, dynamic> &&
              attempt['video'] is Map<String, dynamic>) {
            final lastPosition = attempt['video']['last_position']?.toString();
            return lastPosition;
          }
        }
      }
    }
    return null;
  }

  int? _extractVideoAttemptId(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    final rawId =
        (json['video'] is Map<String, dynamic> ? json['video']['id'] : null) ??
        json['object_id'];
    if (rawId is int) return rawId;
    if (rawId is String) return int.tryParse(rawId);
    return null;
  }

  @override
  Future<int?> getVideoAttemptId(int chapterContentId) async {
    final attemptsUrl = ApiEndpoints.lessonAttempts(
      chapterContentId.toString(),
    );
    final dynamic data = await performNetworkRequest(
      _dio.get(attemptsUrl),
      fromJson: (json) => json,
    );
    if (data is Map<String, dynamic> && data['results'] is List) {
      final results = data['results'] as List;
      if (results.isNotEmpty) {
        final id = _extractVideoAttemptId(results.first);
        if (id == null) {
          final keys = results.first is Map
              ? (results.first as Map).keys.toList()
              : results.first.runtimeType;
          throw FormatException(
            'Could not parse video attempt ID from existing attempt with keys: $keys',
          );
        }
        return id;
      }

      // Only initialize via POST if results is empty (no previous attempts exist)
      return await performNetworkRequest<int?>(
        _dio.post(attemptsUrl, data: <String, dynamic>{}),
        fromJson: (json) {
          final id = _extractVideoAttemptId(json);
          if (id == null) {
            final keys = json is Map ? json.keys.toList() : json.runtimeType;
            throw FormatException(
              'POST to $attemptsUrl succeeded, but response missing video attempt ID. Keys: $keys',
            );
          }
          return id;
        },
      );
    }
    final summary = data is Map
        ? 'keys: ${data.keys.toList()}'
        : data.runtimeType;
    throw FormatException(
      'Unexpected response format from $attemptsUrl: $summary',
    );
  }

  @override
  Future<void> updateUserVideo({
    required int videoAttemptId,
    required String lastPosition,
    required List<List<double>> timeRanges,
  }) async {
    await performNetworkRequest(
      _dio.put(
        ApiEndpoints.userVideo(videoAttemptId),
        data: {'last_position': lastPosition, 'time_ranges': timeRanges},
      ),
      fromJson: (data) => data,
    );
  }

  @override
  Future<void> updateVideoAttempt({
    required int chapterContentId,
    required String lastWatchPosition,
    required List<List<double>> watchedTimeRanges,
  }) async {
    try {
      await performNetworkRequest(
        _dio.post(
          ApiEndpoints.updateVideoAttempt,
          data: {
            'chapter_content_id': chapterContentId,
            'last_watch_position': lastWatchPosition,
            'watched_time_ranges': watchedTimeRanges,
          },
        ),
        fromJson: (data) => data,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<ReviewItemDto>> getReviewItems(String reviewUrl) async {
    if (reviewUrl.isEmpty) return [];

    final dynamic firstPageData = await performNetworkRequest(
      _dio.get(reviewUrl),
      fromJson: (json) => json,
    );

    final List<ReviewItemDto> allReviewItems = [];
    final List<dynamic> firstPageList;
    String? nextUrl;
    int count = 0;
    int perPage = 0;

    if (firstPageData is List) {
      firstPageList = firstPageData;
    } else if (firstPageData is Map && firstPageData['results'] is List) {
      firstPageList = firstPageData['results'] as List<dynamic>;
      nextUrl = firstPageData['next'] as String?;
      count = (firstPageData['count'] as int?) ?? 0;
      perPage = (firstPageData['per_page'] as int?) ?? firstPageList.length;
    } else {
      firstPageList = [];
    }

    allReviewItems.addAll(
      firstPageList.map(
        (e) => ReviewItemDto.fromJson(e as Map<String, dynamic>),
      ),
    );

    if (nextUrl != null && nextUrl.isNotEmpty && count > 0 && perPage > 0) {
      final int totalPages = (count / perPage).ceil();
      if (totalPages > 1) {
        final uri = Uri.parse(reviewUrl);
        final List<Future<dynamic>> futureRequests = [];

        for (int page = 2; page <= totalPages; page++) {
          final queryParams = Map<String, String>.from(uri.queryParameters);
          queryParams['page'] = page.toString();
          final pageUri = uri.replace(queryParameters: queryParams);
          futureRequests.add(
            performNetworkRequest(
              _dio.get(pageUri.toString()),
              fromJson: (json) => json,
            ),
          );
        }

        final List<dynamic> pagesData = await Future.wait(futureRequests);
        for (final pageData in pagesData) {
          if (pageData is Map && pageData['results'] is List) {
            final list = pageData['results'] as List<dynamic>;
            allReviewItems.addAll(
              list.map(
                (e) => ReviewItemDto.fromJson(e as Map<String, dynamic>),
              ),
            );
          }
        }
      }
    }

    return allReviewItems;
  }

  @override
  Future<List<SubjectAnalyticsDto>> getSubjectAnalytics(
    String analyticsUrl,
  ) async {
    if (analyticsUrl.isEmpty) return [];

    final dynamic firstPageData = await performNetworkRequest(
      _dio.get(analyticsUrl),
      fromJson: (json) => json,
    );

    final List<SubjectAnalyticsDto> allSubjects = [];
    final List<dynamic> firstPageList;
    String? nextUrl;
    int count = 0;
    int perPage = 0;

    if (firstPageData is List) {
      firstPageList = firstPageData;
    } else if (firstPageData is Map && firstPageData['results'] is List) {
      firstPageList = firstPageData['results'] as List<dynamic>;
      nextUrl = firstPageData['next'] as String?;
      count = (firstPageData['count'] as int?) ?? 0;
      perPage = (firstPageData['per_page'] as int?) ?? firstPageList.length;
    } else {
      firstPageList = [];
    }

    allSubjects.addAll(
      firstPageList.map(
        (e) => SubjectAnalyticsDto.fromJson(e as Map<String, dynamic>),
      ),
    );

    if (nextUrl != null && nextUrl.isNotEmpty && count > 0 && perPage > 0) {
      final int totalPages = (count / perPage).ceil();
      if (totalPages > 1) {
        final uri = Uri.parse(analyticsUrl);
        final List<Future<dynamic>> futureRequests = [];

        for (int page = 2; page <= totalPages; page++) {
          final queryParams = Map<String, String>.from(uri.queryParameters);
          queryParams['page'] = page.toString();
          final pageUri = uri.replace(queryParameters: queryParams);
          futureRequests.add(
            performNetworkRequest(
              _dio.get(pageUri.toString()),
              fromJson: (json) => json,
            ),
          );
        }

        final List<dynamic> pagesData = await Future.wait(futureRequests);
        for (final pageData in pagesData) {
          if (pageData is Map && pageData['results'] is List) {
            final list = pageData['results'] as List<dynamic>;
            allSubjects.addAll(
              list.map(
                (e) => SubjectAnalyticsDto.fromJson(e as Map<String, dynamic>),
              ),
            );
          }
        }
      }
    }

    return allSubjects;
  }

  @override
  Future<PaginatedResponseDto<SubjectAnalyticsDto>> getAnalyticsData({
    int page = 1,
    int? parentId,
  }) async {
    final queryParams = <String, dynamic>{'page': page};
    if (parentId != null) queryParams['parent'] = parentId;

    return performNetworkRequest(
      _dio.get(ApiEndpoints.subjectReports, queryParameters: queryParams),
      fromJson: (data) =>
          SubjectAnalyticsDto.paginatedFromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<void> downloadFile({
    required String url,
    required String savePath,
    void Function(int count, int total)? onReceiveProgress,
    dynamic cancelToken,
    bool requireAuth = true,
  }) async {
    await _dio.download(
      url,
      savePath,
      onReceiveProgress: onReceiveProgress,
      cancelToken: cancelToken as CancelToken?,
      options: Options(extra: {'requireAuth': requireAuth}),
    );
  }

  @override
  Future<List<BookmarkFolderDto>> getBookmarkFolders() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.bookmarkFolders),
      fromJson: (data) {
        final results = data['results'] as List<dynamic>?;
        return results
                ?.map(
                  (e) => BookmarkFolderDto.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            [];
      },
    );
  }

  @override
  Future<PaginatedResponseDto<BookmarkDto>> getBookmarks({
    int page = 1,
    String? folder,
    String? order,
    String? filter,
  }) async {
    final queryParams = <String, dynamic>{'page': page};
    if (folder != null) queryParams['folder'] = folder;
    if (order != null) queryParams['order'] = order;
    if (filter != null) queryParams['filter'] = filter;

    return performNetworkRequest(
      _dio.get(ApiEndpoints.bookmarksV2_4, queryParameters: queryParams),
      fromJson: (data) {
        final items = BookmarkDto.fromListResponse(
          data as Map<String, dynamic>,
        );
        return PaginatedResponseDto<BookmarkDto>(
          results: items,
          count: data['count'] as int? ?? items.length,
          next: data['next']?.toString(),
          previous: data['previous']?.toString(),
        );
      },
    );
  }

  @override
  Future<BookmarkFolderDto> createBookmarkFolder(String name) async {
    return performNetworkRequest(
      _dio.post(ApiEndpoints.createBookmarkFolder, data: {'name': name}),
      fromJson: (data) =>
          BookmarkFolderDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<BookmarkFolderDto> updateBookmarkFolder(int id, String name) async {
    return performNetworkRequest(
      _dio.patch(
        ApiEndpoints.updateBookmarkFolder(id.toString()),
        data: {'name': name},
      ),
      fromJson: (data) =>
          BookmarkFolderDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<void> deleteBookmarkFolder(int id) async {
    await performNetworkRequest(
      _dio.delete(ApiEndpoints.deleteBookmarkFolder(id.toString())),
      fromJson: (data) => null,
    );
  }

  @override
  Future<BookmarkDto> createBookmark({
    required String category,
    required int lessonId,
    String? folder,
    String? bookmarkType,
  }) async {
    return performNetworkRequest(
      _dio.post(
        ApiEndpoints.bookmarks,
        data: {
          'category': category,
          'object_id': lessonId,
          'folder': ?folder,
          'bookmark_type': ?bookmarkType,
        },
      ),
      fromJson: (data) => BookmarkDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<void> deleteBookmark(String bookmarkId) async {
    await performNetworkRequest(
      _dio.delete(ApiEndpoints.deleteBookmark(bookmarkId)),
      fromJson: (data) => null,
    );
  }

  // ── Question of the Day ──────────────────────────────────────────────────

  @override
  Future<List<QotdDto>> getQotdQuestions() async {
    return performNetworkRequest(
      _dio.get('/api/v3/qotd/questions/'),
      fromJson: (data) {
        if (data == null || data is! Map) return <QotdDto>[];

        final questions = data['questions'] as List<dynamic>? ?? [];
        final attempts = data['attempts'] as List<dynamic>? ?? [];

        if (questions.isEmpty) return <QotdDto>[];

        return questions.map((q) {
          final qMap = Map<String, dynamic>.from(q as Map);
          final dqId = qMap['daily_question_id'] ?? qMap['id'];

          final attempt = attempts.firstWhere(
            (a) => (a as Map)['daily_question_id'] == dqId,
            orElse: () => null,
          );

          if (attempt != null) {
            qMap['attempt'] = attempt;
          }

          return QotdDto.fromJson(qMap);
        }).toList();
      },
    );
  }

  @override
  Future<QotdSubmitResponseDto> submitQotdAttempt(
    int questionId,
    List<int> optionIds,
  ) async {
    return performNetworkRequest(
      _dio.post(
        '/api/v3/qotd/attempts/',
        data: {'daily_question_id': questionId, 'answer_ids': optionIds},
      ),
      fromJson: (data) =>
          QotdSubmitResponseDto.fromJson(data as Map<String, dynamic>),
    );
  }

  @override
  Future<QotdSummaryDto> getQotdSummary() async {
    return performNetworkRequest(
      _dio.get('/api/v3/qotd/summary/'),
      fromJson: (data) {
        if (data == null || data is! Map) {
          return const QotdSummaryDto();
        }
        return QotdSummaryDto.fromJson(data as Map<String, dynamic>);
      },
    );
  }

  // ── Custom Exams ────────────────────────────────────────────────────────

  @override
  Future<CustomTestConfigDto> getCustomTestConfig(String courseId) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.customTestConfig(courseId)),
      fromJson: (json) => CustomTestConfigDto.fromJson(json),
    );
  }

  @override
  Future<AttemptDto> generateCustomExam(
    CustomExamGenerationRequestDto request,
  ) async {
    return performNetworkRequest(
      _dio.post(
        ApiEndpoints.generateCustomExam(request.courseId),
        data: request.toJson(),
      ),
      fromJson: (json) => AttemptDto.fromJson(json),
    );
  }

  @override
  Future<List<CustomExamAttemptDto>> getCustomTestHistory(
    String courseId,
  ) async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.customTestHistory(courseId)),
      fromJson: (json) {
        final List<dynamic>? rawList = switch (json) {
          List<dynamic> list => list,
          Map<String, dynamic> map when map['results'] is List<dynamic> =>
            map['results'] as List<dynamic>,
          _ => null,
        };
        if (rawList == null) {
          if (kDebugMode) {
            debugPrint(
              'HttpDataSource.getCustomTestHistory: unexpected payload type ${json.runtimeType}',
            );
          }
          return <CustomExamAttemptDto>[];
        }
        return rawList
            .map(
              (item) =>
                  CustomExamAttemptDto.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      },
    );
  }

  @override
  Future<CustomExamAttemptDto> renameCustomTest(
    String courseId,
    String customTestId,
    String title,
  ) async {
    return performNetworkRequest(
      _dio.patch(
        ApiEndpoints.renameCustomTest(courseId, customTestId),
        data: {'title': title},
      ),
      fromJson: (json) =>
          CustomExamAttemptDto.fromJson(json as Map<String, dynamic>),
    );
  }

  // ── Festives ─────────────────────────────────────────────────────────────

  @override
  Future<FestiveCampaignDto> getFestiveCampaign() async {
    return performNetworkRequest(
      _dio.get(ApiEndpoints.festivesApp),
      fromJson: (data) {
        if (data == null || data is! Map<String, dynamic>) {
          return const FestiveCampaignDto();
        }
        return FestiveCampaignDto.fromJson(data);
      },
    );
  }
}
