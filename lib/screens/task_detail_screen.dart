
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';
import 'edit_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;
  final TaskViewModel viewModel;

  const TaskDetailScreen({
    super.key,
    required this.task,
    required this.viewModel,
  });

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task task;

  @override
  void initState() {
    super.initState();
    task = widget.task;
  }

  Future<void> editTask() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditTaskScreen(
          viewModel: widget.viewModel,
          task: task,
        ),
      ),
    );

    if (!mounted) return;

    final updatedTask = widget.viewModel.tasks.firstWhere(
      (item) => item.id == task.id,
      orElse: () => task,
    );

    setState(() {
      task = updatedTask;
    });
  }

  Future<void> deleteTask() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus tugas ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || task.id == null) return;

    await widget.viewModel.deleteTask(task.id!);

    if (!mounted) return;

    if (widget.viewModel.errorMessage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil dihapus.')),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.viewModel.errorMessage!)),
      );
    }
  }

  Future<void> changeStatus() async {
    if (task.id == null) return;

    final newStatus = task.status == 'Selesai'
        ? 'Belum Selesai'
        : 'Selesai';

    await widget.viewModel.updateTaskStatus(task.id!, newStatus);

    if (!mounted) return;

    if (widget.viewModel.errorMessage == null) {
      final updatedTask = widget.viewModel.tasks.firstWhere(
        (item) => item.id == task.id,
        orElse: () => task,
      );

      setState(() {
        task = updatedTask;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status diubah menjadi $newStatus.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.viewModel.errorMessage!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadline = DateTime.tryParse(task.deadline);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          IconButton(
            onPressed: editTask,
            icon: const Icon(Icons.edit),
            tooltip: 'Edit tugas',
          ),
          IconButton(
            onPressed: deleteTask,
            icon: const Icon(Icons.delete),
            tooltip: 'Hapus tugas',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Deskripsi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              task.description == null || task.description!.isEmpty
                  ? 'Tidak ada deskripsi.'
                  : task.description!,
            ),
            const SizedBox(height: 24),
            const Text(
              'Deadline',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              deadline == null
                  ? task.deadline
                  : DateFormat('dd-MM-yyyy').format(deadline),
            ),
            const SizedBox(height: 24),
            const Text(
              'Status Tugas',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(task.status),
              backgroundColor: task.status == 'Selesai'
                  ? Colors.green.shade100
                  : Colors.orange.shade100,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: changeStatus,
                icon: Icon(
                  task.status == 'Selesai' ? Icons.undo : Icons.check,
                ),
                label: Text(
                  task.status == 'Selesai'
                      ? 'Tandai Belum Selesai'
                      : 'Tandai Selesai',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
