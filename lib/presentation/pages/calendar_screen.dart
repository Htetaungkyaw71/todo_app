import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/l10n/app_localizations.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../domain/entities/task.dart';
import '../bloc/task/task_bloc.dart';
import '../widgets/task_card.dart';
import '../widgets/task_editor_sheet.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.calendar)),
      body: Hero(
        tag: 'metric-calendar',
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          child: BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              final selectedTasks = state.tasks
                  .where((task) => _isSameDate(task, _selectedDay))
                  .toList();
              return Column(
                children: [
                  TableCalendar<Task>(
                    firstDay: DateTime.utc(2020),
                    lastDay: DateTime.utc(2035, 12, 31),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
                    eventLoader: (day) => state.tasks
                        .where((task) => _isSameDate(task, day))
                        .toList(),
                    calendarFormat: CalendarFormat.month,
                    availableCalendarFormats: {
                      CalendarFormat.month: l10n.calendarFormatMonth,
                      CalendarFormat.twoWeeks: l10n.calendarFormatTwoWeeks,
                      CalendarFormat.week: l10n.calendarFormatWeek,
                    },
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.tasksForDate,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: selectedTasks.isEmpty
                        ? Center(child: Text(l10n.emptyTasks))
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                            itemBuilder: (context, index) {
                              final task = selectedTasks[index];
                              return TaskCard(
                                task: task,
                                onTap: () =>
                                    showTaskEditorSheet(context, task: task),
                                onToggle: (value) =>
                                    context.read<TaskBloc>().add(
                                      TaskCompletionToggled(
                                        id: task.id,
                                        isCompleted: value,
                                      ),
                                    ),
                              );
                            },
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemCount: selectedTasks.length,
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  bool _isSameDate(Task task, DateTime day) {
    final dueAt = task.dueAt;
    return dueAt != null &&
        dueAt.year == day.year &&
        dueAt.month == day.month &&
        dueAt.day == day.day;
  }
}
