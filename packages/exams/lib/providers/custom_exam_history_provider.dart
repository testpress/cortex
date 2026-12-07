import 'package:core/data/data.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../repositories/custom_exam_repository.dart';

part 'custom_exam_history_provider.g.dart';

@riverpod
class CustomExamHistory extends _$CustomExamHistory {
  @override
  FutureOr<List<CustomExamAttemptDto>> build(String courseId) async {
    final repository = ref.watch(customExamRepositoryProvider);
    return await repository.getCustomTestHistory(courseId);
  }

  void renameAttempt(String id, String newTitle) {
    state.whenData((items) {
      final updated = items.map((item) {
        if (item.id.toString() == id) {
          return item.copyWith(title: newTitle);
        }
        return item;
      }).toList();
      state = AsyncData(updated);
    });
  }
}
