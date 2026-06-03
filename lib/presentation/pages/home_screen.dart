import 'package:todo_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../../domain/enums/task_category.dart';
import '../bloc/task/task_bloc.dart';
import '../widgets/category_label.dart';
import '../widgets/metric_card.dart';
import '../widgets/search_action_bar.dart';
import '../widgets/task_editor_sheet.dart';
import 'calendar_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'task_detail_screen.dart';

enum _HomeLayout { card, list }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  _HomeLayout _layout = _HomeLayout.card;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: SearchActionBar(
          onSearchChanged: (query) =>
              context.read<TaskBloc>().add(TaskSearchChanged(query)),
          onSearchTap: () => Navigator.of(context).push(
            _animatedRoute<void>(
              SearchScreen(title: AppLocalizations.of(context).todo),
            ),
          ),
          onCreatePressed: () => showTaskEditorSheet(context),
        ),
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverSafeArea(
                bottom: false,
                sliver: SliverPadding(
                  padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
                  sliver: SliverToBoxAdapter(
                    child: _TopActionRow(
                      layout: _layout,
                      onLayoutChanged: (layout) =>
                          setState(() => _layout = layout),
                    ),
                  ),
                ),
              ),
              if (_layout == _HomeLayout.card) ...[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
                  sliver: SliverToBoxAdapter(child: _MetricsGrid(state: state)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(28, 34, 28, 0),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      AppLocalizations.of(context).myLists,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: Colors.grey,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(28, 22, 28, 120),
                  sliver: SliverGrid.builder(
                    key: const ValueKey('my-lists-grid'),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: MediaQuery.sizeOf(context).width >= 720
                          ? 4
                          : 2,
                      mainAxisExtent: 112,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemBuilder: (context, index) {
                      final cards = _ListCardData.items(context, state);
                      return _ListCard(data: cards[index]);
                    },
                    itemCount: _ListCardData.items(context, state).length,
                  ),
                ),
              ] else
                _ListDashboard(state: state),
            ],
          );
        },
      ),
    );
  }
}

class _TopActionRow extends StatelessWidget {
  const _TopActionRow({required this.layout, required this.onLayoutChanged});

  final _HomeLayout layout;
  final ValueChanged<_HomeLayout> onLayoutChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        _RoundIconButton(
          tooltip: l10n.settings,
          icon: Icons.settings_outlined,
          color: colorScheme.primary,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
        ),
        const Spacer(),
        _ViewModeButton(layout: layout, onChanged: onLayoutChanged),
      ],
    );
  }
}

class _ViewModeButton extends StatelessWidget {
  const _ViewModeButton({required this.layout, required this.onChanged});

  final _HomeLayout layout;
  final ValueChanged<_HomeLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('layout-toggle'),
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(28),
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: PopupMenuButton<_HomeLayout>(
        onSelected: onChanged,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        offset: const Offset(0, 12),
        itemBuilder: (context) => [
          PopupMenuItem(
            value: _HomeLayout.list,
            child: _ViewModeMenuRow(
              icon: Icons.format_list_bulleted,
              label: l10n.listView,
              selected: layout == _HomeLayout.list,
            ),
          ),
          PopupMenuItem(
            value: _HomeLayout.card,
            child: _ViewModeMenuRow(
              icon: Icons.grid_view_outlined,
              label: l10n.gridView,
              selected: layout == _HomeLayout.card,
            ),
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                layout == _HomeLayout.card
                    ? Icons.grid_view_outlined
                    : Icons.format_list_bulleted,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Icon(Icons.more_horiz, color: colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewModeMenuRow extends StatelessWidget {
  const _ViewModeMenuRow({
    required this.icon,
    required this.label,
    required this.selected,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 24,
          child: selected ? const Icon(Icons.check, size: 20) : null,
        ),
        const SizedBox(width: 8),
        Icon(icon),
        const SizedBox(width: 16),
        Text(label),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardTheme.color,
      shape: const CircleBorder(),
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        style: const ButtonStyle(
          overlayColor: WidgetStatePropertyAll(Colors.transparent),
        ),
        icon: Icon(icon, color: color),
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.state});

  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final now = DateTime.now();
        final cards = [
          MetricCard(
            heroTag: 'metric-all',
            icon: Icons.inventory_2_outlined,
            iconColor: const Color(0xFF62A7E8),
            label: l10n.homeAll,
            value: '${state.tasks.length}',
            onTap: () => _pushDetail(
              context,
              title: l10n.allTasks,
              heroTag: 'metric-all',
              filter: (_) => true,
            ),
          ),
          MetricCard(
            heroTag: 'metric-today',
            icon: Icons.wb_sunny_outlined,
            iconColor: const Color(0xFFFFD64D),
            label: l10n.homeToday,
            value: '${state.todayCount}',
            onTap: () => _pushDetail(
              context,
              title: l10n.todayTasks,
              heroTag: 'metric-today',
              filter: (task) => _isSameDate(task.dueAt, now),
            ),
          ),
          MetricCard(
            heroTag: 'metric-calendar',
            icon: Icons.calendar_month_outlined,
            iconColor: const Color(0xFFFF6377),
            label: l10n.calendar,
            value: '${state.tasks.where((task) => task.dueAt != null).length}',
            onTap: () => Navigator.of(
              context,
            ).push(_animatedRoute<void>(const CalendarScreen())),
          ),
          MetricCard(
            heroTag: 'metric-completed',
            icon: Icons.check_outlined,
            iconColor: const Color(0xFF8A8A8A),
            label: l10n.homeCompleted,
            value: '${state.completedCount}',
            onTap: () => _pushDetail(
              context,
              title: l10n.completedTasks,
              heroTag: 'metric-completed',
              filter: (task) => task.isCompleted,
            ),
          ),
        ];
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: constraints.maxWidth >= 720 ? 4 : 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            mainAxisExtent: 112,
          ),
          itemBuilder: (context, index) => cards[index],
          itemCount: cards.length,
        );
      },
    );
  }

  void _pushDetail(
    BuildContext context, {
    required String title,
    required String heroTag,
    required bool Function(Task task) filter,
  }) {
    Navigator.of(context).push(
      _animatedRoute<void>(
        TaskDetailScreen(title: title, heroTag: heroTag, filter: filter),
      ),
    );
  }

  bool _isSameDate(DateTime? left, DateTime right) {
    return left != null &&
        left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}

class _ListDashboard extends StatelessWidget {
  const _ListDashboard({required this.state});

  final TaskState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SliverMainAxisGroup(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
          sliver: SliverToBoxAdapter(
            child: _DashboardRowGroup(
              rows: _MetricRowData.items(context, state),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(28, 34, 28, 0),
          sliver: SliverToBoxAdapter(
            child: Text(
              l10n.myLists,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Colors.grey,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(28, 14, 28, 120),
          sliver: SliverToBoxAdapter(
            child: _DashboardRowGroup(
              key: const ValueKey('my-lists-list'),
              rows: _ListRowData.items(context, state),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardRowGroup extends StatelessWidget {
  const _DashboardRowGroup({required this.rows, super.key});

  final List<_DashboardRowData> rows;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Column(
          children: rows.map((row) {
            final isLast = row == rows.last;
            return _DashboardRow(data: row, showDivider: !isLast);
          }).toList(),
        ),
      ),
    );
  }
}

class _DashboardRow extends StatelessWidget {
  const _DashboardRow({required this.data, required this.showDivider});

  final _DashboardRowData data;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: data.onTap,
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Row(
              children: [
                Icon(data.icon, color: data.iconColor, size: 29),
                const SizedBox(width: 22),
                Expanded(
                  child: Text(
                    data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 19,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                if (data.count > 0) ...[
                  Text(
                    '${data.count}',
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ],
            ),
          ),
          if (showDivider)
            Padding(
              padding: const EdgeInsets.only(left: 74),
              child: Divider(
                height: 1,
                color: Colors.grey.withValues(alpha: 0.14),
              ),
            ),
        ],
      ),
    );
  }
}

class _DashboardRowData {
  const _DashboardRowData({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final int count;
  final VoidCallback onTap;
}

class _MetricRowData {
  static List<_DashboardRowData> items(BuildContext context, TaskState state) {
    final l10n = AppLocalizations.of(context);
    final now = DateTime.now();
    return [
      _DashboardRowData(
        icon: Icons.inventory_2_outlined,
        iconColor: const Color(0xFF62A7E8),
        title: l10n.homeAll,
        count: state.tasks.length,
        onTap: () => _pushDetail(
          context,
          title: l10n.allTasks,
          heroTag: 'metric-all-list',
          filter: (_) => true,
        ),
      ),
      _DashboardRowData(
        icon: Icons.wb_sunny_outlined,
        iconColor: const Color(0xFFFFD64D),
        title: l10n.homeToday,
        count: state.todayCount,
        onTap: () => _pushDetail(
          context,
          title: l10n.todayTasks,
          heroTag: 'metric-today-list',
          filter: (task) => _isSameDate(task.dueAt, now),
        ),
      ),
      _DashboardRowData(
        icon: Icons.calendar_month_outlined,
        iconColor: const Color(0xFFFF6377),
        title: l10n.calendar,
        count: state.tasks.where((task) => task.dueAt != null).length,
        onTap: () => Navigator.of(
          context,
        ).push(_animatedRoute<void>(const CalendarScreen())),
      ),
      _DashboardRowData(
        icon: Icons.check_outlined,
        iconColor: const Color(0xFF8A8A8A),
        title: l10n.homeCompleted,
        count: state.completedCount,
        onTap: () => _pushDetail(
          context,
          title: l10n.completedTasks,
          heroTag: 'metric-completed-list',
          filter: (task) => task.isCompleted,
        ),
      ),
    ];
  }
}

class _ListRowData {
  static List<_DashboardRowData> items(BuildContext context, TaskState state) {
    final categories = TaskCategory.values;
    return List.generate(categories.length, (index) {
      final category = categories[index];
      return _DashboardRowData(
        icon: _categoryIcon(category),
        iconColor: _categoryColor(category),
        title: category.label(context),
        count: state.tasks.where((task) => task.category == category).length,
        onTap: () => Navigator.of(context).push(
          _animatedRoute<void>(
            TaskDetailScreen(
              title: category.label(context),
              heroTag: 'list-row-${category.name}',
              filter: (task) => task.category == category,
            ),
          ),
        ),
      );
    });
  }
}

void _pushDetail(
  BuildContext context, {
  required String title,
  required String heroTag,
  required bool Function(Task task) filter,
}) {
  Navigator.of(context).push(
    _animatedRoute<void>(
      TaskDetailScreen(title: title, heroTag: heroTag, filter: filter),
    ),
  );
}

bool _isSameDate(DateTime? left, DateTime right) {
  return left != null &&
      left.year == right.year &&
      left.month == right.month &&
      left.day == right.day;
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

class _ListCardData {
  const _ListCardData({
    required this.heroTag,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final String heroTag;
  final IconData icon;
  final Color iconColor;
  final String title;
  final int count;
  final VoidCallback onTap;

  static List<_ListCardData> items(BuildContext context, TaskState state) {
    final colors = [
      const Color(0xFF2ED7B3),
      const Color(0xFFE8A13D),
      const Color(0xFFE95166),
      const Color(0xFF62A7E8),
      const Color(0xFF58C98B),
    ];
    final icons = [
      Icons.format_list_bulleted,
      Icons.shopping_cart_outlined,
      Icons.work_outline,
      Icons.school_outlined,
      Icons.favorite_border,
    ];
    final categories = TaskCategory.values;
    return List.generate(categories.length, (index) {
      final category = categories[index];
      return _ListCardData(
        heroTag: 'list-${category.name}',
        icon: icons[index],
        iconColor: colors[index],
        title: category.label(context),
        count: state.tasks.where((task) => task.category == category).length,
        onTap: () => Navigator.of(context).push(
          _animatedRoute<void>(
            TaskDetailScreen(
              title: category.label(context),
              heroTag: 'list-${category.name}',
              filter: (task) => task.category == category,
            ),
          ),
        ),
      );
    });
  }
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.data});

  final _ListCardData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Hero(
      tag: data.heroTag,
      child: Material(
        key: ValueKey('list-card-${data.heroTag}'),
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          onTap: data.onTap,
          borderRadius: BorderRadius.circular(26),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(data.icon, color: data.iconColor, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.topRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '${data.count}',
                            maxLines: 1,
                            style: textTheme.displaySmall?.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              height: 0.95,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge?.copyWith(
                    fontSize: 17,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Route<T> _animatedRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
