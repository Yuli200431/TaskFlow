import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';

class TaskSearchControls extends StatefulWidget {
  const TaskSearchControls({super.key});

  @override
  State<TaskSearchControls> createState() => _TaskSearchControlsState();
}

class _TaskSearchControlsState extends State<TaskSearchControls> {
  late final TextEditingController _search;

  @override
  void initState() {
    super.initState();

    _search = TextEditingController(text: context.read<TasksViewModel>().query);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<TasksViewModel>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _search,
            decoration: InputDecoration(
              labelText: 'Buscar por título',
              hintText: 'Escribe el título de una tarea',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                tooltip: 'Borrar búsqueda',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _search.clear();
                  model.setQuery('');
                },
              ),
            ),
            onChanged: model.setQuery,
          ),
          SwitchListTile(
            title: const Text('Solo pendientes'),
            subtitle: const Text('Mostrar tareas sin completar'),
            value: model.onlyPending,
            onChanged: model.setOnlyPending,
          ),
          TextButton.icon(
            onPressed: () {
              _search.clear();
              model.clearFilters();
            },
            icon: const Icon(Icons.filter_alt_off),
            label: const Text('Limpiar filtros'),
          ),
        ],
      ),
    );
  }
}
