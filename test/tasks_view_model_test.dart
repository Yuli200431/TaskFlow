import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(
      FakeTaskRepository([]),
    );

    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
    expect(model.isLoading, isFalse);
    expect(model.tasks, isEmpty);
  });

  test('maneja un error de conexión y permite recuperarse', () async {
    final repository = FakeTaskRepository(
      [],
      shouldFail: true,
    );

    final model = TasksViewModel(repository);

    addTearDown(model.dispose);

    await model.loadTasks();

    expect(
      model.errorMessage,
      'Revisa tu conexión a internet.',
    );
    expect(model.isLoading, isFalse);
    expect(model.tasks, isEmpty);
    expect(model.isEmpty, isFalse);

    repository.shouldFail = false;

    await model.loadTasks();

    expect(model.errorMessage, isNull);
    expect(model.isLoading, isFalse);
    expect(model.isEmpty, isTrue);
  });
}