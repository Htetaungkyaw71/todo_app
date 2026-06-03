part of 'task_bloc.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

final class TaskSubscriptionRequested extends TaskEvent {
  const TaskSubscriptionRequested();
}

final class TaskUpsertRequested extends TaskEvent {
  const TaskUpsertRequested(this.task, {this.completer});

  final Task task;
  final Completer<void>? completer;

  @override
  List<Object?> get props => [task, completer];
}

final class TaskDeleteRequested extends TaskEvent {
  const TaskDeleteRequested(this.id, {this.completer});

  final String id;
  final Completer<void>? completer;

  @override
  List<Object?> get props => [id, completer];
}

final class TaskCompletionToggled extends TaskEvent {
  const TaskCompletionToggled({required this.id, required this.isCompleted});

  final String id;
  final bool isCompleted;

  @override
  List<Object?> get props => [id, isCompleted];
}

final class TaskCategorySelected extends TaskEvent {
  const TaskCategorySelected(this.category);

  final TaskCategory? category;

  @override
  List<Object?> get props => [category];
}

final class TaskSearchChanged extends TaskEvent {
  const TaskSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class TaskLayoutToggled extends TaskEvent {
  const TaskLayoutToggled();
}
