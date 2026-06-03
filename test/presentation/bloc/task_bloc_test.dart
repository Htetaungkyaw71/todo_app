import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:todo_app/domain/entities/task.dart';
import 'package:todo_app/domain/enums/task_category.dart';
import 'package:todo_app/domain/repositories/task_repository.dart';
import 'package:todo_app/domain/usecases/delete_task.dart';
import 'package:todo_app/domain/usecases/toggle_task_completion.dart';
import 'package:todo_app/domain/usecases/upsert_task.dart';
import 'package:todo_app/domain/usecases/watch_tasks.dart';
import 'package:todo_app/presentation/bloc/task/task_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeTaskRepository repository;

  setUp(() {
    repository = _FakeTaskRepository();
  });

  TaskBloc buildBloc() {
    return TaskBloc(
      watchTasks: WatchTasks(repository),
      upsertTask: UpsertTask(repository),
      deleteTask: DeleteTask(repository),
      toggleCompletion: ToggleTaskCompletion(repository),
    );
  }

  blocTest<TaskBloc, TaskState>(
    'emits loading then success when tasks stream updates',
    build: buildBloc,
    act: (bloc) {
      repository.emit([
        Task(
          id: 'task-1',
          title: 'Plan sprint',
          category: TaskCategory.work,
          createdAt: DateTime(2026, 6, 2),
        ),
      ]);
      bloc.add(const TaskSubscriptionRequested());
    },
    expect: () => [
      isA<TaskState>().having(
        (state) => state.status,
        'status',
        TaskStatus.loading,
      ),
      isA<TaskState>()
          .having((state) => state.status, 'status', TaskStatus.success)
          .having((state) => state.tasks.length, 'task count', 1),
    ],
  );

  blocTest<TaskBloc, TaskState>(
    'updates search query for visible task filtering',
    build: buildBloc,
    seed: () => TaskState(
      status: TaskStatus.success,
      tasks: [
        Task(
          id: 'task-1',
          title: 'Plan sprint',
          category: TaskCategory.work,
          createdAt: DateTime(2026, 6, 2),
        ),
        Task(
          id: 'task-2',
          title: 'Buy rice',
          category: TaskCategory.personal,
          createdAt: DateTime(2026, 6, 2),
        ),
      ],
    ),
    act: (bloc) => bloc.add(const TaskSearchChanged('rice')),
    expect: () => [
      isA<TaskState>()
          .having((state) => state.searchQuery, 'searchQuery', 'rice')
          .having((state) => state.visibleTasks.length, 'visible count', 1),
    ],
  );
}

class _FakeTaskRepository implements TaskRepository {
  final _controller = StreamController<List<Task>>.broadcast();
  final List<Task> _tasks = [];

  void emit(List<Task> tasks) {
    _tasks
      ..clear()
      ..addAll(tasks);
    _controller.add(List.unmodifiable(_tasks));
  }

  @override
  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);
    _controller.add(List.unmodifiable(_tasks));
  }

  @override
  Future<List<Task>> getTasks() async => List.unmodifiable(_tasks);

  @override
  Future<void> toggleCompletion(String id, {required bool isCompleted}) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    final task = _tasks[index];
    _tasks[index] = task.copyWith(
      completedAt: isCompleted ? DateTime(2026, 6, 2) : null,
      clearCompletedAt: !isCompleted,
    );
    _controller.add(List.unmodifiable(_tasks));
  }

  @override
  Future<void> upsertTask(Task task) async {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) {
      _tasks.add(task);
    } else {
      _tasks[index] = task;
    }
    _controller.add(List.unmodifiable(_tasks));
  }

  @override
  Stream<List<Task>> watchTasks() async* {
    yield List.unmodifiable(_tasks);
    yield* _controller.stream;
  }
}
