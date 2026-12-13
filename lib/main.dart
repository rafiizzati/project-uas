import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/database_helper.dart';
import 'data/repositories/course_repository.dart';
import 'repositories/task_repository.dart';
import 'viewmodels/course_viewmodel.dart';
import 'viewmodels/task_viewmodel.dart';
import 'views/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TaskMateApp());
}

class TaskMateApp extends StatelessWidget {
  const TaskMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<DatabaseHelper>(
          create: (_) => DatabaseHelper(),
        ),
        ChangeNotifierProvider<CourseViewModel>(
          create: (context) {
            final database = context.read<DatabaseHelper>();
            final repository = CourseRepository(database);
            final viewModel = CourseViewModel(repository);

            viewModel.load();

            return viewModel;
          },
        ),
        ChangeNotifierProvider<TaskViewModel>(
          create: (context) {
            final database = context.read<DatabaseHelper>();
            final repository = TaskRepository(database);
            final viewModel = TaskViewModel(repository);

            viewModel.loadTasks();

            return viewModel;
          },
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TaskMate',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF18324B),
          ),
          useMaterial3: true,
        ),
        home: const HomePage(),
      ),
    );
  }
}