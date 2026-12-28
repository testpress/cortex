import 'package:core/data/data.dart';
import 'package:exams/providers/exam_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppConfig.enableOfflineExamsOverride = null;
  });

  group(
    'offlineExamDownloadProvider when AppConfig.enableOfflineExams is false',
    () {
      test(
        'yields null without accessing offlineExamRepositoryFactoryProvider',
        () async {
          AppConfig.enableOfflineExamsOverride = false;
          var repoAccessed = false;

          final container = ProviderContainer(
            overrides: [
              offlineExamRepositoryFactoryProvider('test-id').overrideWith((
                ref,
              ) async {
                repoAccessed = true;
                throw StateError('Should not be accessed');
              }),
            ],
          );
          addTearDown(container.dispose);

          final result = await container.read(
            offlineExamDownloadProvider('test-id').future,
          );

          expect(result, isNull);
          expect(repoAccessed, isFalse);
        },
      );
    },
  );
}
