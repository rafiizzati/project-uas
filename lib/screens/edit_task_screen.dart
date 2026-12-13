
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/task_viewmodel.dart';
import '../viewmodels/view_state.dart';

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

  late int? selectedCourseId;
  DateTime? selectedDeadline;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.task.title,
    );

    descriptionController = TextEditingController(
      text: widget.task.description ?? '',
    );

    selectedCourseId = widget.task.courseId;

    selectedDeadline = DateTime.tryParse(
      widget.task.deadline,
    );
  }

  Future<void> selectDeadline() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: selectedDeadline ?? now,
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

    final updatedTask = Task(
      id: widget.task.id,
      courseId: selectedCourseId!,
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      deadline: DateTime(
        selectedDeadline!.year,
        selectedDeadline!.month,
        selectedDeadline!.day,
      ).toIso8601String(),
      status: widget.task.status,
    );

    await widget.viewModel.updateTask(updatedTask);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final courseViewModel = context.watch<CourseViewModel>();
    final courses = courseViewModel.courses;

    final availableCourseIds = courses
        .where((course) => course.id != null)
        .map((course) => course.id!)
        .toSet();

    final dropdownCourseId =
        availableCourseIds.contains(selectedCourseId)
            ? selectedCourseId
            : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Tugas'),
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
                        'Belum ada mata kuliah.',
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
                            initialValue: dropdownCourseId,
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
                            onPressed: isSaving ? null : updateTask,
                            child: isSaving
                                ? const CircularProgressIndicator()
                                : const Text('Simpan Perubahan'),
                          ),
                        ],
                      ),
                    ),
    );
  }
}
