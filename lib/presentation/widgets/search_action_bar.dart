import 'package:flutter/material.dart';
import 'package:todo_app/l10n/app_localizations.dart';

class SearchActionBar extends StatelessWidget {
  const SearchActionBar({
    required this.onSearchChanged,
    required this.onCreatePressed,
    this.onSearchTap,
    this.bottomInset = 18,
    this.showSearch = true,
    super.key,
  });

  final ValueChanged<String> onSearchChanged;
  final VoidCallback onCreatePressed;
  final VoidCallback? onSearchTap;
  final double bottomInset;
  final bool showSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      minimum: EdgeInsets.fromLTRB(28, 8, 28, bottomInset),
      child: Row(
        children: [
          if (showSearch)
            Expanded(
              child: GestureDetector(
                key: const ValueKey('task-search-pill'),
                behavior: HitTestBehavior.opaque,
                onTap: onSearchTap,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).inputDecorationTheme.fillColor,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 22,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: onSearchTap == null
                      ? TextField(
                          key: const ValueKey('task-search-field'),
                          onChanged: onSearchChanged,
                          decoration: InputDecoration(
                            hintText: l10n.searchTasks,
                            prefixIcon: const Icon(Icons.search),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search),
                              const SizedBox(width: 14),
                              Text(
                                l10n.searchTasks,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            )
          else
            const Spacer(),
          if (showSearch) const SizedBox(width: 18),
          SizedBox.square(
            dimension: 58,
            child: FloatingActionButton(
              key: const ValueKey('create-task-button'),
              onPressed: onCreatePressed,
              elevation: 10,
              hoverElevation: 10,
              focusElevation: 10,
              highlightElevation: 10,
              shape: const CircleBorder(),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              splashColor: Colors.transparent,
              child: const Icon(Icons.add, size: 30),
            ),
          ),
        ],
      ),
    );
  }
}
