import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';
import '../services/task_store.dart';
import 'task_form_dialog.dart';

class TaskActions {
  const TaskActions(this.store);
  final TaskStore store;

  Future<void> _feedback(
    BuildContext context,
    Future<bool> result,
    String message,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await result;
    if (!messenger.mounted) return;
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok ? message : store.error ?? 'Tunggu proses sebelumnya selesai.',
          ),
        ),
      );
  }

  Future<void> form(BuildContext context, [TaskItem? task]) async {
    final item = await showDialog<TaskItem>(
      context: context,
      builder: (_) => TaskFormDialog(task: task),
    );
    if (item == null || !context.mounted) return;
    await _feedback(
      context,
      task == null ? store.create(item) : store.update(item),
      task == null ? 'Tugas ditambahkan.' : 'Tugas diperbarui.',
    );
  }

  Future<void> toggle(BuildContext context, TaskItem task) => _feedback(
    context,
    store.toggle(task),
    task.done ? 'Tugas dibuka kembali.' : 'Tugas selesai.',
  );
  Future<void> delete(BuildContext context, TaskItem task) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Hapus tugas?'),
        content: Text(task.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      await _feedback(context, store.delete(task.id), 'Tugas dihapus.');
    }
  }
}
