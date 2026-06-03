import 'package:todo_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../bloc/task/task_bloc.dart';
import '../widgets/task_card.dart';
import '../widgets/task_editor_sheet.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({required this.title, this.filter, super.key});

  final String title;
  final bool Function(Task task)? filter;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            final query = state.searchQuery.trim().toLowerCase();
            final tasks = state.tasks.where(widget.filter ?? (_) => true).where(
              (task) {
                return query.isEmpty ||
                    task.title.toLowerCase().contains(query) ||
                    task.notes.toLowerCase().contains(query);
              },
            ).toList();

            return Stack(
              children: [
                CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(28, 36, 28, 24),
                      sliver: SliverToBoxAdapter(
                        child: Row(
                          children: [
                            Icon(
                              Icons.format_list_bulleted,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 18),
                            Text(
                              widget.title,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    fontWeight: FontWeight.w800,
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
                        padding: const EdgeInsets.fromLTRB(28, 0, 28, 118),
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
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    minimum: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).inputDecorationTheme.fillColor,
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 22,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: TextField(
                              key: const ValueKey('search-screen-field'),
                              controller: _controller,
                              autofocus: true,
                              onChanged: (query) => context
                                  .read<TaskBloc>()
                                  .add(TaskSearchChanged(query)),
                              decoration: InputDecoration(
                                hintText: l10n.searchTasks,
                                prefixIcon: const Icon(Icons.search),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Material(
                          color: Theme.of(context).cardTheme.color,
                          shape: const CircleBorder(),
                          elevation: 10,
                          shadowColor: Colors.black.withValues(alpha: 0.12),
                          child: IconButton(
                            key: const ValueKey('close-search-button'),
                            onPressed: () {
                              context.read<TaskBloc>().add(
                                const TaskSearchChanged(''),
                              );
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.close, size: 32),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
