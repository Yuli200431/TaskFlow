import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('formulario pide un título', (tester) async {
    final model = TasksViewModel(
      FakeTaskRepository([]),
    );

    addTearDown(model.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(
          home: TaskFormScreen(),
        ),
      ),
    );

    final saveButton = find.text('Guardar tarea');

    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();

    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      find.text('El título de la tarea es obligatorio.'),
      findsOneWidget,
    );

    expect(model.tasks, isEmpty);
  });

  testWidgets('lista muestra estado vacío', (tester) async {
    final model = TasksViewModel(
      FakeTaskRepository([]),
    );

    addTearDown(model.dispose);

    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(
          home: TaskListScreen(),
        ),
      ),
    );

    expect(
      find.text('No tienes tareas disponibles por el momento.'),
      findsOneWidget,
    );

    expect(
      find.text('Actualizar'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra error y permite reintentar', (tester) async {
    final repository = FakeTaskRepository(
      [],
      shouldFail: true,
    );

    final model = TasksViewModel(repository);

    addTearDown(model.dispose);

    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(
          home: TaskListScreen(),
        ),
      ),
    );

    expect(
      find.text('Revisa tu conexión a internet.'),
      findsOneWidget,
    );

    expect(
      find.text('Reintentar'),
      findsOneWidget,
    );

    repository.shouldFail = false;

    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();

    expect(
      find.text('No tienes tareas disponibles por el momento.'),
      findsOneWidget,
    );

    expect(
      find.text('Revisa tu conexión a internet.'),
      findsNothing,
    );
  });
}