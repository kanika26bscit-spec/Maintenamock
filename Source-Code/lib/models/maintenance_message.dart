class MaintenanceMessage {
  final String id;
  final String senderName;
  final String senderRole;
  final String content;
  final DateTime timestamp;
  final String? taskReference;

  const MaintenanceMessage({
    required this.id,
    required this.senderName,
    required this.senderRole,
    required this.content,
    required this.timestamp,
    this.taskReference,
  });
}
