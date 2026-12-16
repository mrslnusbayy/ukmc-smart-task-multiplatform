import 'package:material_ui/material_ui.dart';

import '../models/task_item.dart';

class TaskFormDialog extends StatefulWidget {
  const TaskFormDialog({super.key, this.task});
  final TaskItem? task;
  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.task?.title);
  late final note = TextEditingController(text: widget.task?.note);
  late Priority priority = widget.task?.priority ?? Priority.medium;
  late DateTime? date = widget.task?.deadline;
  @override
  void dispose() {
    title.dispose();
    note.dispose();
    super.dispose();
  }

  void submit() {
    if (!form.currentState!.validate()) return;
    final now = DateTime.now();
    Navigator.pop(
      context,
      TaskItem(
        id: widget.task?.id ?? 0,
        title: title.text.trim(),
        note: note.text.trim(),
        priority: priority,
        deadline: date!,
        done: widget.task?.done ?? false,
        createdAt: widget.task?.createdAt ?? now,
        updatedAt: now,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    insetPadding: const EdgeInsets.all(12),
    title: Text(widget.task == null ? 'Tambah tugas' : 'Edit tugas'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: title,
              decoration: const InputDecoration(labelText: 'Judul'),
              validator: (s) =>
                  s == null || s.trim().isEmpty ? 'Judul wajib diisi' : null,
            ),
            TextFormField(
              controller: note,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
              ),
            ),
            DropdownButtonFormField<Priority>(
              initialValue: priority,
              decoration: const InputDecoration(labelText: 'Prioritas'),
              items: [
                for (final p in Priority.values)
                  DropdownMenuItem(value: p, child: Text(p.label)),
              ],
              onChanged: (p) {
                if (p != null) priority = p;
              },
            ),
            const SizedBox(height: 12),
            FormField<DateTime>(
              initialValue: date,
              validator: (v) =>
                  v == null ? 'Pilih tenggat terlebih dahulu' : null,
              builder: (field) => InputDecorator(
                decoration: InputDecoration(
                  errorText: field.errorText,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    date == null
                        ? 'Pilih tenggat'
                        : MaterialLocalizations.of(context)
                              .formatMediumDate(date!),
                  ),
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date ?? DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime(9999, 12, 31),
                      confirmText: 'Pilih',
                      cancelText: 'Batal',
                    );
                    if (picked != null && field.mounted) {
                      date = picked;
                      field.didChange(picked);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(onPressed: submit, child: const Text('Simpan')),
    ],
  );
}
