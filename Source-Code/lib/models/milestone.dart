class Milestone {
  final String id;
  final String title;
  final DateTime targetDate;
  final String assignedTo;
  final double progress;
  final String notes;

  const Milestone({
    required this.id,
    required this.title,
    required this.targetDate,
    required this.assignedTo,
    this.progress = 0.0,
    this.notes = '',
  });

  Milestone copyWith({
    String? id,
    String? title,
    DateTime? targetDate,
    String? assignedTo,
    double? progress,
    String? notes,
  }) {
    return Milestone(
      id: id ?? this.id,
      title: title ?? this.title,
      targetDate: targetDate ?? this.targetDate,
      assignedTo: assignedTo ?? this.assignedTo,
      progress: progress ?? this.progress,
      notes: notes ?? this.notes,
    );
  }
}
