import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';

class StatusBadge extends StatelessWidget {
  final TaskStatus status;

  const StatusBadge({super.key, required this.status});

  static String labelFor(TaskStatus status) {
    return switch (status) {
      TaskStatus.notStarted => 'Not Started',
      TaskStatus.pending => 'Pending',
      TaskStatus.inProgress => 'In Progress',
      TaskStatus.completed => 'Completed',
      TaskStatus.overdue => 'Overdue',
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TaskStatus.notStarted => const Color(0xFF64748B),
      TaskStatus.pending => const Color(0xFF0EA5E9),
      TaskStatus.inProgress => const Color(0xFFF59E0B),
      TaskStatus.completed => const Color(0xFF10B981),
      TaskStatus.overdue => const Color(0xFFEF4444),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        labelFor(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
