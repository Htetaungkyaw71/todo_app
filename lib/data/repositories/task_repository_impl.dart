import 'package:injectable/injectable.dart';

import '../../core/services/notification_service.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/settings_local_data_source.dart';
import '../datasources/task_local_data_source.dart';
import '../models/task_model.dart';

@LazySingleton(as: TaskRepository)
class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(
    this._localDataSource,
    this._settingsLocalDataSource,
    this._notificationService,
  );

  final TaskLocalDataSource _localDataSource;
  final SettingsLocalDataSource _settingsLocalDataSource;
  final NotificationService _notificationService;

  @override
  Stream<List<Task>> watchTasks() {
    return _localDataSource.watchTasks().map(
      (models) => models.map((model) => model.toEntity()).toList(),
    );
  }

  @override
  Future<List<Task>> getTasks() async {
    final models = await _localDataSource.getTasks();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> upsertTask(Task task) async {
    await _localDataSource.upsertTask(TaskModel.fromEntity(task));
    final settings = await _settingsLocalDataSource.getSettings();
    if (settings.notificationsEnabled && task.completedAt == null) {
      await _notificationService.scheduleTaskReminder(task);
    } else {
      await _notificationService.cancelTaskReminder(task.id);
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    await _localDataSource.deleteTask(id);
    await _notificationService.cancelTaskReminder(id);
  }

  @override
  Future<void> toggleCompletion(String id, {required bool isCompleted}) async {
    final tasks = await getTasks();
    final task = tasks.firstWhere((item) => item.id == id);
    await upsertTask(
      task.copyWith(
        completedAt: isCompleted ? DateTime.now() : null,
        clearCompletedAt: !isCompleted,
      ),
    );
  }
}
