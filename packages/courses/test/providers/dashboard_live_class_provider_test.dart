import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:core/data/data.dart';
import 'package:courses/providers/dashboard_providers.dart';

class FakeLiveClassesRepository extends LiveClassesRepository {
  FakeLiveClassesRepository(this.classesToReturn)
      : super(AppDatabase(NativeDatabase.memory()), MockDataSource());

  List<LiveClassDto> classesToReturn;

  @override
  Future<List<LiveClassDto>> getTodayLiveClasses({
    String? date,
    String? status,
  }) async {
    return classesToReturn;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  ProviderContainer createContainer(
    FakeLiveClassesRepository fakeRepo, {
    bool isAuthenticated = true,
  }) {
    final container = ProviderContainer(
      overrides: [
        isAuthenticatedProvider.overrideWithValue(isAuthenticated),
        liveClassesRepositoryProvider.overrideWith((ref) async => fakeRepo),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('dashboardLiveClassProvider', () {
    test('returns null when AppConfig.enableLiveClasses is false', () async {
      AppConfig.enableLiveClassesOverride = false;
      addTearDown(() => AppConfig.enableLiveClassesOverride = null);

      const liveClass = LiveClassDto(
        id: '1',
        title: 'Active Session',
        courseName: 'Physics',
        status: LiveClassStatus.live,
      );
      final container = createContainer(FakeLiveClassesRepository([liveClass]));

      final result = await container.read(dashboardLiveClassProvider.future);
      expect(result, isNull);
    });

    test('returns null when unauthenticated', () async {
      const liveClass = LiveClassDto(
        id: '1',
        title: 'Active Session',
        courseName: 'Physics',
        status: LiveClassStatus.live,
      );
      final container = createContainer(
        FakeLiveClassesRepository([liveClass]),
        isAuthenticated: false,
      );

      final result = await container.read(dashboardLiveClassProvider.future);
      expect(result, isNull);
    });

    test('returns null when getTodayLiveClasses is empty', () async {
      final container = createContainer(FakeLiveClassesRepository([]));

      final result = await container.read(dashboardLiveClassProvider.future);
      expect(result, isNull);
    });

    test('returns live class as Priority 1 even when upcoming classes exist',
        () async {
      final futureTime =
          DateTime.now().add(const Duration(hours: 2)).toIso8601String();
      const liveClass = LiveClassDto(
        id: '1',
        title: 'Active Session',
        courseName: 'Physics',
        status: LiveClassStatus.live,
      );
      final upcomingClass = LiveClassDto(
        id: '2',
        title: 'Future Session',
        courseName: 'Chemistry',
        start: futureTime,
        status: LiveClassStatus.upcoming,
      );

      final container = createContainer(
        FakeLiveClassesRepository([upcomingClass, liveClass]),
      );

      final result = await container.read(dashboardLiveClassProvider.future);
      expect(result, isNotNull);
      expect(result!.id, '1');
      expect(result.status, LiveClassStatus.live);
    });

    test(
        'returns next upcoming class with future start time as Priority 2 when no live class exists',
        () async {
      final futureTime =
          DateTime.now().add(const Duration(hours: 1)).toIso8601String();
      final upcomingClass = LiveClassDto(
        id: '2',
        title: 'Upcoming Session',
        courseName: 'Maths',
        start: futureTime,
        status: LiveClassStatus.upcoming,
      );

      final container = createContainer(
        FakeLiveClassesRepository([upcomingClass]),
      );

      final result = await container.read(dashboardLiveClassProvider.future);
      expect(result, isNotNull);
      expect(result!.id, '2');
      expect(result.title, 'Upcoming Session');
    });

    test('returns null when upcoming class start time is in the past',
        () async {
      final pastTime =
          DateTime.now().subtract(const Duration(hours: 1)).toIso8601String();
      final expiredUpcoming = LiveClassDto(
        id: '3',
        title: 'Past Upcoming Session',
        courseName: 'Biology',
        start: pastTime,
        status: LiveClassStatus.upcoming,
      );

      final container = createContainer(
        FakeLiveClassesRepository([expiredUpcoming]),
      );

      final result = await container.read(dashboardLiveClassProvider.future);
      expect(result, isNull);
    });
  });
}
