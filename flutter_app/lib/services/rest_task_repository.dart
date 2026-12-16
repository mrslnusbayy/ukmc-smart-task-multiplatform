import '../models/task_item.dart';
import 'task_api_service.dart';
import 'task_repository.dart';

class RestTaskRepository implements TaskRepository, TaskStatusRepository {
  RestTaskRepository(this._api);
  final TaskApiService _api;
  void close() => _api.close();

  TaskItem _parse(Object? value, [int? id]) {
    try {
      if (value is! Map<String, dynamic> ||
          value['id'] is! int ||
          value['id'] <= 0 ||
          (id != null && value['id'] != id) ||
          value['done'] is! bool ||
          !Priority.values.any((p) => p.label == value['priority'])) {
        throw TaskApiError.invalid;
      }
      final item = TaskItem.fromJson(value);
      if (item.dateLabel != value['deadline']) throw TaskApiError.invalid;
      return item;
    } catch (_) {
      throw TaskApiError.invalid;
    }
  }

  Map<String, Object> _fields(TaskItem item) => {
    'title': item.title,
    'note': item.note,
    'priority': item.priority.label,
    'deadline': item.dateLabel,
  };

  @override
  Future<List<TaskItem>> fetchTasks() async {
    final data = await _api.request('GET');
    if (data is! List) throw TaskApiError.invalid;
    return [for (final row in data) _parse(row)];
  }

  @override
  Future<TaskItem> createTask(TaskItem draft) async =>
      _parse(await _api.request('POST', body: _fields(draft)));

  @override
  Future<TaskItem> updateTask(TaskItem task) async => _parse(
    await _api.request('PATCH', id: task.id, body: _fields(task)),
    task.id,
  );

  @override
  Future<TaskItem> setDone(TaskItem task, bool done) async => _parse(
    await _api.request('PATCH', id: task.id, body: {'done': done}),
    task.id,
  );

  @override
  Future<void> deleteTask(int id) async {
    final data = await _api.request('DELETE', id: id);
    if (data is! Map || data['id'] != id) throw TaskApiError.invalid;
  }
}
