import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../core/task_failure.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);
    final isBusy = viewModel.isSaving || viewModel.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de tarea')),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(task.description),
                const SizedBox(height: 16),
                Text('Prioridad: ${task.priority}'),
                Text(
                  task.isCompleted ? 'Estado: completada' : 'Estado: pendiente',
                ),
                Text('Usuario: ${task.userId}'),
                const SizedBox(height: 24),

                // Indicador de operación en curso
                if (viewModel.isSaving) ...[
                  const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  const Text(
                    'Procesando solicitud...',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                ],

                // Cambiar estado de la tarea
                ElevatedButton(
                  onPressed: isBusy
                      ? null
                      : () => viewModel.toggleCompleted(task.id),
                  child: Text(
                    task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como completada',
                  ),
                ),

                const SizedBox(height: 12),

                // Editar título de la tarea
                ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar título'),
                  onPressed: isBusy
                      ? null
                      : () async {
                          String newTitle = task.title;

                          final result = await showDialog<String>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Editar título'),
                              content: TextFormField(
                                initialValue: task.title,
                                decoration: const InputDecoration(
                                  labelText: 'Título',
                                ),
                                onChanged: (value) {
                                  newTitle = value;
                                },
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(
                                    dialogContext,
                                    newTitle.trim(),
                                  ),
                                  child: const Text('Guardar'),
                                ),
                              ],
                            ),
                          );

                          if (!context.mounted || result == null) {
                            return;
                          }

                          if (result.length < 3) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Ingresa al menos 3 caracteres.'),
                              ),
                            );
                            return;
                          }

                          try {
                            await context.read<TasksViewModel>().updateTask(
                              task.copyWith(title: result),
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Tarea actualizada'),
                                ),
                              );
                            }
                          } on TaskFailure catch (failure) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(failure.message)),
                              );
                            }
                          } catch (error) {
                            debugPrint('Error inesperado: $error');

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'No se pudo actualizar la tarea',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                ),

                const SizedBox(height: 12),

                // Eliminar tarea
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar tarea'),
                  style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  onPressed: isBusy
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Eliminar tarea'),
                              content: Text('¿Eliminar ${task.title}?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );

                          if (confirmed != true || !context.mounted) {
                            return;
                          }

                          try {
                            await context.read<TasksViewModel>().deleteTask(
                              task.id,
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Tarea eliminada'),
                                ),
                              );

                              context.pop();
                            }
                          } on TaskFailure catch (failure) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(failure.message)),
                              );
                            }
                          } catch (error) {
                            debugPrint('Error inesperado: $error');

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('No se pudo eliminar la tarea'),
                                ),
                              );
                            }
                          }
                        },
                ),
              ],
            ),
    );
  }
}
