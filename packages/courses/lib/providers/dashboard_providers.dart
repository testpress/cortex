import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:core/core.dart';
import 'package:core/data/data.dart';
import '../courses.dart';
import '../data/mock_upcoming_tests.dart';

part 'dashboard_providers.g.dart';

@riverpod
Future<void> dashboardBootstrap(Ref ref) async {
  ref.watch(isAuthenticatedProvider);
  final isIos = ref.watch(isAppleIapPlatformProvider);
  final appleIapEnabled =
      ref.watch(instituteSettingsProvider)?.appleIapEnabled ?? false;
  final repository = await ref.watch(dashboardRepositoryProvider.future);
  await repository.refreshDashboard(appleIap: isIos && appleIapEnabled);
}

/// Fetches the single most relevant live class for today — independently of
/// the main dashboard bootstrap so the rest of the screen never waits on it.
///
/// Priority 1 — currently live.
/// Priority 2 — next upcoming class whose start time is still in the future.
/// Returns null when there is nothing to show.
@riverpod
Future<LiveClassDto?> dashboardLiveClass(Ref ref) async {
  if (!AppConfig.enableLiveClasses) return null;
  if (!ref.watch(isAuthenticatedProvider)) return null;
  final repository = await ref.watch(liveClassesRepositoryProvider.future);
  final classes = await repository.getTodayLiveClasses();
  if (classes.isEmpty) return null;

  final now = DateTime.now();

  // Priority 1: currently live
  final liveNow =
      classes.where((c) => c.status == LiveClassStatus.live).firstOrNull;
  if (liveNow != null) return liveNow;

  // Priority 2: next upcoming with a start time still in the future
  return classes.where((c) {
    if (c.status != LiveClassStatus.upcoming) return false;
    final startTime = c.startDateTime?.toLocal();
    return startTime != null && startTime.isAfter(now);
  }).firstOrNull;
}

@riverpod
Future<String> appVersion(Ref ref) async {
  final packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.version;
}

@riverpod
Future<List<LiveClassDto>> todayClasses(Ref ref) async {
  if (!AppConfig.enableLiveClasses) return const [];
  await Future.delayed(const Duration(milliseconds: 500));
  return mockTodayClasses;
}

@riverpod
Future<List<AssignmentDto>> pendingAssignments(Ref ref) async {
  await Future.delayed(const Duration(milliseconds: 600));
  return mockAssignments
      .where((a) => a.status != AssignmentStatus.submitted)
      .toList();
}

@riverpod
Future<List<ScheduledTest>> upcomingTests(Ref ref) async {
  await Future.delayed(const Duration(milliseconds: 400));
  return mockUpcomingTests;
}

@riverpod
Stream<List<DashboardBannerDto>> heroBanners(Ref ref) async* {
  final repository = await ref.watch(dashboardRepositoryProvider.future);
  yield* repository.watchHeroBanners();
}

@riverpod
Stream<List<LearnerDto>> learners(
  Ref ref, {
  LeaderboardTimeline timeline = LeaderboardTimeline.thisWeek,
  int? limit,
}) async* {
  final repository = await ref.watch(leaderboardRepositoryProvider.future);
  yield* repository.watchLeaderboard(timeline, limit: limit);
}

@riverpod
Future<List<QuickShortcutDto>> quickShortcuts(Ref ref) async {
  await Future.delayed(const Duration(milliseconds: 450));
  return mockQuickShortcuts;
}

@riverpod
Stream<List<DashboardContentDto>> whatsNewFeed(Ref ref) async* {
  final repository = await ref.watch(dashboardRepositoryProvider.future);
  yield* repository.watchWhatsNewFeed();
}

@riverpod
Stream<List<DashboardContentDto>> resumeLearningFeed(Ref ref) async* {
  final repository = await ref.watch(dashboardRepositoryProvider.future);
  yield* repository.watchResumeLearningFeed();
}

@riverpod
Stream<List<DashboardContentDto>> recentlyCompletedFeed(Ref ref) async* {
  final repository = await ref.watch(dashboardRepositoryProvider.future);
  yield* repository.watchRecentlyCompletedFeed();
}

@riverpod
Stream<List<ProductDto>> popularProducts(Ref ref) async* {
  final repository = await ref.watch(dashboardRepositoryProvider.future);
  yield* repository.watchPopularProducts();
}

@riverpod
Stream<List<ProductDto>> recentlyAddedProducts(Ref ref) async* {
  final repository = await ref.watch(dashboardRepositoryProvider.future);
  yield* repository.watchRecentlyAddedProducts();
}

@riverpod
bool hasCachedDashboard(Ref ref) {
  final whatsNew = ref.watch(whatsNewFeedProvider).valueOrNull ?? [];
  final resume = ref.watch(resumeLearningFeedProvider).valueOrNull ?? [];
  final completed = ref.watch(recentlyCompletedFeedProvider).valueOrNull ?? [];
  final banners = ref.watch(heroBannersProvider).valueOrNull ?? [];
  final popular = ref.watch(popularProductsProvider).valueOrNull ?? [];
  final recentlyAdded =
      ref.watch(recentlyAddedProductsProvider).valueOrNull ?? [];

  return whatsNew.isNotEmpty ||
      resume.isNotEmpty ||
      completed.isNotEmpty ||
      banners.isNotEmpty ||
      popular.isNotEmpty ||
      recentlyAdded.isNotEmpty;
}

@riverpod
bool isDashboardInitialLoading(Ref ref) {
  final bootstrapState = ref.watch(dashboardBootstrapProvider);
  final hasCache = ref.watch(hasCachedDashboardProvider);
  return bootstrapState.isLoading && !bootstrapState.isRefreshing && !hasCache;
}

final isHomeDrawerOpenProvider = StateProvider<bool>((ref) => false);
