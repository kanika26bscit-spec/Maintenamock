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

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'assetName': assetName,
        'category': category,
        'location': location,
        'priority': priority.name,
        'status': status.name,
        'recurrence': recurrence.name,
        'startDate': startDate.toIso8601String(),
        'scheduledDate': scheduledDate.toIso8601String(),
        'assignedTo': assignedTo,
        'notes': notes,
      };

  factory MaintenanceTask.fromJson(Map<String, dynamic> json) =>
      MaintenanceTask(
        id: json['id'] as String,
        title: json['title'] as String,
        assetName: (json['assetName'] as String?) ?? 'General',
        category: (json['category'] as String?) ?? 'General Repairs',
        location: (json['location'] as String?) ?? 'Main Building',
        priority: TaskPriority.values.firstWhere(
          (p) => p.name == json['priority'],
          orElse: () => TaskPriority.medium,
        ),
        status: TaskStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => TaskStatus.notStarted,
        ),
        recurrence: RecurrenceFrequency.values.firstWhere(
          (r) => r.name == json['recurrence'],
          orElse: () => RecurrenceFrequency.none,
        ),
        startDate: DateTime.tryParse(json['startDate'] as String? ?? ''),
        scheduledDate:
            DateTime.tryParse(json['scheduledDate'] as String? ?? '') ??
                DateTime.now(),
        assignedTo: (json['assignedTo'] as String?) ?? 'Unassigned',
        notes: (json['notes'] as String?) ?? '',
      );
}
