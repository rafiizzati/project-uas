
import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';

class EditTaskScreen extends StatefulWidget {
  final Task task;
  final TaskViewModel viewModel;

  const EditTaskScreen({
    super.key,
    required this.task,
    required this.viewModel,
  });

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController courseIdController;

  DateTime? selectedDeadline;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.task.title,
    );

    descriptionController = TextEditingController(
      text: widget.task.description ?? '',
    );

    courseIdController = TextEditingController(
      text: widget.task.courseId.toString(),
    );

    selectedDeadline = DateTime.tryParse(
      widget.task.deadline,
    );
  }

  Future<void> selectDeadline() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDeadline ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        selectedDeadline = date;
      });
    }
  }

  Future<void> updateTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih deadline tugas.'),
        ),
      );
      return;
    }

    Task updatedTask = Task(
      id: widget.task.id,
      courseId: int.parse(courseIdController.text),
      title: titleController.text,
      description: descriptionController.text,
      deadline: selectedDeadline!.toIso8601String(),
      status: widget.task.status,
      createdAt: widget.task.createdAt,
    );

    await widget.viewModel.updateTask(updatedTask);

    if (!mounted) return;

    if (widget.viewModel.errorMessage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil diperbarui.'),
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.viewModel.errorMessage!),
        ),
      );
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    courseIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Tugas'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Tugas',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Judul tugas harus diisi.';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Deskripsi Tugas',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: courseIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'ID Mata Kuliah',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'ID mata kuliah harus diisi.';
                }

                if (int.tryParse(value) == null) {
                  return 'ID harus berupa angka.';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: selectDeadline,
              icon: const Icon(Icons.calendar_month),
              label: Text(
                selectedDeadline == null
                    ? 'Pilih Deadline'
                    : 'Deadline: ${selectedDeadline!.day}-'
                        '${selectedDeadline!.month}-'
                        '${selectedDeadline!.year}',
              ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: updateTask,
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }
}
