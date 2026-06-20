import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'data/datasources/auth_remote_datasource.dart';
import 'data/datasources/task_remote_datasource.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/task_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/task_repository.dart';
import 'domain/usecases/auth/sign_in.dart';
import 'domain/usecases/auth/sign_out.dart';
import 'domain/usecases/auth/sign_up.dart';
import 'domain/usecases/auth/watch_auth_state.dart';
import 'domain/usecases/tasks/create_task.dart';
import 'domain/usecases/tasks/delete_task.dart';
import 'domain/usecases/tasks/update_task.dart';
import 'domain/usecases/tasks/watch_tasks.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/task/task_bloc.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/tasks_page.dart';

class AppDependencies {
  AppDependencies._({
    required this.authRepository,
    required this.taskRepository,
    required this.authBloc,
    required this.taskBloc,
  });

  final AuthRepository authRepository;
  final TaskRepository taskRepository;
  final AuthBloc authBloc;
  final TaskBloc taskBloc;

  factory AppDependencies.create() {
    final firebaseAuth = FirebaseAuth.instance;
    final firestore = FirebaseFirestore.instance;

    final authRemoteDataSource = AuthRemoteDataSourceImpl(firebaseAuth);
    final taskRemoteDataSource = TaskRemoteDataSourceImpl(firestore);

    final authRepository = AuthRepositoryImpl(authRemoteDataSource);
    final taskRepository =
        TaskRepositoryImpl(taskRemoteDataSource, authRepository);

    final watchAuthState = WatchAuthState(authRepository);
    final signIn = SignIn(authRepository);
    final signUp = SignUp(authRepository);
    final signOut = SignOut(authRepository);

    final watchTasks = WatchTasks(taskRepository);
    final createTask = CreateTask(taskRepository);
    final updateTask = UpdateTask(taskRepository);
    final deleteTask = DeleteTask(taskRepository);

    final authBloc = AuthBloc(
      watchAuthState: watchAuthState,
      signIn: signIn,
      signUp: signUp,
      signOut: signOut,
    )..add(const AuthStarted());

    final taskBloc = TaskBloc(
      watchTasks: watchTasks,
      createTask: createTask,
      updateTask: updateTask,
      deleteTask: deleteTask,
    );

    return AppDependencies._(
      authRepository: authRepository,
      taskRepository: taskRepository,
      authBloc: authBloc,
      taskBloc: taskBloc,
    );
  }

  void dispose() {
    authBloc.close();
    taskBloc.close();
  }
}

class TaskApp extends StatelessWidget {
  const TaskApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: dependencies.authBloc),
        BlocProvider<TaskBloc>.value(value: dependencies.taskBloc),
      ],
      child: MaterialApp(
        title: 'Task App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state.status) {
          case AuthStatus.unknown:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthStatus.authenticated:
            return const TasksPage();
          case AuthStatus.unauthenticated:
            return const LoginPage();
        }
      },
    );
  }
}
