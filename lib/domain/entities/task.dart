import '../enums/task_category.dart';

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.category,
    required this.createdAt,
    this.notes = '',
    this.dueAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final TaskCategory category;
  final DateTime createdAt;
  final DateTime? dueAt;
  final DateTime? completedAt;

  bool get isCompleted => completedAt != null;

  Task copyWith({
    String? id,
    String? title,
    String? notes,
    TaskCategory? category,
    DateTime? createdAt,
    DateTime? dueAt,
    DateTime? completedAt,
    bool clearDueAt = false,
    bool clearCompletedAt = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      dueAt: clearDueAt ? null : dueAt ?? this.dueAt,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Task &&
            runtimeType == other.runtimeType &&
            id == other.id &&
            title == other.title &&
            notes == other.notes &&
            category == other.category &&
            createdAt == other.createdAt &&
            dueAt == other.dueAt &&
            completedAt == other.completedAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      notes,
      category,
      createdAt,
      dueAt,
      completedAt,
    );
  }
}
