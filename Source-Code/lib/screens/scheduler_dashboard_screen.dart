import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';

class SchedulerDashboardScreen extends StatefulWidget {
  final List<MaintenanceTask> tasks;
  final ValueChanged<MaintenanceTask> onAddTask;
  final ValueChanged<MaintenanceTask> onToggleStatus;

  const SchedulerDashboardScreen({
    super.key,
    required this.tasks,
    required this.onAddTask,
    required this.onToggleStatus,
  });

  @override
  State<SchedulerDashboardScreen> createState() =>
      _SchedulerDashboardScreenState();
}

class _SchedulerDashboardScreenState extends State<SchedulerDashboardScreen> {
  TaskStatus? _selectedFilter;
  String _searchQuery = '';

  List<MaintenanceTask> get _filteredTasks {
    return widget.tasks.where((task) {
      final matchesFilter =
          _selectedFilter == null || task.status == _selectedFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          task.title.toLowerCase().contains(q) ||
          task.assetName.toLowerCase().contains(q) ||
          task.assignedTo.toLowerCase().contains(q);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final totalRequests = widget.tasks.length;
    final pendingTasks = widget.tasks
        .where((t) =>
            t.status == TaskStatus.scheduled ||
            t.status == TaskStatus.inProgress)
        .length;
    final completedTasks =
        widget.tasks.where((t) => t.status == TaskStatus.completed).length;
    final overdueTasks =
        widget.tasks.where((t) => t.status == TaskStatus.overdue).length;
    final completionRate =
        totalRequests == 0 ? 0.0 : completedTasks / totalRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Maintenance Scheduler',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: () => _showAddTaskDialog(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Task'),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;
          final crossAxisCount = constraints.maxWidth >= 1100
              ? 4
              : isWide
                  ? 2
                  : 2;

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 28 : 16,
              vertical: 20,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1280),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: isWide ? 2.1 : 1.75,
                      children: [
                        _KpiCard(
                          title: 'Total Requests',
                          value: '$totalRequests',
                          icon: Icons.assignment_outlined,
                          color: const Color(0xFF2563EB),
                        ),
                        _KpiCard(
                          title: 'Pending Tasks',
                          value: '$pendingTasks',
                          icon: Icons.pending_actions_outlined,
                          color: const Color(0xFFF59E0B),
                        ),
                        _KpiCard(
                          title: 'Completed Tasks',
                          value: '$completedTasks',
                          icon: Icons.task_alt_outlined,
                          color: const Color(0xFF10B981),
                        ),
                        _KpiCard(
                          title: 'Overdue Tasks',
                          value: '$overdueTasks',
                          icon: Icons.warning_amber_rounded,
                          color: const Color(0xFFEF4444),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Admin Overview — Completion Rate',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${(completionRate * 100).round()}%',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: completionRate,
                                minHeight: 8,
                                backgroundColor: const Color(0xFFE2E8F0),
                                color: const Color(0xFF10B981),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        SizedBox(
                          width: isWide ? 320 : double.infinity,
                          child: TextField(
                            onChanged: (v) => setState(() => _searchQuery = v),
                            decoration: const InputDecoration(
                              hintText: 'Search tasks, assets, technicians...',
                              prefixIcon: Icon(Icons.search),
                              isDense: true,
                            ),
                          ),
                        ),
                        FilterChip(
                          label: const Text('All'),
                          selected: _selectedFilter == null,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = null),
                        ),
                        ...TaskStatus.values.map((status) {
                          return FilterChip(
                            label: Text(_statusLabel(status)),
                            selected: _selectedFilter == status,
                            onSelected: (_) =>
                                setState(() => _selectedFilter = status),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_filteredTasks.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.inbox_outlined,
                                  size: 48,
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'No maintenance tasks match your filter.',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _filteredTasks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final task = _filteredTasks[index];
                          return _TaskCard(
                            task: task,
                            onToggleStatus: () => widget.onToggleStatus(task),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showAddTaskDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final assetCtrl = TextEditingController();
    final techCtrl = TextEditingController();
    TaskPriority priority = TaskPriority.medium;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Schedule Maintenance Task'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Task Title',
                        hintText: 'e.g., HVAC Filter Replacement',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: assetCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Asset / Equipment',
                        hintText: 'e.g., Rooftop Unit #3',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: techCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Assigned Technician',
                        hintText: 'e.g., Alex Rivera',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<TaskPriority>(
                      value: priority,
                      decoration: const InputDecoration(labelText: 'Priority'),
                      items: TaskPriority.values
                          .map((p) => DropdownMenuItem(
                                value: p,
                                child: Text(p.name.toUpperCase()),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setDialogState(() => priority = v);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty) return;
                    widget.onAddTask(
                      MaintenanceTask(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        title: titleCtrl.text.trim(),
                        assetName: assetCtrl.text.trim().isEmpty
                            ? 'General Facility'
                            : assetCtrl.text.trim(),
                        category: 'Preventive',
                        priority: priority,
                        status: TaskStatus.scheduled,
                        scheduledDate:
                            DateTime.now().add(const Duration(days: 2)),
                        assignedTo: techCtrl.text.trim().isEmpty
                            ? 'Unassigned'
                            : techCtrl.text.trim(),
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Schedule'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final MaintenanceTask task;
  final VoidCallback onToggleStatus;

  const _TaskCard({
    required this.task,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${task.scheduledDate.year}-${task.scheduledDate.month.toString().padLeft(2, '0')}-${task.scheduledDate.day.toString().padLeft(2, '0')}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            IconButton(
              onPressed: onToggleStatus,
              icon: Icon(
                task.status == TaskStatus.completed
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: task.status == TaskStatus.completed
                    ? const Color(0xFF10B981)
                    : Theme.of(context).colorScheme.outline,
              ),
              tooltip: 'Toggle completion',
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: task.status == TaskStatus.completed
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      _MetaChip(
                        icon: Icons.precision_manufacturing_outlined,
                        label: task.assetName,
                      ),
                      _MetaChip(
                        icon: Icons.person_outline,
                        label: task.assignedTo,
                      ),
                      _MetaChip(
                        icon: Icons.calendar_today_outlined,
                        label: dateStr,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _StatusBadge(status: task.status),
                const SizedBox(height: 6),
                Text(
                  task.priority.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _priorityColor(task.priority),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TaskStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      TaskStatus.scheduled => const Color(0xFF0EA5E9),
      TaskStatus.inProgress => const Color(0xFFF59E0B),
      TaskStatus.completed => const Color(0xFF10B981),
      TaskStatus.overdue => const Color(0xFFEF4444),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

String _statusLabel(TaskStatus status) {
  return switch (status) {
    TaskStatus.scheduled => 'Scheduled',
    TaskStatus.inProgress => 'In Progress',
    TaskStatus.completed => 'Completed',
    TaskStatus.overdue => 'Overdue',
  };
}

Color _priorityColor(TaskPriority priority) {
  return switch (priority) {
    TaskPriority.low => const Color(0xFF64748B),
    TaskPriority.medium => const Color(0xFF0EA5E9),
    TaskPriority.high => const Color(0xFFF59E0B),
    TaskPriority.critical => const Color(0xFFEF4444),
  };
}
