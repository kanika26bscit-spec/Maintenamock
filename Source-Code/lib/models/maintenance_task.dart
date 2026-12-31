enum TaskPriority { low, medium, high, critical }

enum TaskStatus { notStarted, pending, inProgress, completed, overdue }

enum RecurrenceFrequency { none, daily, weekly, monthly, yearly }

class MaintenanceTask {
  final String id;
  final String title;
  final String assetName;
  final String category;
  final String location;
  final TaskPriority priority;
  final TaskStatus status;
  final RecurrenceFrequency recurrence;
  final DateTime startDate;
  final DateTime scheduledDate;
  final String assignedTo;
  final String notes;

  MaintenanceTask({
    required this.id,
    required this.title,
    required this.assetName,
    required this.category,
    this.location = 'Main Building',
    required this.priority,
    required this.status,
    this.recurrence = RecurrenceFrequency.none,
    DateTime? startDate,
    required this.scheduledDate,
    required this.assignedTo,
    this.notes = '',
  }) : startDate = startDate ?? scheduledDate;

  MaintenanceTask copyWith({
    String? id,
    String? title,
    String? assetName,
    String? category,
    String? location,
    TaskPriority? priority,
    TaskStatus? status,
    RecurrenceFrequency? recurrence,
    DateTime? startDate,
    DateTime? scheduledDate,
    String? assignedTo,
    String? notes,
  }) {
    return MaintenanceTask(
      id: id ?? this.id,
      title: title ?? this.title,
      assetName: assetName ?? this.assetName,
      category: category ?? this.category,
      location: location ?? this.location,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      recurrence: recurrence ?? this.recurrence,
      startDate: startDate ?? this.startDate,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      assignedTo: assignedTo ?? this.assignedTo,
      notes: notes ?? this.notes,
    );
  }

  MaintenanceTask? generateNextOccurrence() {
    if (recurrence == RecurrenceFrequency.none) return null;
    final nextDeadline = switch (recurrence) {
      RecurrenceFrequency.daily => scheduledDate.add(const Duration(days: 1)),
      RecurrenceFrequency.weekly => scheduledDate.add(const Duration(days: 7)),
      RecurrenceFrequency.monthly => DateTime(
          scheduledDate.year,
          scheduledDate.month + 1,
          scheduledDate.day,
        ),
      RecurrenceFrequency.yearly => DateTime(
          scheduledDate.year + 1,
          scheduledDate.month,
          scheduledDate.day,
        ),
      RecurrenceFrequency.none => scheduledDate,
    };
    final duration = scheduledDate.difference(startDate);
    return MaintenanceTask(
      id: '${id}_${nextDeadline.millisecondsSinceEpoch}',
      title: title,
      assetName: assetName,
      category: category,
      location: location,
      priority: priority,
      status: TaskStatus.notStarted,
      recurrence: recurrence,
      startDate: nextDeadline.subtract(duration),
      scheduledDate: nextDeadline,
      assignedTo: assignedTo,
      notes: notes,
    );
  }
}
