import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(
    List<Task> items, {
    this.shouldFail = false,
  }) : items = List.of(items);

  final List<Task> items;
  bool shouldFail;

  @override
  Future<List<Task>> getTasks() async {
    if (shouldFail) {
      throw const TaskFailure(
        'Revisa tu conexión a internet.',
      );
    }

    return List.of(items);
  }

  @override
  void save(Task task) {
    final index = items.indexWhere(
      (item) => item.id == task.id,
    );

    if (index >= 0) {
      items[index] = task;
    }
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final nextId = items.isEmpty
        ? 1
        : items.map((task) => task.id).reduce(
                (a, b) => a > b ? a : b,
              ) +
              1;

    final task = Task(
      id: nextId,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: 1,
    );

    items.add(task);

    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    save(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    items.removeWhere((task) => task.id == id);
  }
}