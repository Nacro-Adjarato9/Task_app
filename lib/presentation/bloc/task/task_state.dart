part of 'task_bloc.dart';

enum TaskListStatus {
  initial,
  loading,
  success,
  empty,
  failure,
}

final class TaskState extends Equatable {
  const TaskState({
    this.status = TaskListStatus.initial,
    this.tasks = const [],
    this.isMutating = false,
    this.errorMessage,
    this.validationMessage,
  });

  final TaskListStatus status;
  final List<Task> tasks;
  final bool isMutating;
  final String? errorMessage;
  final String? validationMessage;

  TaskState copyWith({
    TaskListStatus? status,
    List<Task>? tasks,
    bool? isMutating,
    String? errorMessage,
    String? validationMessage,
    bool clearError = false,
    bool clearValidation = false,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      isMutating: isMutating ?? this.isMutating,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      validationMessage: clearValidation
          ? null
          : validationMessage ?? this.validationMessage,
    );
  }

  @override
  List<Object?> get props =>
      [status, tasks, isMutating, errorMessage, validationMessage];
}
