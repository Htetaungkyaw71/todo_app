import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo_app/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/task.dart';
import '../../domain/enums/task_category.dart';
import '../bloc/task/task_bloc.dart';
import 'category_label.dart';

Future<void> showTaskEditorSheet(BuildContext context, {Task? task}) {
  final taskBloc = context.read<TaskBloc>();
  return Navigator.of(context)
      .push<_TaskEditorResult>(
        MaterialPageRoute<_TaskEditorResult>(
          builder: (_) => TaskEditorScreen(
            task: task,
            onSave: (nextTask) {
              final completer = Completer<void>();
              taskBloc.add(TaskUpsertRequested(nextTask, completer: completer));
              return completer.future;
            },
            onDelete: (id) {
              final completer = Completer<void>();
              taskBloc.add(TaskDeleteRequested(id, completer: completer));
              return completer.future;
            },
          ),
        ),
      )
      .then((result) async {
        if (result == null || !context.mounted) {
          return;
        }
        final l10n = AppLocalizations.of(context);
        final details = switch (result) {
          _TaskEditorResult.created => (
            title: l10n.taskCreated,
            message: l10n.taskCreatedMessage,
          ),
          _TaskEditorResult.updated => (
            title: l10n.taskUpdated,
            message: l10n.taskUpdatedMessage,
          ),
          _TaskEditorResult.deleted => (
            title: l10n.taskDeleted,
            message: l10n.taskDeletedMessage,
          ),
        };
        await _showTaskSuccessDialog(
          context,
          title: details.title,
          message: details.message,
        );
      });
}

enum _TaskEditorResult { created, updated, deleted }

class TaskEditorScreen extends StatefulWidget {
  const TaskEditorScreen({
    required this.onSave,
    this.task,
    this.onDelete,
    super.key,
  });

  final Task? task;
  final Future<void> Function(Task task) onSave;
  final Future<void> Function(String id)? onDelete;

  @override
  State<TaskEditorScreen> createState() => _TaskEditorScreenState();
}

class _TaskEditorScreenState extends State<TaskEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  TaskCategory _category = TaskCategory.todo;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    if (task != null) {
      _titleController.text = task.title;
      _notesController.text = task.notes;
      _category = task.category;
      _selectedDate = task.dueAt;
      if (task.dueAt != null) {
        _selectedTime = TimeOfDay.fromDateTime(task.dueAt!);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final task = widget.task;
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(task == null ? l10n.newTask : l10n.editTask),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
            children: [
              TextFormField(
                key: const ValueKey('task-title-field'),
                controller: _titleController,
                decoration: InputDecoration(labelText: l10n.title),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.titleRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(labelText: l10n.notes),
              ),
              const SizedBox(height: 22),
              Text(
                l10n.category,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  final tileWidth = (constraints.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: TaskCategory.values.map((category) {
                      return SizedBox(
                        width: tileWidth,
                        child: _CategoryTile(
                          category: category,
                          selected: _category == category,
                          onTap: () => setState(() => _category = category),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _DateTimeCard(
                      icon: const Icon(Icons.event),
                      label: _selectedDate == null
                          ? l10n.pickDate
                          : MaterialLocalizations.of(
                              context,
                            ).formatCompactDate(_selectedDate!),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _DateTimeCard(
                      icon: const Icon(Icons.schedule),
                      label: _selectedTime == null
                          ? l10n.pickTime
                          : _selectedTime!.format(context),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              FilledButton(
                key: const ValueKey('save-task-button'),
                onPressed: _isSaving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(l10n.saveTask),
              ),
              if (task != null && widget.onDelete != null) ...[
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  key: const ValueKey('delete-task-button'),
                  onPressed: _isSaving ? null : () => _delete(task.id),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.deleteTask),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    backgroundColor: colorScheme.errorContainer,
                    foregroundColor: colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (selected != null) {
      setState(() => _selectedDate = selected);
    }
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (selected != null) {
      setState(() => _selectedTime = selected);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);

    final dueAt = _selectedDate == null
        ? null
        : DateTime(
            _selectedDate!.year,
            _selectedDate!.month,
            _selectedDate!.day,
            _selectedTime?.hour ?? 9,
            _selectedTime?.minute ?? 0,
          );
    final existing = widget.task;
    try {
      await widget.onSave(
        Task(
          id: existing?.id ?? const Uuid().v4(),
          title: _titleController.text.trim(),
          notes: _notesController.text.trim(),
          category: _category,
          createdAt: existing?.createdAt ?? DateTime.now(),
          dueAt: dueAt,
          completedAt: existing?.completedAt,
        ),
      );
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(
        existing == null
            ? _TaskEditorResult.created
            : _TaskEditorResult.updated,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      _showError(context, error);
    }
  }

  Future<void> _delete(String id) async {
    setState(() => _isSaving = true);
    try {
      await widget.onDelete!(id);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(_TaskEditorResult.deleted);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isSaving = false);
      _showError(context, error);
    }
  }

  void _showError(BuildContext context, Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error.toString()),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _DateTimeCard extends StatelessWidget {
  const _DateTimeCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).inputDecorationTheme.fillColor,
      borderRadius: BorderRadius.circular(24),
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          child: Row(
            children: [
              IconTheme(
                data: IconThemeData(color: colorScheme.primary, size: 22),
                child: icon,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TaskCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(category);
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(24),
      elevation: selected ? 8 : 0,
      shadowColor: color.withValues(alpha: 0.22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? color : Colors.transparent,
              width: 1.8,
            ),
          ),
          child: Row(
            children: [
              Icon(_categoryIcon(category), color: color, size: 25),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.label(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showTaskSuccessDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  await Future<void>.delayed(const Duration(milliseconds: 160));
  if (!context.mounted) {
    return;
  }
  final l10n = AppLocalizations.of(context);
  await showDialog<void>(
    context: context,
    builder: (context) {
      final colorScheme = Theme.of(context).colorScheme;
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        icon: Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.14),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.check_rounded,
            color: colorScheme.primary,
            size: 34,
          ),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: Text(l10n.done),
          ),
        ],
      );
    },
  );
}

IconData _categoryIcon(TaskCategory category) {
  return switch (category) {
    TaskCategory.todo => Icons.format_list_bulleted,
    TaskCategory.work => Icons.work_outline,
    TaskCategory.study => Icons.school_outlined,
    TaskCategory.personal => Icons.person_outline,
    TaskCategory.health => Icons.favorite_border,
  };
}

Color _categoryColor(TaskCategory category) {
  return switch (category) {
    TaskCategory.todo => const Color(0xFF2ED7B3),
    TaskCategory.work => const Color(0xFFE95166),
    TaskCategory.study => const Color(0xFF62A7E8),
    TaskCategory.personal => const Color(0xFFE8A13D),
    TaskCategory.health => const Color(0xFF58C98B),
  };
}
