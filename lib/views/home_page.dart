import 'package:flutter/material.dart';

import 'course_page.dart';
import 'summary_page.dart';
import 'task_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [TaskListPage(), CoursePage(), SummaryPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.checklist), label: 'Tugas'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Mata Kuliah'),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Ringkasan'),
        ],
      ),
    );
  }
}