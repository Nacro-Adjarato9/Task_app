import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/task/task_bloc.dart';
import '../widgets/empty_tasks_view.dart';
import '../widgets/error_view.dart';
import '../widgets/task_form_dialog.dart';
import '../widgets/task_list_item.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  @override
  void initState() {
    super.initState();
    context.read<TaskBloc>().add(const TasksStarted());
  }

  void _openCreateDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => const TaskFormDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TaskBloc, TaskState>(
      listenWhen: (previous, current) =>
          (previous.errorMessage != current.errorMessage &&
              current.errorMessage != null) ||
          (previous.validationMessage != current.validationMessage &&
              current.validationMessage != null),
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
        if (state.validationMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.validationMessage!)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mes tâches'),
          actions: [
            IconButton(
              tooltip: 'Déconnexion',
              onPressed: () {
                context.read<AuthBloc>().add(const AuthSignOutRequested());
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state.status == TaskListStatus.loading ||
                state.status == TaskListStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == TaskListStatus.failure) {
              return ErrorView(
                message: state.errorMessage ?? 'Erreur inconnue.',
                onRetry: () {
                  context.read<TaskBloc>().add(const TasksRetryRequested());
                },
              );
            }

            if (state.status == TaskListStatus.empty) {
              return const EmptyTasksView();
            }

            return Stack(
              children: [
                ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: state.tasks.length,
                  itemBuilder: (context, index) {
                    return TaskListItem(task: state.tasks[index]);
                  },
                ),
                if (state.isMutating)
                  const ColoredBox(
                    color: Color(0x33000000),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _openCreateDialog,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
