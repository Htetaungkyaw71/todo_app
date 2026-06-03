import '../repositories/task_repository.dart';

class ToggleTaskCompletion {
  const ToggleTaskCompletion(this._repository);

  final TaskRepository _repository;

  Future<void> call(String id, {required bool isCompleted}) {
    return _repository.toggleCompletion(id, isCompleted: isCompleted);
  }
}
