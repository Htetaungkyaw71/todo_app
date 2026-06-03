import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

import '../../../domain/entities/task.dart';
import '../../../domain/enums/task_category.dart';
import '../../../domain/usecases/delete_task.dart';
import '../../../domain/usecases/toggle_task_completion.dart';
import '../../../domain/usecases/upsert_task.dart';
import '../../../domain/usecases/watch_tasks.dart';

part 'task_event.dart';
part 'task_state.dart';

@injectable
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc({
    required this.watchTasks,
    required this.upsertTask,
    required this.deleteTask,
    required this.toggleCompletion,
  }) : super(const TaskState()) {
    on<TaskSubscriptionRequested>(_onSubscriptionRequested);
    on<TaskUpsertRequested>(_onUpsertRequested);
    on<TaskDeleteRequested>(_onDeleteRequested);
    on<TaskCompletionToggled>(_onCompletionToggled);
    on<TaskCategorySelected>(_onCategorySelected);
    on<TaskSearchChanged>(_onSearchChanged);
    on<TaskLayoutToggled>(_onLayoutToggled);
    on<_TasksChanged>(_onTasksChanged);
    on<_TasksLoadFailed>(_onTasksLoadFailed);
  }

  final WatchTasks watchTasks;
  final UpsertTask upsertTask;
  final DeleteTask deleteTask;
  final ToggleTaskCompletion toggleCompletion;
  StreamSubscription<List<Task>>? _tasksSubscription;

  Future<void> _onSubscriptionRequested(
    TaskSubscriptionRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(status: TaskStatus.loading, clearError: true));
    await _tasksSubscription?.cancel();
    _tasksSubscription = watchTasks().listen(
      (tasks) => add(_TasksChanged(tasks)),
      onError: (Object error) => add(_TasksLoadFailed(error.toString())),
    );
  }

  Future<void> _onUpsertRequested(
    TaskUpsertRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await upsertTask(event.task);
      event.completer?.complete();
    } catch (error) {
      event.completer?.completeError(error);
      emit(state.copyWith(status: TaskStatus.failure, errorMessage: '$error'));
    }
  }

  Future<void> _onDeleteRequested(
    TaskDeleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await deleteTask(event.id);
      event.completer?.complete();
    } catch (error) {
      event.completer?.completeError(error);
      emit(state.copyWith(status: TaskStatus.failure, errorMessage: '$error'));
    }
  }

  Future<void> _onCompletionToggled(
    TaskCompletionToggled event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await toggleCompletion(event.id, isCompleted: event.isCompleted);
    } catch (error) {
      emit(state.copyWith(status: TaskStatus.failure, errorMessage: '$error'));
    }
  }

  void _onCategorySelected(
    TaskCategorySelected event,
    Emitter<TaskState> emit,
  ) {
    emit(
      state.copyWith(
        selectedCategory: event.category,
        clearSelectedCategory: event.category == null,
      ),
    );
  }

  void _onSearchChanged(TaskSearchChanged event, Emitter<TaskState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onLayoutToggled(TaskLayoutToggled event, Emitter<TaskState> emit) {
    emit(state.copyWith(isGrid: !state.isGrid));
  }

  void _onTasksChanged(_TasksChanged event, Emitter<TaskState> emit) {
    emit(
      state.copyWith(
        status: TaskStatus.success,
        tasks: event.tasks,
        clearError: true,
      ),
    );
  }

  void _onTasksLoadFailed(_TasksLoadFailed event, Emitter<TaskState> emit) {
    emit(
      state.copyWith(status: TaskStatus.failure, errorMessage: event.message),
    );
  }

  @override
  Future<void> close() async {
    await _tasksSubscription?.cancel();
    return super.close();
  }
}

final class _TasksChanged extends TaskEvent {
  const _TasksChanged(this.tasks);

  final List<Task> tasks;

  @override
  List<Object?> get props => [tasks];
}

final class _TasksLoadFailed extends TaskEvent {
  const _TasksLoadFailed(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
