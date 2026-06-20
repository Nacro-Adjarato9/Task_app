import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/failures.dart';
import '../../../core/utils/input_validator.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/usecases/tasks/create_task.dart';
import '../../../domain/usecases/tasks/delete_task.dart';
import '../../../domain/usecases/tasks/update_task.dart';
import '../../../domain/usecases/tasks/watch_tasks.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc({
    required WatchTasks watchTasks,
    required CreateTask createTask,
    required UpdateTask updateTask,
    required DeleteTask deleteTask,
  })  : _watchTasks = watchTasks,
        _createTask = createTask,
        _updateTask = updateTask,
        _deleteTask = deleteTask,
        super(const TaskState()) {
    on<TasksStarted>(_onStarted);
    on<TaskCreateRequested>(_onCreateRequested);
    on<TaskUpdateRequested>(_onUpdateRequested);
    on<TaskDeleteRequested>(_onDeleteRequested);
    on<TaskToggleCompletedRequested>(_onToggleCompletedRequested);
    on<TasksRetryRequested>(_onRetryRequested);
  }

  final WatchTasks _watchTasks;
  final CreateTask _createTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;

  StreamSubscription<List<Task>>? _tasksSubscription;

  Future<void> _onStarted(TasksStarted event, Emitter<TaskState> emit) async {
    emit(state.copyWith(status: TaskListStatus.loading, clearError: true));
    await _listenToTasks(emit);
  }

  Future<void> _onRetryRequested(
    TasksRetryRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(status: TaskListStatus.loading, clearError: true));
    await _listenToTasks(emit);
  }

  Future<void> _listenToTasks(Emitter<TaskState> emit) async {
    await _tasksSubscription?.cancel();
    _tasksSubscription = _watchTasks().listen(
      (tasks) {
        emit(
          state.copyWith(
            status: tasks.isEmpty ? TaskListStatus.empty : TaskListStatus.success,
            tasks: tasks,
            clearError: true,
          ),
        );
      },
      onError: (Object error) {
        final message = error is Failure
            ? error.message
            : 'Impossible de charger les tâches.';
        emit(
          state.copyWith(
            status: TaskListStatus.failure,
            errorMessage: message,
          ),
        );
      },
    );
  }

  Future<void> _onCreateRequested(
    TaskCreateRequested event,
    Emitter<TaskState> emit,
  ) async {
    final validationError = InputValidator.validateTaskTitle(event.title);
    if (validationError != null) {
      emit(state.copyWith(validationMessage: validationError));
      return;
    }

    emit(state.copyWith(isMutating: true, clearValidation: true));
    try {
      await _createTask(
        title: event.title.trim(),
        description: _normalizeDescription(event.description),
      );
      emit(state.copyWith(isMutating: false));
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          isMutating: false,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onUpdateRequested(
    TaskUpdateRequested event,
    Emitter<TaskState> emit,
  ) async {
    final validationError = InputValidator.validateTaskTitle(event.task.title);
    if (validationError != null) {
      emit(state.copyWith(validationMessage: validationError));
      return;
    }

    emit(state.copyWith(isMutating: true, clearValidation: true));
    try {
      await _updateTask(event.task.copyWith(title: event.task.title.trim()));
      emit(state.copyWith(isMutating: false));
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          isMutating: false,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onToggleCompletedRequested(
    TaskToggleCompletedRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearValidation: true));
    try {
      await _updateTask(
        event.task.copyWith(isCompleted: !event.task.isCompleted),
      );
      emit(state.copyWith(isMutating: false));
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          isMutating: false,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> _onDeleteRequested(
    TaskDeleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(state.copyWith(isMutating: true, clearValidation: true));
    try {
      await _deleteTask(event.taskId);
      emit(state.copyWith(isMutating: false));
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          isMutating: false,
          errorMessage: failure.message,
        ),
      );
    }
  }

  String? _normalizeDescription(String? description) {
    final normalized = description?.trim();
    if (normalized == null || normalized.isEmpty) {
      return null;
    }
    return normalized;
  }

  @override
  Future<void> close() {
    _tasksSubscription?.cancel();
    return super.close();
  }
}
