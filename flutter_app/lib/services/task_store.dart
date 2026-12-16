import 'package:flutter/foundation.dart';

import '../models/task_item.dart';
import 'task_repository.dart';
import 'task_api_service.dart';

class TaskStore extends ChangeNotifier {
  TaskStore(this._repository);
  final TaskRepository _repository;
  List<TaskItem> _tasks = const [];
  List<TaskItem> get tasks => _tasks;
  int get completed => tasks.where((t) => t.done).length;
  bool _loading = false, _disposed = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;

  Future<bool> _run(Future<void> Function() action) async {
    if (_loading || _disposed) return false;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on TaskApiError catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Operasi gagal. Silakan coba lagi.';
      return false;
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _refresh() async {
    final items = [...await _repository.fetchTasks()]
      ..sort((a, b) => b.id.compareTo(a.id));
    if (!_disposed) _tasks = List.unmodifiable(items);
  }

  Future<bool> load() => _run(_refresh);

  Future<bool> _mutate(Future<void> Function() write) => _run(() async {
    await write();
    if (_disposed) return;
    try {
      await _refresh();
    } catch (_) {
      throw const TaskApiError(
        'Perubahan tersimpan. Gagal memuat data terbaru.',
      );
    }
  });

  Future<bool> create(TaskItem draft) =>
      _mutate(() => _repository.createTask(draft));
  Future<bool> update(TaskItem task) =>
      _mutate(() => _repository.updateTask(task));
  Future<bool> toggle(TaskItem task) => _mutate(() {
    if (_repository case TaskStatusRepository status) {
      return status.setDone(task, !task.done);
    }
    return _repository.updateTask(
      task.copyWith(done: !task.done, updatedAt: DateTime.now()),
    );
  });
  Future<bool> delete(int id) => _mutate(() => _repository.deleteTask(id));

  @override
  void dispose() {
    _disposed = true;
    _tasks = const [];
    super.dispose();
  }
}
