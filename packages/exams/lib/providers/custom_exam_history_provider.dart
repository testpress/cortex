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

  Future<CustomExamAttemptDto> renameAttempt({
    required String id,
    required String newTitle,
  }) async {
    final repository = ref.read(customExamRepositoryProvider);
    final updatedItem = await repository.renameCustomTest(
      courseId: courseId,
      customTestId: id,
      title: newTitle,
    );
    state.whenData((items) {
      final resolvedTitle = updatedItem.title.isNotEmpty
          ? updatedItem.title
          : newTitle;
      final updated = items.map((item) {
        if (item.id.toString() == id) {
          // Preserve all existing card metadata in case PATCH omits fields.
          return item.copyWith(title: resolvedTitle);
        }
        return item;
      }).toList();
      state = AsyncData(updated);
    });
    return updatedItem;
  }
}
