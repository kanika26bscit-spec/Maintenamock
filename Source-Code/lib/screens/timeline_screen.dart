import 'package:flutter/material.dart';
import '../models/timeline_event.dart';

class TimelineScreen extends StatelessWidget {
  final List<TimelineEvent> events;

  const TimelineScreen({super.key, required this.events});

  (IconData, Color, String) _styleFor(TimelineEventType type) {
    return switch (type) {
      TimelineEventType.taskCreated => (
          Icons.add_task_outlined,
          const Color(0xFF2563EB),
          'Task Created'
        ),
      TimelineEventType.assigned => (
          Icons.person_add_alt_1_outlined,
          const Color(0xFF0EA5E9),
          'Assigned'
        ),
      TimelineEventType.progressUpdate => (
          Icons.trending_up_outlined,
          const Color(0xFFF59E0B),
          'Progress Update'
        ),
      TimelineEventType.milestoneAchieved => (
          Icons.flag_outlined,
          const Color(0xFF8B5CF6),
          'Milestone'
        ),
      TimelineEventType.completed => (
          Icons.check_circle_outline,
          const Color(0xFF10B981),
          'Completed'
        ),
    };
  }

  String _formatDateTime(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    final h = d.hour.toString().padLeft(2, '0');
    final min = d.minute.toString().padLeft(2, '0');
    return '${d.year}-$m-$day $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Maintenance Timeline',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: events.isEmpty
          ? const Center(child: Text('No timeline events yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: events.length,
              itemBuilder: (context, index) {
                final event = events[index];
                final (icon, color, label) = _styleFor(event.type);
                final isLast = index == events.length - 1;

                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: 40,
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.14),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, color: color, size: 18),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  color: Theme.of(context)
                                      .dividerColor
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          label,
                                          style: TextStyle(
                                            color: color,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatDateTime(event.timestamp),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    event.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    event.description,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
