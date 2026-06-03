import '../entities/task.dart';

class GetTasksForDate {
  const GetTasksForDate();

  List<Task> call(List<Task> tasks, DateTime date) {
    return tasks.where((task) {
      final dueAt = task.dueAt;
      if (dueAt == null) {
        return false;
      }
      return dueAt.year == date.year &&
          dueAt.month == date.month &&
          dueAt.day == date.day;
    }).toList();
  }
}
