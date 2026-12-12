
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/database_helper.dart';
import 'data/repositories/course_repository.dart';
import 'viewmodels/course_viewmodel.dart';
import 'views/home_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TaskMateApp());
}

class TaskMateApp extends StatelessWidget {
  const TaskMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final database = DatabaseHelper();
        final repository = CourseRepository(database);
        final viewModel = CourseViewModel(repository);

        viewModel.load();

        return viewModel;
      },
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
