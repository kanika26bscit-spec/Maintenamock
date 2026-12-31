import 'package:flutter/material.dart';
import '../models/app_notification.dart';

class NotificationsSheet extends StatelessWidget {
  final List<AppNotification> notifications;
  final VoidCallback onMarkAllRead;

  const NotificationsSheet({
    super.key,
    required this.notifications,
    required this.onMarkAllRead,
  });

  (IconData, Color) _styleFor(NotificationType type) {
    return switch (type) {
      NotificationType.assignment => (
          Icons.person_add_alt_1_outlined,
          const Color(0xFF2563EB)
        ),
      NotificationType.deadline => (
          Icons.schedule_outlined,
          const Color(0xFFF59E0B)
        ),
      NotificationType.overdue => (
          Icons.warning_amber_rounded,
          const Color(0xFFEF4444)
        ),
      NotificationType.scheduleChange => (
          Icons.event_repeat_outlined,
          const Color(0xFF0EA5E9)
        ),
      NotificationType.completed => (
          Icons.check_circle_outline,
          const Color(0xFF10B981)
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Notifications',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: () {
                    onMarkAllRead();
                    Navigator.pop(context);
                  },
                  child: const Text('Mark all read'),
                ),
              ],
            ),
            const Divider(),
            if (notifications.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No notifications.'),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final n = notifications[index];
                    final (icon, color) = _styleFor(n.type);
                    return ListTile(
                      leading: Icon(icon, color: color),
                      title: Text(
                        n.title,
                        style: TextStyle(
                          fontWeight:
                              n.isRead ? FontWeight.w400 : FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(n.body),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
