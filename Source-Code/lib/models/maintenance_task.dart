enum TaskPriority { low, medium, high, critical }

enum TaskStatus { notStarted, pending, inProgress, completed, overdue }

class MaintenanceTask {
  final String id;
  final String title;
  final String assetName;
  final String category;
  final String location;
  final TaskPriority priority;
  final TaskStatus status;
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
      startDate: startDate ?? this.startDate,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      assignedTo: assignedTo ?? this.assignedTo,
      notes: notes ?? this.notes,
    );
  }
}
