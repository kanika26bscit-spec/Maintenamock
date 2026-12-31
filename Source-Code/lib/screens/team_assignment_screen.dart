import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';
import '../widgets/status_badge.dart';

class TeamAssignmentScreen extends StatelessWidget {
  final List<MaintenanceTask> tasks;
  final List<String> members;
  final void Function(String taskId, String member) onAssignTask;

  const TeamAssignmentScreen({
    super.key,
    required this.tasks,
    required this.members,
    required this.onAssignTask,
  });

  Future<void> _showAssignDialog(
    BuildContext context,
    MaintenanceTask task,
  ) async {
    String selected = members.contains(task.assignedTo)
        ? task.assignedTo
        : members.first;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Assign Maintenance Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selected,
                decoration: const InputDecoration(labelText: 'Assign to Member'),
                items: members
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selected = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                onAssignTask(task.id, selected);
                Navigator.pop(ctx);
              },
              child: const Text('Assign'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Team & Responsibility',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Member Workload',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: members.map((member) {
              final memberTasks =
                  tasks.where((t) => t.assignedTo == member).toList();
              final active = memberTasks
                  .where((t) => t.status != TaskStatus.completed)
                  .length;
              return SizedBox(
                width: 220,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              child: Text(member[0].toUpperCase()),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                member,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${memberTasks.length} total · $active active',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            'Task Responsibility Tracker',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ...tasks.map((task) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  title: Text(
                    task.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'Assigned to: ${task.assignedTo} · ${task.location}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatusBadge(status: task.status),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => _showAssignDialog(context, task),
                        icon: const Icon(Icons.person_add_alt_1_outlined,
                            size: 16),
                        label: const Text('Reassign'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
