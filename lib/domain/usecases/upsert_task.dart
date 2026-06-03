import '../entities/task.dart';
import '../repositories/task_repository.dart';

class UpsertTask {
  const UpsertTask(this._repository);

  final TaskRepository _repository;

  Future<void> call(Task task) => _repository.upsertTask(task);
}
