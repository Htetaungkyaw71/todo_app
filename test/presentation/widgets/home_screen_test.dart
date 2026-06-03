import 'package:bloc_test/bloc_test.dart';
import 'package:todo_app/domain/entities/task.dart';
import 'package:todo_app/domain/enums/task_category.dart';
import 'package:todo_app/l10n/app_localizations.dart';
import 'package:todo_app/presentation/bloc/task/task_bloc.dart';
import 'package:todo_app/presentation/pages/home_screen.dart';
import 'package:todo_app/presentation/pages/task_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

void main() {
  testWidgets('shows card dashboard and switches to list layout', (
    tester,
  ) async {
    _useTallViewport(tester);
    final bloc = _MockTaskBloc();
    final state = TaskState(status: TaskStatus.success, tasks: [_task()]);
    whenListen(bloc, const Stream<TaskState>.empty(), initialState: state);
    when(() => bloc.state).thenReturn(state);

    await tester.pumpWidget(_TestApp(bloc: bloc, child: const HomeScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const ValueKey('my-lists-grid')), findsOneWidget);
    expect(find.byKey(const ValueKey('layout-toggle')), findsOneWidget);
    expect(find.text('My Lists'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('layout-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('List'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('my-lists-list')), findsOneWidget);
  });

  testWidgets('opens dedicated search screen from search input', (
    tester,
  ) async {
    _useTallViewport(tester);
    final bloc = _MockTaskBloc();
    final state = TaskState(status: TaskStatus.success, tasks: [_task()]);
    whenListen(bloc, const Stream<TaskState>.empty(), initialState: state);
    when(() => bloc.state).thenReturn(state);

    await tester.pumpWidget(_TestApp(bloc: bloc, child: const HomeScreen()));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const ValueKey('task-search-pill')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.byKey(const ValueKey('search-screen-field')), findsOneWidget);
    expect(find.byKey(const ValueKey('close-search-button')), findsOneWidget);
  });

  testWidgets('dispatches completion toggle from a list detail screen', (
    tester,
  ) async {
    _useTallViewport(tester);
    final bloc = _MockTaskBloc();
    final state = TaskState(status: TaskStatus.success, tasks: [_task()]);
    whenListen(bloc, const Stream<TaskState>.empty(), initialState: state);
    when(() => bloc.state).thenReturn(state);

    await tester.pumpWidget(
      _TestApp(
        bloc: bloc,
        child: TaskDetailScreen(
          title: 'Todo',
          heroTag: 'test-detail',
          filter: (task) => task.category == TaskCategory.todo,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Write tests'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('task-checkbox-task-1')));

    verify(
      () => bloc.add(
        const TaskCompletionToggled(id: 'task-1', isCompleted: true),
      ),
    ).called(1);
  });
}

void _useTallViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1200, 1800);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Task _task() {
  return Task(
    id: 'task-1',
    title: 'Write tests',
    category: TaskCategory.todo,
    createdAt: DateTime(2026, 6, 2),
    dueAt: DateTime(2026, 6, 2, 10),
  );
}

class _TestApp extends StatelessWidget {
  const _TestApp({required this.bloc, required this.child});

  final TaskBloc bloc;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }
}

class _MockTaskBloc extends MockBloc<TaskEvent, TaskState>
    implements TaskBloc {}
