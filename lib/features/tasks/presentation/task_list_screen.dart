import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/user_preferences.dart';
import 'tasks_view_model.dart';
import 'task_form_screen.dart';
import 'task_search_controls.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key, this.preferences});

  final UserPreferences? preferences;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  String _userName = 'Estudiante';

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final preferences = widget.preferences;

    if (preferences == null) return;

    try {
      final name = await preferences.readName();

      if (!mounted) return;

      setState(() {
        _userName = name;
      });
    } catch (error) {
      debugPrint('Error al recuperar el nombre: $error');
    }
  }

  Future<void> _openSettings() async {
    await context.push('/settings');

    if (!mounted) return;

    await _loadName();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          viewModel.tasks.isNotEmpty
              ? 'Mis tareas (${viewModel.visibleTasks.length})'
              : 'Mis tareas',
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: viewModel.isLoading || viewModel.isSaving
                ? null
                : () => viewModel.loadTasks(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Configuración',
            onPressed: viewModel.isSaving ? null : _openSettings,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Row(
              children: [
                const Icon(Icons.account_circle_outlined, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Hola, $_userName!',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text('Organiza tus tareas del día.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, viewModel)),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            viewModel.isSaving ||
                viewModel.isLoading ||
                viewModel.errorMessage != null
            ? null
            : () async {
                final draft = await context.push<TaskDraft>('/new');

                if (!context.mounted || draft == null) return;

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Tarea creada')));
              },
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TasksViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando tus tareas...'),
          ],
        ),
      );
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64),
              const SizedBox(height: 16),
              Text(viewModel.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: viewModel.isSaving
                    ? null
                    : () => viewModel.loadTasks(),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (viewModel.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.assignment_outlined, size: 64),
              const SizedBox(height: 16),
              const Text(
                'No tienes tareas disponibles por el momento.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: viewModel.isSaving
                    ? null
                    : () => viewModel.loadTasks(),
                icon: const Icon(Icons.refresh),
                label: const Text('Actualizar'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        const TaskSearchControls(),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            '${viewModel.visibleTasks.length} de '
            '${viewModel.tasks.length} tareas',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),

        if (viewModel.visibleTasks.isEmpty)
          const Expanded(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.search_off, size: 48),
                    SizedBox(height: 12),
                    Text(
                      'No hay resultados para estos filtros.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => viewModel.loadTasks(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: viewModel.visibleTasks.length,
                itemBuilder: (context, index) {
                  final task = viewModel.visibleTasks[index];

                  return Card(
                    child: ListTile(
                      leading: Icon(
                        task.isCompleted
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        semanticLabel: task.isCompleted
                            ? 'Tarea completada'
                            : 'Tarea pendiente',
                      ),
                      title: Text(task.title),
                      subtitle: Text(
                        'Prioridad: ${task.priority}\n'
                        'Estado: ${task.isCompleted ? "Completada" : "Pendiente"}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: viewModel.isSaving
                          ? null
                          : () => context.push('/task/${task.id}'),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
