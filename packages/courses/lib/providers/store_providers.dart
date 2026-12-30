import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:core/core.dart' show CustomFormUpload;
import 'package:core/data/data.dart';
import '../repositories/store_repository.dart';
import 'apple_iap_providers.dart';
import 'course_list_provider.dart';

export 'apple_iap_providers.dart';

part 'store_providers.g.dart';

@riverpod
class StoreSearchQuery extends _$StoreSearchQuery {
  @override
  String build() => '';

  void update(String query) => state = query;
}

@riverpod
class SelectedStoreCategory extends _$SelectedStoreCategory {
  @override
  String? build() => null;

  void select(String? categoryId) => state = categoryId;
}

// ── Repository provider ───────────────────────────────────────────────────

@Riverpod(keepAlive: true)
StoreRepository storeRepository(StoreRepositoryRef ref) {
  return StoreRepository(
    source: ref.watch(dataSourceProvider),
    sentryService: ref.watch(sentryServiceProvider),
  );
}

// ── Data providers ────────────────────────────────────────────────────────

@riverpod
Future<List<ProductCategoryDto>> storeCategories(StoreCategoriesRef ref) {
  final query = ref.watch(storeSearchQueryProvider);
  final repo = ref.watch(storeRepositoryProvider);
  return repo.fetchCategories(
    search: query.isNotEmpty ? query : null,
  );
}

@riverpod
class StoreProducts extends _$StoreProducts {
  bool _isAppleIapActive({required bool watch}) {
    final isIos = watch
        ? ref.watch(isAppleIapPlatformProvider)
        : ref.read(isAppleIapPlatformProvider);
    if (!isIos) return false;
    final settings = watch
        ? ref.watch(instituteSettingsProvider)
        : ref.read(instituteSettingsProvider);
    return settings?.appleIapEnabled ?? false;
  }

  @override
  Future<PaginatedResponseDto<ProductDto>> build() async {
    final query = ref.watch(storeSearchQueryProvider);
    final category = ref.watch(selectedStoreCategoryProvider);
    final repo = ref.watch(storeRepositoryProvider);

    return repo.fetchProducts(
      search: query.isNotEmpty ? query : null,
      category: category,
      page: 1,
      appleIap: _isAppleIapActive(watch: true),
    );
  }

  Future<void> fetchNextPage() async {
    if (state.isLoading || state.isRefreshing || state.hasError) return;

    final currentResponse = state.value;
    if (currentResponse == null || currentResponse.next == null) return;

    final query = ref.read(storeSearchQueryProvider);
    final category = ref.read(selectedStoreCategoryProvider);
    final repo = ref.read(storeRepositoryProvider);
    final sentryService = ref.read(sentryServiceProvider);

    // Extract page number from the next URL
    int nextPage = 2;
    try {
      final uri = Uri.parse(currentResponse.next!);
      nextPage = int.tryParse(uri.queryParameters['page'] ?? '') ?? 2;
    } catch (e, st) {
      sentryService.captureException(e, stackTrace: st);
    }

    state = AsyncValue<PaginatedResponseDto<ProductDto>>.loading()
        .copyWithPrevious(state);

    try {
      final response = await repo.fetchProducts(
        search: query.isNotEmpty ? query : null,
        category: category,
        page: nextPage,
        appleIap: _isAppleIapActive(watch: false),
      );

      state = AsyncData(PaginatedResponseDto(
        count: response.count,
        next: response.next,
        previous: response.previous,
        results: [...currentResponse.results, ...response.results],
      ));
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

@riverpod
Future<ProductDto> productDetail(
  ProductDetailRef ref,
  String slug,
) {
  final repo = ref.watch(storeRepositoryProvider);
  return repo.fetchProductDetail(slug);
}

@riverpod
Future<InstallmentPlansResponseDto> productInstallmentPlans(
  ProductInstallmentPlansRef ref,
  String slug,
) {
  final repo = ref.watch(storeRepositoryProvider);
  return repo.getInstallmentPlans(slug);
}

@riverpod
class ProductDiscountNotifier extends _$ProductDiscountNotifier {
  int? _orderId;
  String? _appliedCouponCode;
  int? _selectedPlanDetailId;
  int? _selectedInstallmentPlanId;

  int? get orderId => _orderId;
  String? get appliedCouponCode => _appliedCouponCode;
  int? get selectedPlanDetailId => _selectedPlanDetailId;
  int? get selectedInstallmentPlanId => _selectedInstallmentPlanId;

  void setSelectedPlanDetailId(int? id) {
    if (_selectedPlanDetailId != id) {
      _selectedPlanDetailId = id;
      _orderId = null;
      _appliedCouponCode = null;
      state = const AsyncValue.data(null);
    }
  }

  void setSelectedInstallmentPlanId(int? id) {
    if (_selectedInstallmentPlanId != id) {
      _selectedInstallmentPlanId = id;
      _orderId = null;
      _appliedCouponCode = null;
      state = const AsyncValue.data(null);
    }
  }

  @override
  AsyncValue<OrderDto?> build(String slug) {
    _orderId = null;
    _appliedCouponCode = null;
    _selectedPlanDetailId = null;
    _selectedInstallmentPlanId = null;

    ref.onDispose(() {
      _orderId = null;
      _appliedCouponCode = null;
      _selectedPlanDetailId = null;
      _selectedInstallmentPlanId = null;
    });
    return const AsyncValue.data(null);
  }

  Future<void> applyCoupon(
    String code, {
    Map<String, Object?>? customFields,
    Map<String, CustomFormUpload>? customFieldFiles,
  }) async {
    state = const AsyncValue.loading();
    try {
      final repo = ref.read(storeRepositoryProvider);
      if (!ref.read(isAuthenticatedProvider)) {
        final quote = await repo.quoteDiscount(
          productSlug: slug,
          code: code,
          planDetailId: _selectedPlanDetailId,
        );
        _appliedCouponCode = code;
        state = AsyncValue.data(
          OrderDto.fromQuote(productSlug: slug, quote: quote),
        );
        return;
      }

      // Reuse existing draft order if available to avoid creating multiple orders
      final orderId = _orderId ??
          (await repo.createOrder(
            slug,
            planDetailId: _selectedPlanDetailId,
            installmentPlanId: _selectedInstallmentPlanId,
            customFields: customFields,
            customFieldFiles: customFieldFiles,
          ))
              .id;
      _orderId = orderId;

      final updatedOrder = await repo.applyCoupon(orderId, code);
      _appliedCouponCode = code;
      state = AsyncValue.data(updatedOrder);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clearError() {
    if (state.hasError) {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> removeCoupon() async {
    final orderId = _orderId;
    if (orderId == null) {
      _appliedCouponCode = null;
      state = const AsyncValue.data(null);
      return;
    }

    state = const AsyncValue.loading();
    try {
      final repo = ref.read(storeRepositoryProvider);
      await repo.removeCoupon(orderId);
      _appliedCouponCode = null;
      state = const AsyncValue.data(null);
    } catch (e) {
      _appliedCouponCode = null;
      state = const AsyncValue.data(null);
    }
  }
}

/// Clears StoreRepository in-memory cache, invalidates store products and categories,
/// invalidates the specific product detail (if [productSlug] is provided),
/// and triggers a study courses refresh.
void refreshStoreAfterPurchase(WidgetRef ref, {String? productSlug}) {
  ref.read(storeRepositoryProvider).clearAll();
  ref.invalidate(storeProductsProvider);
  ref.invalidate(storeCategoriesProvider);
  if (productSlug != null) {
    ref.invalidate(productDetailProvider(productSlug));
  }
  ref.read(courseListProvider.notifier).refresh();
}

// ── Store Preview Providers ───────────────────────────────────────────────

@riverpod
FutureOr<List<ChapterDto>> storeCourseChapters(
  StoreCourseChaptersRef ref,
  String courseId,
) {
  final repo = ref.watch(storeRepositoryProvider);
  return repo.fetchCourseChapters(courseId);
}

@riverpod
FutureOr<List<LessonDto>> storeChapterContents(
  StoreChapterContentsRef ref,
  String courseId,
  String chapterId,
) {
  final repo = ref.watch(storeRepositoryProvider);
  return repo.fetchChapterContents(courseId, chapterId);
}
