import 'package:todo_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../bloc/task/task_bloc.dart';
import '../widgets/search_action_bar.dart';
import '../widgets/task_card.dart';
import '../widgets/task_editor_sheet.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({
    required this.title,
    required this.heroTag,
    required this.filter,
    super.key,
  });

  final String title;
  final String heroTag;
  final bool Function(Task task) filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: SearchActionBar(
          onCreatePressed: () => showTaskEditorSheet(context),
          onSearchChanged: (_) {},
          showSearch: false,
        ),
      ),
      body: SafeArea(
        child: Hero(
          tag: heroTag,
          child: Material(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                final tasks = state.tasks.where(filter).toList();

                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: Icon(
                                Icons.format_list_bulleted,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (tasks.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: Text(l10n.emptyTasks)),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                        sliver: SliverList.separated(
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return TaskCard(
                              task: task,
                              onTap: () =>
                                  showTaskEditorSheet(context, task: task),
                              onToggle: (value) => context.read<TaskBloc>().add(
                                TaskCompletionToggled(
                                  id: task.id,
                                  isCompleted: value,
                                ),
                              ),
                            );
                          },
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemCount: tasks.length,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
