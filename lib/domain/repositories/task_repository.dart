import '../entities/task.dart';

abstract interface class TaskRepository {
  Stream<List<Task>> watchTasks();

  Future<List<Task>> getTasks();

  Future<void> upsertTask(Task task);

  Future<void> deleteTask(String id);

  Future<void> toggleCompletion(String id, {required bool isCompleted});
}
