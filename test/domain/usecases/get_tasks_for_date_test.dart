import 'package:todo_app/domain/entities/task.dart';
import 'package:todo_app/domain/enums/task_category.dart';
import 'package:todo_app/domain/usecases/get_tasks_for_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('returns only tasks due on the selected date', () {
    final useCase = GetTasksForDate();
    final selectedDate = DateTime(2026, 6, 2);
    final tasks = [
      Task(
        id: '1',
        title: 'Today',
        category: TaskCategory.todo,
        createdAt: selectedDate,
        dueAt: DateTime(2026, 6, 2, 9),
      ),
      Task(
        id: '2',
        title: 'Tomorrow',
        category: TaskCategory.work,
        createdAt: selectedDate,
        dueAt: DateTime(2026, 6, 3, 9),
      ),
    ];

    expect(useCase(tasks, selectedDate).map((task) => task.id), ['1']);
  });
}
