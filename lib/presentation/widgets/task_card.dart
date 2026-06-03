import 'package:flutter/material.dart';
import 'package:todo_app/l10n/app_localizations.dart';

import '../../domain/entities/task.dart';
import 'category_label.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    required this.task,
    required this.onToggle,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final Task task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final dueAt = task.dueAt;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('task-card-${task.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                key: ValueKey('task-checkbox-${task.id}'),
                value: task.isCompleted,
                shape: const CircleBorder(),
                side: BorderSide(color: colorScheme.primary, width: 2),
                activeColor: colorScheme.primary,
                onChanged: (value) => onToggle(value ?? false),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      task.title,
                      maxLines: compact ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        fontWeight: FontWeight.w500,
                        fontSize: 20,
                      ),
                    ),
                    if (task.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.notes,
                        maxLines: compact ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (dueAt != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9F4F5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 16,
                                  color: Color(0xFFE05162),
                                ),
                                Text(
                                  '${MaterialLocalizations.of(context).formatMediumDate(dueAt)} ${l10n.dateTimeAt} ${TimeOfDay.fromDateTime(dueAt).format(context)}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: const Color(0xFFE05162),
                                    fontWeight: FontWeight.w600,
                                  ),
                                  softWrap: true,
                                ),
                              ],
                            ),
                          ),
                        if (dueAt == null)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(task.category.label(context)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
