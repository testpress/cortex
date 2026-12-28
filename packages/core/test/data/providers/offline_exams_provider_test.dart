import 'package:core/data/data.dart';
import 'package:core/data/repositories/offline_exams_list_repository.dart';
import 'package:core/data/services/offline_exam_sync_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    AppConfig.enableOfflineExamsOverride = null;
  });

  group('OfflineExams when AppConfig.enableOfflineExams is false', () {
    test(
      'build yields empty list and deleteExam/syncExam are no-ops',
      () async {
        AppConfig.enableOfflineExamsOverride = false;
        var repoAccessed = false;
        var syncServiceAccessed = false;

        final container = ProviderContainer(
          overrides: [
            offlineExamsListRepositoryProvider.overrideWith((ref) async {
              repoAccessed = true;
              throw StateError('Should not be accessed');
            }),
            offlineExamSyncServiceProvider.overrideWith((ref) async {
              syncServiceAccessed = true;
              throw StateError('Should not be accessed');
            }),
          ],
        );
        addTearDown(container.dispose);

        final exams = await container.read(offlineExamsProvider.future);
        expect(exams, isEmpty);

        await container.read(offlineExamsProvider.notifier).deleteExam(1);
        final synced = await container
            .read(offlineExamsProvider.notifier)
            .syncExam(1);

        expect(synced, isFalse);
        expect(repoAccessed, isFalse);
        expect(syncServiceAccessed, isFalse);
      },
    );
  });
}
