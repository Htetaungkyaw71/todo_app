part of 'task_bloc.dart';

enum TaskStatus { initial, loading, success, failure }

class TaskState extends Equatable {
  const TaskState({
    this.status = TaskStatus.initial,
    this.tasks = const [],
    this.selectedCategory,
    this.searchQuery = '',
    this.isGrid = false,
    this.errorMessage,
  });

  final TaskStatus status;
  final List<Task> tasks;
  final TaskCategory? selectedCategory;
  final String searchQuery;
  final bool isGrid;
  final String? errorMessage;

  List<Task> get visibleTasks {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return tasks.where((task) {
      final matchesCategory =
          selectedCategory == null || task.category == selectedCategory;
      final matchesQuery =
          normalizedQuery.isEmpty ||
          task.title.toLowerCase().contains(normalizedQuery) ||
          task.notes.toLowerCase().contains(normalizedQuery);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  int get todayCount {
    final now = DateTime.now();
    return tasks.where((task) {
      final dueAt = task.dueAt;
      return dueAt != null &&
          dueAt.year == now.year &&
          dueAt.month == now.month &&
          dueAt.day == now.day;
    }).length;
  }

  int get completedCount => tasks.where((task) => task.isCompleted).length;

  TaskState copyWith({
    TaskStatus? status,
    List<Task>? tasks,
    TaskCategory? selectedCategory,
    String? searchQuery,
    bool? isGrid,
    String? errorMessage,
    bool clearSelectedCategory = false,
    bool clearError = false,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      selectedCategory: clearSelectedCategory
          ? null
          : selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      isGrid: isGrid ?? this.isGrid,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    tasks,
    selectedCategory,
    searchQuery,
    isGrid,
    errorMessage,
  ];
}
