enum TaskPriority { low, medium, high, critical }

enum TaskStatus { scheduled, inProgress, completed, overdue }

class MaintenanceTask {
  final String id;
  final String title;
  final String assetName;
  final String category;
  final TaskPriority priority;
  final TaskStatus status;
  final DateTime scheduledDate;
  final String assignedTo;
  final String notes;

  const MaintenanceTask({
    required this.id,
    required this.title,
    required this.assetName,
    required this.category,
    required this.priority,
    required this.status,
    required this.scheduledDate,
    required this.assignedTo,
    this.notes = '',
  });

  MaintenanceTask copyWith({
    String? id,
    String? title,
    String? assetName,
    String? category,
    TaskPriority? priority,
    TaskStatus? status,
    DateTime? scheduledDate,
    String? assignedTo,
    String? notes,
  }) {
    return MaintenanceTask(
      id: id ?? this.id,
      title: title ?? this.title,
      assetName: assetName ?? this.assetName,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      assignedTo: assignedTo ?? this.assignedTo,
      notes: notes ?? this.notes,
    );
  }
}
