import '../../domain/entities/task.dart';
import '../../domain/enums/task_category.dart';

class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.notes,
    required this.category,
    required this.createdAt,
    required this.dueAt,
    required this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final TaskCategory category;
  final DateTime createdAt;
  final DateTime? dueAt;
  final DateTime? completedAt;

  factory TaskModel.fromEntity(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      notes: task.notes,
      category: task.category,
      createdAt: task.createdAt,
      dueAt: task.dueAt,
      completedAt: task.completedAt,
    );
  }

  factory TaskModel.fromJson(Map<String, Object?> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String? ?? '',
      category: TaskCategory.fromName(json['category'] as String? ?? ''),
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueAt: _parseNullableDate(json['dueAt']),
      completedAt: _parseNullableDate(json['completedAt']),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'category': category.name,
      'createdAt': createdAt.toIso8601String(),
      'dueAt': dueAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  Task toEntity() {
    return Task(
      id: id,
      title: title,
      notes: notes,
      category: category,
      createdAt: createdAt,
      dueAt: dueAt,
      completedAt: completedAt,
    );
  }

  static DateTime? _parseNullableDate(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }
    return DateTime.parse(value);
  }
}
