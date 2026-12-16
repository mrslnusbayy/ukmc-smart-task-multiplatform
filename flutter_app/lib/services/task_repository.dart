import '../models/task_item.dart';

abstract interface class TaskRepository {
  Future<List<TaskItem>> fetchTasks();
  Future<TaskItem> createTask(TaskItem draft);
  Future<TaskItem> updateTask(TaskItem task);
  Future<void> deleteTask(int id);
}

abstract interface class TaskStatusRepository {
  Future<TaskItem> setDone(TaskItem task, bool done);
}
