
import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../viewmodels/task_viewmodel.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskViewModel viewModel;

  const TaskFormScreen({
    super.key,
    required this.viewModel,
  });

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController descriptionController =
      TextEditingController();

  final TextEditingController courseIdController =
      TextEditingController();

  DateTime? selectedDeadline;

  final _formKey = GlobalKey<FormState>();

  Future<void> selectDeadline() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        selectedDeadline = date;
      });
    }
  }

  Future<void> saveTask() async {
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

    Task task = Task(
      courseId: int.parse(courseIdController.text),
      title: titleController.text,
      description: descriptionController.text,
      deadline: selectedDeadline!.toIso8601String(),
    );

    await widget.viewModel.addTask(task);

    if (!mounted) return;

    if (widget.viewModel.errorMessage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil ditambahkan.'),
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
        title: const Text('Tambah Tugas'),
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
              onPressed: saveTask,
              child: const Text('Simpan Tugas'),
            ),
          ],
        ),
      ),
    );
  }
}
