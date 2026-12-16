import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';
import 'task_actions.dart';

class TaskCard extends StatelessWidget {
  const TaskCard(this.task, {super.key, this.actions});
  final TaskItem task;
  final TaskActions? actions;
  bool get compact => actions == null;
  @override
  Widget build(BuildContext context) {
    final lateTask = task.overdueOn(DateTime.now());
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            task.done ? Icons.check_circle : Icons.radio_button_unchecked,
            color: task.done ? colors.primary : colors.onSurfaceVariant,
            size: 21,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (!compact && task.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    task.note,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                DefaultTextStyle(
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: task.done
                              ? colors.secondaryContainer
                              : const Color(0xffeef1f6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          task.done ? 'Selesai' : 'Belum selesai',
                          style: TextStyle(
                            color: task.done
                                ? colors.primary
                                : colors.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        '${lateTask ? "Terlambat" : "Tenggat"} ${task.dateLabel}',
                        style: TextStyle(
                          color: lateTask
                              ? colors.error
                              : colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Prioritas ${task.priority.label}',
                        style: TextStyle(
                          color: task.priority == Priority.high
                              ? colors.primary
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return compact
        ? content
        : Card(
            child: Column(
              children: [
                content,
                Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => actions!.toggle(context, task),
                      icon: const Icon(Icons.check),
                      label: Text(
                        task.done ? 'Buka kembali' : 'Tandai selesai',
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit',
                      onPressed: () => actions!.form(context, task),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Hapus',
                      onPressed: () => actions!.delete(context, task),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
            ),
          );
  }
}
