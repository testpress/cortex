import 'dart:async';
import 'package:core/core.dart' show CustomFormUpload;
import 'package:core/data/data.dart';

/// Repository for the Store / Store feature.
///
/// Owns the single source of truth for products and categories.
/// Uses in-memory caching with a clean wipe-and-upsert strategy:
/// if the backend returns fewer items than cached (e.g. items were deleted),
/// the cache is fully replaced so stale entries never linger.
class StoreRepository {
  final DataSource _source;

  final SentryService _sentryService;
  StoreRepository(
      {required DataSource source, required SentryService sentryService})
      : _source = source,
        _sentryService = sentryService;

  // ── In-memory caches ──────────────────────────────────────────────────────

  static const int _maxCacheSize = 20;
  static const int _maxCurriculumCacheSize = 200;
  final Map<String, PaginatedResponseDto<ProductDto>> _productCache = {};
  final Map<String, ProductDto> _productDetailCache = {};
  final Map<String, List<ProductCategoryDto>> _categoryCache = {};
  final Map<String, List<ChapterDto>> _courseChaptersCache = {};
  final Map<String, List<LessonDto>> _chapterContentsCache = {};

  void _evictCache<T>(Map<String, T> cache, [int maxSize = _maxCacheSize]) {
    if (cache.length > maxSize) {
      final keysToRemove = cache.keys.take(cache.length - maxSize).toList();
      for (final key in keysToRemove) {
        cache.remove(key);
      }
    }
  }

  // ── Products ──────────────────────────────────────────────────────────────

  /// Returns cached products for the given [cacheKey] if available,
  /// otherwise fetches from the network and updates the cache.
  PaginatedResponseDto<ProductDto>? getCachedProducts(String cacheKey) =>
      _productCache[cacheKey];

  /// Fetches a fresh page of products from the network and updates cache.
  ///
  /// Cache strategy:
  /// - Wipes the cache key entirely before writing.
  /// - Upserts the new results (replace-all).
  /// This ensures that if the backend returns fewer items than last time,
  /// no stale entries remain.
  Future<PaginatedResponseDto<ProductDto>> fetchProducts({
    String? category,
    String? search,
    int page = 1,
    bool appleIap = false,
  }) async {
    final cacheKey = _productCacheKey(
      category: category,
      search: search,
      page: page,
      appleIap: appleIap,
    );

    try {
      final response = await _source.getProducts(
        category: category,
        search: search,
        page: page,
        appleIap: appleIap,
      );

      // Wipe stale cache then write the fresh results.
      _productCache[cacheKey] = response;
      _evictCache(_productCache);
      return response;
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      // Return cached data on error if available, otherwise rethrow.
      final cached = _productCache[cacheKey];
      if (cached != null) {
        return cached;
      }
      rethrow;
    }
  }

  /// Returns cached product detail for [slug] if available, otherwise `null`.
  ProductDto? getCachedProductDetail(String slug) => _productDetailCache[slug];

  Future<ProductDto> fetchProductDetail(String slug) async {
    try {
      final response = await _source.getProduct(slug);
      _productDetailCache[slug] = response;
      _evictCache(_productDetailCache);
      return response;
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      rethrow;
    }
  }

  Future<OrderDto> createOrder(
    String productSlug, {
    int? priceId,
    int? planDetailId,
    int? installmentPlanId,
    String? paymentMethod,
    Map<String, Object?>? customFields,
    Map<String, CustomFormUpload>? customFieldFiles,
  }) async {
    return _source.createOrder(
      productSlug,
      priceId: priceId,
      planDetailId: planDetailId,
      installmentPlanId: installmentPlanId,
      paymentMethod: paymentMethod,
      customFields: customFields,
      customFieldFiles: customFieldFiles,
    );
  }

  Future<OrderDto> createAndConfirmOrder(
    String productSlug, {
    int? planDetailId,
    int? installmentPlanId,
    Map<String, Object?>? customFields,
    Map<String, CustomFormUpload>? customFieldFiles,
  }) async {
    final createdOrder = await _source.createOrder(
      productSlug,
      planDetailId: planDetailId,
      installmentPlanId: installmentPlanId,
      customFields: customFields,
      customFieldFiles: customFieldFiles,
    );
    if (createdOrder.status == 'Completed') {
      return createdOrder;
    }
    return await _source.confirmOrder(createdOrder.id, {});
  }

  Future<OrderDto> confirmOrder(int orderId,
      [Map<String, dynamic> data = const {}]) async {
    return _source.confirmOrder(orderId, data);
  }

  /// Initiates a pending Testpress Order for an Apple In-App Purchase and
  /// returns the Order together with the student account token passed to StoreKit.
  Future<AppleIapOrderInitiation> initiateAppleIapOrder(
    String productSlug, {
    int? priceId,
    int? planDetailId,
  }) async {
    final order = await createOrder(
      productSlug,
      priceId: priceId,
      planDetailId: planDetailId,
      paymentMethod: 'apple_iap',
    );
    return AppleIapOrderInitiation(
      order: order,
      appAccountToken: order.appAccountToken ?? 'order-${order.id}',
    );
  }

  /// Submits a StoreKit JWS transaction to the backend for verification and
  /// Order completion.
  Future<OrderDto> verifyAppleIapTransaction({
    required int orderId,
    required String appleProductId,
    required String transactionData,
    String? transactionId,
  }) {
    return _source.verifyAppleIap(
      orderId,
      signedTransactionInfo: transactionData,
    );
  }

  Future<OrderDto> applyCoupon(int orderId, String couponCode) async {
    return _source.applyCoupon(orderId, couponCode);
  }

  Future<OrderDto> removeCoupon(int orderId) async {
    return _source.applyCoupon(orderId, null);
  }

  Future<DiscountQuoteDto> quoteDiscount({
    required String productSlug,
    required String code,
    int? planDetailId,
  }) {
    return _source.quoteDiscount(
      productSlug: productSlug,
      code: code,
      planDetailId: planDetailId,
    );
  }

  // ── Categories ────────────────────────────────────────────────────────────

  List<ProductCategoryDto>? getCachedCategories(String cacheKey) =>
      _categoryCache[cacheKey];

  /// Fetches categories and applies the same wipe-and-upsert strategy.
  Future<List<ProductCategoryDto>> fetchCategories({String? search}) async {
    final cacheKey = _categoryCacheKey(search: search);

    try {
      final response = await _source.getProductCategories(search: search);
      _categoryCache[cacheKey] = response.results;
      _evictCache(_categoryCache);
      return response.results;
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      final cached = _categoryCache[cacheKey];
      if (cached != null && cached.isNotEmpty) {
        return cached;
      }
      rethrow;
    }
  }

  // ── Curriculum (Chapters & Contents) ──────────────────────────────────────

  /// Returns cached chapters for [courseId] synchronously if available.
  List<ChapterDto>? getCachedCourseChapters(String courseId) =>
      _courseChaptersCache[courseId];

  /// Returns cached contents for [chapterId] in [courseId] synchronously if available.
  List<LessonDto>? getCachedChapterContents(
    String courseId,
    String chapterId,
  ) =>
      _chapterContentsCache['$courseId:$chapterId'];

  /// Returns cached chapters for [courseId] if available, otherwise fetches
  /// from the network, caches, and returns them.
  FutureOr<List<ChapterDto>> fetchCourseChapters(
    String courseId, {
    bool forceRefresh = false,
  }) {
    final cacheKey = courseId;
    if (!forceRefresh && _courseChaptersCache.containsKey(cacheKey)) {
      return _courseChaptersCache[cacheKey]!;
    }

    return _fetchCourseChaptersFromNetwork(courseId);
  }

  Future<List<ChapterDto>> _fetchCourseChaptersFromNetwork(
    String courseId,
  ) async {
    final cacheKey = courseId;
    try {
      final chapters = await _source.getCourseChapters(courseId);
      _courseChaptersCache[cacheKey] = chapters;
      _evictCache(_courseChaptersCache, _maxCurriculumCacheSize);
      return chapters;
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      rethrow;
    }
  }

  /// Returns cached contents for [chapterId] in [courseId] if available,
  /// otherwise fetches from the network, caches, and returns them.
  FutureOr<List<LessonDto>> fetchChapterContents(
    String courseId,
    String chapterId, {
    bool forceRefresh = false,
  }) {
    final cacheKey = '$courseId:$chapterId';
    if (!forceRefresh && _chapterContentsCache.containsKey(cacheKey)) {
      return _chapterContentsCache[cacheKey]!;
    }

    return _fetchChapterContentsFromNetwork(courseId, chapterId);
  }

  Future<List<LessonDto>> _fetchChapterContentsFromNetwork(
    String courseId,
    String chapterId,
  ) async {
    final cacheKey = '$courseId:$chapterId';
    try {
      final contents = await _source.getChapterContents(courseId, chapterId);
      _chapterContentsCache[cacheKey] = contents;
      _evictCache(_chapterContentsCache, _maxCurriculumCacheSize);
      return contents;
    } catch (e, st) {
      _sentryService.captureException(e, stackTrace: st);
      rethrow;
    }
  }

  // ── Cache management ──────────────────────────────────────────────────────

  /// Clears all cached products, categories, and curriculum data.
  void clearAll() {
    _productCache.clear();
    _productDetailCache.clear();
    _categoryCache.clear();
    _courseChaptersCache.clear();
    _chapterContentsCache.clear();
  }

  /// Clears cached curriculum data. If [courseId] is provided, clears only
  /// that course's chapters and chapter contents.
  void clearCurriculum({String? courseId}) {
    if (courseId != null) {
      _courseChaptersCache.remove(courseId);
      _chapterContentsCache.removeWhere((k, _) => k.startsWith('$courseId:'));
    } else {
      _courseChaptersCache.clear();
      _chapterContentsCache.clear();
    }
  }

  /// Clears cached products for a specific query.
  void clearProducts({String? category, String? search, int page = 1}) {
    _productCache.remove(_productCacheKey(
      category: category,
      search: search,
      page: page,
    ));
  }

  Future<InstallmentPlansResponseDto> getInstallmentPlans(String slug) async {
    return _source.getInstallmentPlans(slug);
  }

  // ── Key builders ──────────────────────────────────────────────────────────

  String _productCacheKey({
    String? category,
    String? search,
    int page = 1,
    bool appleIap = false,
  }) =>
      'products:${category ?? ''}:${search ?? ''}:$page:$appleIap';

  String _categoryCacheKey({String? search}) => 'categories:${search ?? ''}';
}

/// Pending Order and student token returned when initiating an Apple IAP flow.
class AppleIapOrderInitiation {
  final OrderDto order;
  final String appAccountToken;

  const AppleIapOrderInitiation({
    required this.order,
    required this.appAccountToken,
  });
}
