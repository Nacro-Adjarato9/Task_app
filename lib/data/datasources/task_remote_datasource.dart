import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/error/exceptions.dart';
import '../models/task_model.dart';

abstract class TaskRemoteDataSource {
  Stream<List<TaskModel>> watchTasks(String userId);

  Future<void> createTask(
    String userId, {
    required String title,
    String? description,
  });

  Future<void> updateTask(String userId, TaskModel task);

  Future<void> deleteTask(String userId, String taskId);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  TaskRemoteDataSourceImpl(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _tasksCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('tasks');
  }

  @override
  Stream<List<TaskModel>> watchTasks(String userId) {
    return _tasksCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .handleError(_handleStreamError)
        .map(
          (snapshot) => snapshot.docs
              .map(TaskModel.fromFirestore)
              .toList(growable: false),
        );
  }

  @override
  Future<void> createTask(
    String userId, {
    required String title,
    String? description,
  }) async {
    try {
      await _tasksCollection(userId).add({
        'title': title,
        'description': description,
        'isCompleted': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (error) {
      throw _mapFirebaseException(error);
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<void> updateTask(String userId, TaskModel task) async {
    try {
      await _tasksCollection(userId).doc(task.id).update(task.toFirestore());
    } on FirebaseException catch (error) {
      throw _mapFirebaseException(error);
    } catch (_) {
      throw const NetworkException();
    }
  }

  @override
  Future<void> deleteTask(String userId, String taskId) async {
    try {
      await _tasksCollection(userId).doc(taskId).delete();
    } on FirebaseException catch (error) {
      throw _mapFirebaseException(error);
    } catch (_) {
      throw const NetworkException();
    }
  }

  void _handleStreamError(Object error, StackTrace stackTrace) {
    if (error is FirebaseException) {
      throw _mapFirebaseException(error);
    }
    throw const NetworkException();
  }

  Exception _mapFirebaseException(FirebaseException error) {
    if (_isNetworkError(error)) {
      return const NetworkException();
    }
    return ServerException(error.message ?? 'Erreur Firestore.');
  }

  bool _isNetworkError(FirebaseException error) {
    return error.code == 'unavailable' ||
        error.code == 'deadline-exceeded' ||
        error.code == 'network-request-failed';
  }
}
