import '../entities/task.dart';

abstract class TaskRepository {
  Stream<List<Task>> watchTasks();

  Future<void> createTask({
    required String title,
    String? description,
  });

  Future<void> updateTask(Task task);

  Future<void> deleteTask(String taskId);
}
