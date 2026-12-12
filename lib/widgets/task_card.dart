
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.isOverdue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    DateTime? deadline = DateTime.tryParse(task.deadline);

    Color statusColor = task.status == 'Selesai'
        ? Colors.green
        : isOverdue
            ? Colors.red
            : Colors.orange;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        title: Text(
          task.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                deadline == null
                    ? 'Deadline: ${task.deadline}'
                    : 'Deadline: ${DateFormat('dd-MM-yyyy').format(deadline)}',
              ),
              const SizedBox(height: 6),
              Text(
                isOverdue && task.status != 'Selesai'
                    ? 'Terlambat'
                    : task.status,
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        trailing: Icon(
          isOverdue && task.status != 'Selesai'
              ? Icons.warning
              : task.status == 'Selesai'
                  ? Icons.check_circle
                  : Icons.schedule,
          color: statusColor,
        ),
      ),
    );
  }
}
