
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../viewmodels/task_viewmodel.dart';

class TaskListScreen extends StatelessWidget {
  final TaskViewModel viewModel;

  const TaskListScreen({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, child) {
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
                    : viewModel.filteredTasks.isEmpty
                        ? const Center(
                            child: Text('Tugas tidak ditemukan.'),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: viewModel.filteredTasks.length,
                            itemBuilder: (context, index) {
                              final task =
                                  viewModel.filteredTasks[index];

                              DateTime? deadline =
                                  DateTime.tryParse(task.deadline);

                              return Card(
                                child: ListTile(
                                  title: Text(task.title),
                                  subtitle: Text(
                                    'Deadline: ${deadline == null ? task.deadline : DateFormat('dd-MM-yyyy').format(deadline)}\n'
                                    'Status: ${task.status}',
                                  ),
                                  isThreeLine: true,
                                  trailing: Icon(
                                    viewModel.isOverdue(task)
                                        ? Icons.warning
                                        : task.status == 'Selesai'
                                            ? Icons.check_circle
                                            : Icons.schedule,
                                    color: viewModel.isOverdue(task)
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
        );
      },
    );
  }
}
