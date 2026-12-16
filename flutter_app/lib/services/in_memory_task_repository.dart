import '../data/demo_tasks.dart';
import '../models/task_item.dart';
import 'task_repository.dart';

class InMemoryTaskRepository implements TaskRepository {
  final _items = {for (final item in demoTasks()) item.id: item};
  late int _nextId = _items.keys.fold(0, (max, id) => id > max ? id : max) + 1;

  @override
  Future<List<TaskItem>> fetchTasks() async => _items.values.toList();
  @override
  Future<TaskItem> createTask(TaskItem draft) async {
    final task = draft.copyWith(id: _nextId++);
    return _items[task.id] = task;
  }

  @override
  Future<TaskItem> updateTask(TaskItem task) async {
    if (!_items.containsKey(task.id)) throw StateError('Tugas tidak ditemukan');
    return _items[task.id] = task;
  }

  @override
  Future<void> deleteTask(int id) async {
    if (_items.remove(id) == null) throw StateError('Tugas tidak ditemukan');
  }
}
