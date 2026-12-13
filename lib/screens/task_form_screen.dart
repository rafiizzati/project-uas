
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/view_state.dart';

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
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  int? selectedCourseId;
  DateTime? selectedDeadline;
  bool isSaving = false;

  Future<void> selectDeadline() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDeadline ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(2035),
    );

    if (date != null) {
      setState(() {
        selectedDeadline = date;
      });
    }
  }

  Future<void> saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCourseId == null || selectedDeadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mata kuliah dan deadline harus dipilih.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final task = Task(
      courseId: selectedCourseId!,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      deadline: DateTime(
        selectedDeadline!.year,
        selectedDeadline!.month,
        selectedDeadline!.day,
      ).toIso8601String(),
    );

    await widget.viewModel.addTask(task);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final courseViewModel = context.watch<CourseViewModel>();
    final courses = courseViewModel.courses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Tugas'),
      ),
      body: courseViewModel.state == ViewState.loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : courseViewModel.state == ViewState.error
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        courseViewModel.errorMessage ??
                            'Terjadi kesalahan.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: courseViewModel.retry,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : courses.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada mata kuliah. Tambahkan mata kuliah terlebih dahulu.',
                        textAlign: TextAlign.center,
                      ),
                    )
                  : Form(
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
                              if (value == null ||
                                  value.trim().isEmpty) {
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
                          DropdownButtonFormField<int>(
                            initialValue: selectedCourseId,
                            decoration: const InputDecoration(
                              labelText: 'Mata Kuliah',
                              border: OutlineInputBorder(),
                            ),
                            items: courses
                                .where((course) => course.id != null)
                                .map((course) {
                              return DropdownMenuItem<int>(
                                value: course.id!,
                                child: Text(course.name),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedCourseId = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Pilih mata kuliah.';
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
                                  : 'Deadline: '
                                      '${selectedDeadline!.day}-'
                                      '${selectedDeadline!.month}-'
                                      '${selectedDeadline!.year}',
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: isSaving ? null : saveTask,
                            child: isSaving
                                ? const CircularProgressIndicator()
                                : const Text('Simpan Tugas'),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
