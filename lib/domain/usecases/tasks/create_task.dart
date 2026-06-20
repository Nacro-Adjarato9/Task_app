import '../../repositories/task_repository.dart';

class CreateTask {
  const CreateTask(this._repository);

  final TaskRepository _repository;

  Future<void> call({
    required String title,
    String? description,
  }) {
    return _repository.createTask(title: title, description: description);
  }
}
