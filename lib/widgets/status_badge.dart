
import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isOverdue;

  const StatusBadge({
    super.key,
    required this.status,
    this.isOverdue = false,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String label;

    if (status == 'Selesai') {
      backgroundColor = Colors.green.shade100;
      textColor = Colors.green.shade800;
      label = 'Selesai';
    } else if (isOverdue) {
      backgroundColor = Colors.red.shade100;
      textColor = Colors.red.shade800;
      label = 'Terlambat';
    } else {
      backgroundColor = Colors.orange.shade100;
      textColor = Colors.orange.shade800;
      label = 'Belum Selesai';
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
