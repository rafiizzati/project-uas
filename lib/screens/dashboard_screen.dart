
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../viewmodels/task_viewmodel.dart';

class DashboardScreen extends StatelessWidget {
  final TaskViewModel viewModel;

  const DashboardScreen({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TaskMate'),
        centerTitle: true,
      ),
      body: AnimatedBuilder(
        animation: viewModel,
        builder: (context, child) {
          if (viewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (viewModel.errorMessage != null) {
            return Center(
              child: Text(viewModel.errorMessage!),
            );
          }

          return RefreshIndicator(
            onRefresh: viewModel.loadTasks,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    _buildCard(
                      'Total Tugas',
                      viewModel.totalTasks,
                      Colors.blue,
                    ),
                    _buildCard(
                      'Selesai',
                      viewModel.completedTasks,
                      Colors.green,
                    ),
                    _buildCard(
                      'Belum Selesai',
                      viewModel.pendingTasks,
                      Colors.orange,
                    ),
                    _buildCard(
                      'Terlambat',
                      viewModel.overdueCount,
                      Colors.red,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                const Text(
                  'Daftar Tugas',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                if (viewModel.tasks.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Belum ada tugas.'),
                    ),
                  ),

                ...viewModel.tasks.map((task) {
                  return Card(
                    child: ListTile(
                      title: Text(task.title),
                      subtitle: Text(
                        'Deadline: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(task.deadline))}',
                      ),
                      trailing: Text(task.status),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(
    String title,
    int value,
    Color color,
  ) {
    return Card(
      color: color.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
