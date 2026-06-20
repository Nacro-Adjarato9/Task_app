part of 'task_bloc.dart';

sealed class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

final class TasksStarted extends TaskEvent {
  const TasksStarted();
}

final class TaskCreateRequested extends TaskEvent {
  const TaskCreateRequested({
    required this.title,
    this.description,
  });

  final String title;
  final String? description;

  @override
  List<Object?> get props => [title, description];
}

final class TaskUpdateRequested extends TaskEvent {
  const TaskUpdateRequested(this.task);

  final Task task;

  @override
  List<Object?> get props => [task];
}

final class TaskDeleteRequested extends TaskEvent {
  const TaskDeleteRequested(this.taskId);

  final String taskId;

  @override
  List<Object?> get props => [taskId];
}

final class TaskToggleCompletedRequested extends TaskEvent {
  const TaskToggleCompletedRequested(this.task);

  final Task task;

  @override
  List<Object?> get props => [task];
}

final class TasksRetryRequested extends TaskEvent {
  const TasksRetryRequested();
}
