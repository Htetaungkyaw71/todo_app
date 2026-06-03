import 'dart:async';
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';

import '../../core/error/app_exception.dart';
import '../../core/services/encryption_service.dart';
import '../models/task_model.dart';

abstract interface class TaskLocalDataSource {
  Stream<List<TaskModel>> watchTasks();

  Future<List<TaskModel>> getTasks();

  Future<void> upsertTask(TaskModel task);

  Future<void> deleteTask(String id);
}

@LazySingleton(as: TaskLocalDataSource)
class HiveTaskLocalDataSource implements TaskLocalDataSource {
  HiveTaskLocalDataSource(this._encryptionService);

  static const _boxName = 'encrypted_tasks';

  final EncryptionService _encryptionService;
  Box<String>? _box;

  Future<void> initialize() async {
    await _openBox();
  }

  @override
  Stream<List<TaskModel>> watchTasks() async* {
    final box = await _openBox();
    yield await getTasks();
    await for (final _ in box.watch()) {
      yield await getTasks();
    }
  }

  @override
  Future<List<TaskModel>> getTasks() async {
    try {
      final box = await _openBox();
      final tasks = <TaskModel>[];
      for (final encryptedPayload in box.values) {
        final json = await _encryptionService.decryptJson(encryptedPayload);
        final map = jsonDecode(json) as Map<String, Object?>;
        tasks.add(TaskModel.fromJson(map));
      }
      tasks.sort((a, b) {
        final aDate = a.dueAt ?? a.createdAt;
        final bDate = b.dueAt ?? b.createdAt;
        return aDate.compareTo(bDate);
      });
      return tasks;
    } catch (error) {
      if (error is AppException) {
        rethrow;
      }
      throw StorageException('Unable to read tasks from local storage', error);
    }
  }

  @override
  Future<void> upsertTask(TaskModel task) async {
    try {
      final box = await _openBox();
      final encryptedPayload = await _encryptionService.encryptJson(
        jsonEncode(task.toJson()),
      );
      await box.put(task.id, encryptedPayload);
    } catch (error) {
      if (error is AppException) {
        rethrow;
      }
      throw StorageException('Unable to save task to local storage', error);
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      final box = await _openBox();
      await box.delete(id);
    } catch (error) {
      throw StorageException('Unable to delete task from local storage', error);
    }
  }

  Future<Box<String>> _openBox() async {
    final existingBox = _box;
    if (existingBox != null && existingBox.isOpen) {
      return existingBox;
    }
    if (!Hive.isBoxOpen(_boxName)) {
      _box = await Hive.openBox<String>(_boxName);
    } else {
      _box = Hive.box<String>(_boxName);
    }
    return _box!;
  }
}
