enum TimelineEventType {
  taskCreated,
  assigned,
  progressUpdate,
  milestoneAchieved,
  completed,
}

class TimelineEvent {
  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final TimelineEventType type;

  const TimelineEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
  });
}
