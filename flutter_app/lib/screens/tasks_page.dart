import 'package:material_ui/material_ui.dart';

import '../services/task_store.dart';
import '../widgets/page_header.dart';
import '../widgets/task_actions.dart';
import '../widgets/task_card.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({
    super.key,
    required this.viewportWidth,
    required this.store,
    required this.demo,
  });
  final double viewportWidth;
  final TaskStore store;
  final bool demo;
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  bool? filter;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = widget.viewportWidth >= 1000
          ? (box.maxWidth - 16) / 2
          : box.maxWidth;
      final tasks = widget.store.tasks;
      final done = widget.store.completed;
      final visible = tasks.where((t) => filter == null || t.done == filter);
      final actions = TaskActions(widget.store);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            'Daftar tugas',
            widget.demo
                ? 'Perubahan hanya tersimpan selama aplikasi berjalan.'
                : 'Daftar tugas bersama di server.',
            label: widget.demo ? 'DEMO MODE' : 'API • DATA BERSAMA',
          ),
          Wrap(
            spacing: 8,
            children: [
              if (!widget.demo)
                IconButton(
                  tooltip: 'Muat ulang tugas',
                  onPressed: widget.store.loading ? null : widget.store.load,
                  icon: const Icon(Icons.refresh),
                ),
              for (final option in [
                (null, 'Semua', tasks.length),
                (false, 'Belum', tasks.length - done),
                (true, 'Selesai', done),
              ])
                ChoiceChip(
                  showCheckmark: false,
                  label: Text('${option.$2} (${option.$3})'),
                  selected: filter == option.$1,
                  onSelected: (_) => setState(() => filter = option.$1),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (visible.isEmpty && !widget.store.loading)
            const Text('Tidak ada tugas untuk filter ini.'),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final task in visible)
                SizedBox(
                  key: ValueKey(task.id),
                  width: width,
                  child: TaskCard(task, actions: actions),
                ),
            ],
          ),
        ],
      );
    },
  );
}
