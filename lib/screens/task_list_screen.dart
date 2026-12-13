
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatelessWidget {
  final TaskViewModel viewModel;

  const TaskListScreen({
    super.key,
    required this.viewModel,
  });

  Future<void> _addTask(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskFormScreen(
          viewModel: viewModel,
        ),
      ),
    );
  }

  Future<void> _openDetail(
    BuildContext context,
    Task task,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailScreen(
          task: task,
          viewModel: viewModel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courseViewModel = context.watch<CourseViewModel>();

    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
        final courses = courseViewModel.courses
            .where((course) => course.id != null)
            .toList();

        final availableIds =
            courses.map((course) => course.id!).toSet();

        final selectedCourseId =
            availableIds.contains(viewModel.selectedCourseId)
                ? viewModel.selectedCourseId
                : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daftar Tugas'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: const InputDecoration(
                    labelText: 'Cari tugas',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: viewModel.setSearchQuery,
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonFormField<int?>(
                  initialValue: selectedCourseId,
                  decoration: const InputDecoration(
                    labelText: 'Filter Mata Kuliah',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('Semua Mata Kuliah'),
                    ),
                    ...courses.map(
                      (course) => DropdownMenuItem<int?>(
                        value: course.id,
                        child: Text(course.name),
                      ),
                    ),
                  ],
                  onChanged: viewModel.setCourseFilter,
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonFormField<String>(
                  initialValue: viewModel.selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Filter Status',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Semua',
                      child: Text('Semua'),
                    ),
                    DropdownMenuItem(
                      value: 'Belum Selesai',
                      child: Text('Belum Selesai'),
                    ),
                    DropdownMenuItem(
                      value: 'Selesai',
                      child: Text('Selesai'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      viewModel.setStatusFilter(value);
                    }
                  },
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: viewModel.isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : viewModel.errorMessage != null
                        ? Center(
                            child: Text(viewModel.errorMessage!),
                          )
                        : viewModel.filteredTasks.isEmpty
                            ? const Center(
                                child: Text('Belum ada tugas.'),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount:
                                    viewModel.filteredTasks.length,
                                itemBuilder: (context, index) {
                                  final task =
                                      viewModel.filteredTasks[index];

                                  final deadline =
                                      DateTime.tryParse(task.deadline);

                                  final overdue =
                                      viewModel.isOverdue(task);

                                  return Card(
                                    child: ListTile(
                                      onTap: () =>
                                          _openDetail(context, task),
                                      title: Text(task.title),
                                      subtitle: Text(
                                        'Deadline: ${deadline == null ? task.deadline : DateFormat('dd-MM-yyyy').format(deadline)}\n'
                                        'Status: ${task.status}',
                                      ),
                                      isThreeLine: true,
                                      trailing: Icon(
                                        overdue
                                            ? Icons.warning
                                            : task.status == 'Selesai'
                                                ? Icons.check_circle
                                                : Icons.schedule,
                                        color: overdue
                                            ? Colors.red
                                            : task.status == 'Selesai'
                                                ? Colors.green
                                                : Colors.orange,
                                      ),
                                    ),
                                  );
                                },
                              ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _addTask(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
