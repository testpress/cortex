import 'package:core/data/auth/auth_api_service.dart';
import 'package:core/data/auth/auth_local_data_source.dart';
import 'package:core/data/auth/auth_provider.dart';
import 'package:core/data/auth/auth_repository.dart';
import 'package:core/data/auth/step_up_auth_provider.dart';
import 'package:core/data/config/app_config.dart';
import 'package:core/data/services/sentry_service.dart';
import 'package:core/data/sources/mock_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepository extends AuthRepository {
  Duration windowToReturn = const Duration(seconds: 120);
  int verifyCalls = 0;

  _FakeAuthRepository()
    : super(
        apiService: AuthApiService(dio: Dio(), sentryService: SentryService()),
        localDataSource: AuthLocalDataSource(),
        dataSource: MockDataSource(),
      );

  @override
  Future<Duration> verifyPassword(String password) async {
    verifyCalls += 1;
    return windowToReturn;
  }
}

void main() {
  tearDown(() {
    AppConfig.requireForumPasswordReentryOverride = null;
  });

  group('AppConfig.requireForumPasswordReentry', () {
    test('defaults to false and respects test override', () {
      expect(AppConfig.requireForumPasswordReentry, isFalse);

      AppConfig.requireForumPasswordReentryOverride = true;
      expect(AppConfig.requireForumPasswordReentry, isTrue);
    });
  });

  group('StepUpAuth', () {
    test('tracks verification window and expires after 2 minutes', () async {
      var now = DateTime(2026, 12, 28, 12, 0, 0);
      final repo = _FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          stepUpAuthClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(stepUpAuthProvider.notifier);
      expect(notifier.isVerified, isFalse);

      await notifier.verifyPassword('secret');
      expect(repo.verifyCalls, 1);
      expect(notifier.isVerified, isTrue);

      now = now.add(const Duration(seconds: 119));
      expect(notifier.isVerified, isTrue);

      now = now.add(const Duration(seconds: 1));
      expect(notifier.isVerified, isFalse);
    });

    test('reset clears verification window immediately', () async {
      final now = DateTime(2026, 12, 28, 12, 0, 0);
      final repo = _FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          stepUpAuthClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(stepUpAuthProvider.notifier);
      await notifier.verifyPassword('secret');
      expect(notifier.isVerified, isTrue);

      notifier.reset();
      expect(notifier.isVerified, isFalse);
    });
  });
}
