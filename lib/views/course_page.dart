import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/course.dart';
import '../viewmodels/course_viewmodel.dart';
import '../viewmodels/view_state.dart';
import 'widgets.dart';

class CoursePage extends StatelessWidget {
  const CoursePage({super.key});

  Future<void> _openForm(BuildContext context, {Course? course}) async {
    final result = await showDialog<Course>(
      context: context,
      builder: (_) => _CourseDialog(course: course),
    );
    if (result == null || !context.mounted) return;
    final vm = context.read<CourseViewModel>();
    final ok = await vm.saveCourse(result);
    if (context.mounted) {
      showMessage(context,
          ok ? 'Mata kuliah disimpan' : (vm.lastError ?? 'Gagal menyimpan'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CourseViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mata Kuliah')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Mata kuliah'),
      ),
      body: switch (vm.state) {
        ViewState.loading => const Center(child: CircularProgressIndicator()),
        ViewState.error => ErrorView(
            message: vm.errorMessage ?? 'Terjadi kesalahan', onRetry: vm.retry),
        ViewState.empty => const Center(
            child: Text('Belum ada mata kuliah. Tekan tombol + untuk menambah.')),
        ViewState.success => ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: vm.courses.length,
            itemBuilder: (_, i) {
              final c = vm.courses[i];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  title: Text(c.name),
                  subtitle: Text(c.lecturer.isEmpty ? '-' : c.lecturer),
                  onTap: () => _openForm(context, course: c),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Hapus',
                    onPressed: () async {
                      final yes = await confirmDelete(
                          context, 'Hapus mata kuliah "${c.name}"?');
                      if (!yes) return;
                      final ok = await vm.deleteCourse(c.id!);
                      if (context.mounted) {
                        showMessage(
                            context,
                            ok
                                ? 'Mata kuliah dihapus'
                                : (vm.lastError ?? 'Gagal menghapus'));
                      }
                    },
                  ),
                ),
              );
            },
          ),
      },
    );
  }
}

class _CourseDialog extends StatefulWidget {
  const _CourseDialog({this.course});
  final Course? course;

  @override
  State<_CourseDialog> createState() => _CourseDialogState();
}

class _CourseDialogState extends State<_CourseDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: widget.course?.name ?? '');
  late final TextEditingController _lecturer =
      TextEditingController(text: widget.course?.lecturer ?? '');

  @override
  void dispose() {
    _name.dispose();
    _lecturer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
          widget.course == null ? 'Tambah Mata Kuliah' : 'Ubah Mata Kuliah'),
      content: Form(
        key: _formKey,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nama mata kuliah'),
            validator: (v) =>
                (v?.trim().isEmpty ?? true) ? 'Nama wajib diisi' : null,
          ),
          TextFormField(
            controller: _lecturer,
            decoration: const InputDecoration(labelText: 'Dosen (opsional)'),
          ),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
                context,
                Course(
                  id: widget.course?.id,
                  name: _name.text.trim(),
                  lecturer: _lecturer.text.trim(),
                ));
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}