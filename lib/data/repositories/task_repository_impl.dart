import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl(this._remoteDataSource, this._authRepository);

  final TaskRemoteDataSource _remoteDataSource;
  final AuthRepository _authRepository;

  String _requireUserId() {
    final userId = _authRepository.currentUserId;
    if (userId == null) {
      throw const AuthFailure('Utilisateur non connecté.');
    }
    return userId;
  }

  @override
  Stream<List<Task>> watchTasks() {
    final userId = _requireUserId();
    return _remoteDataSource.watchTasks(userId).map(
          (tasks) => tasks.map((task) => task.toEntity()).toList(),
        );
  }

  @override
  Future<void> createTask({
    required String title,
    String? description,
  }) async {
    try {
      await _remoteDataSource.createTask(
        _requireUserId(),
        title: title,
        description: description,
      );
    } on AuthFailure {
      rethrow;
    } on NetworkException catch (error) {
      throw NetworkFailure(error.message);
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    try {
      await _remoteDataSource.updateTask(
        _requireUserId(),
        TaskModel.fromEntity(task),
      );
    } on AuthFailure {
      rethrow;
    } on NetworkException catch (error) {
      throw NetworkFailure(error.message);
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  @override
  Future<void> deleteTask(String taskId) async {
    try {
      await _remoteDataSource.deleteTask(_requireUserId(), taskId);
    } on AuthFailure {
      rethrow;
    } on NetworkException catch (error) {
      throw NetworkFailure(error.message);
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }
}
