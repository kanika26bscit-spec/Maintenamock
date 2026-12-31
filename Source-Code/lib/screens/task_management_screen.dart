import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';
import '../widgets/status_badge.dart';
import '../widgets/task_creation_dialog.dart';

enum TaskSortBy { deadlineAsc, deadlineDesc, priorityHigh, titleAsc }

enum DeadlineFilter { all, overdue, dueToday, dueThisWeek }

class TaskManagementScreen extends StatefulWidget {
  final List<MaintenanceTask> tasks;
  final ValueChanged<MaintenanceTask> onAddTask;
  final ValueChanged<MaintenanceTask> onUpdateTask;
  final ValueChanged<String> onDeleteTask;

  const TaskManagementScreen({
    super.key,
    required this.tasks,
    required this.onAddTask,
    required this.onUpdateTask,
    required this.onDeleteTask,
  });

  @override
  State<TaskManagementScreen> createState() => _TaskManagementScreenState();
}

class _TaskManagementScreenState extends State<TaskManagementScreen> {
  String _search = '';
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;
  String? _categoryFilter;
  String? _memberFilter;
  DeadlineFilter _deadlineFilter = DeadlineFilter.all;
  TaskSortBy _sortBy = TaskSortBy.deadlineAsc;

  List<MaintenanceTask> get _processedTasks {
    final q = _search.trim().toLowerCase();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekEnd = today.add(const Duration(days: 7));

    final filtered = widget.tasks.where((t) {
      final matchesSearch = q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.notes.toLowerCase().contains(q) ||
          t.location.toLowerCase().contains(q) ||
          t.assignedTo.toLowerCase().contains(q) ||
          t.category.toLowerCase().contains(q);
      final matchesStatus = _statusFilter == null || t.status == _statusFilter;
      final matchesPriority =
          _priorityFilter == null || t.priority == _priorityFilter;
      final matchesCategory =
          _categoryFilter == null || t.category == _categoryFilter;
      final matchesMember =
          _memberFilter == null || t.assignedTo == _memberFilter;
      final due = DateTime(
        t.scheduledDate.year,
        t.scheduledDate.month,
        t.scheduledDate.day,
      );
      final matchesDeadline = switch (_deadlineFilter) {
        DeadlineFilter.all => true,
        DeadlineFilter.overdue =>
          due.isBefore(today) && t.status != TaskStatus.completed,
        DeadlineFilter.dueToday => due == today,
        DeadlineFilter.dueThisWeek =>
          !due.isBefore(today) && !due.isAfter(weekEnd),
      };
      return matchesSearch &&
          matchesStatus &&
          matchesPriority &&
          matchesCategory &&
          matchesMember &&
          matchesDeadline;
    }).toList();

    filtered.sort((a, b) {
      switch (_sortBy) {
        case TaskSortBy.deadlineAsc:
          return a.scheduledDate.compareTo(b.scheduledDate);
        case TaskSortBy.deadlineDesc:
          return b.scheduledDate.compareTo(a.scheduledDate);
        case TaskSortBy.priorityHigh:
          return b.priority.index.compareTo(a.priority.index);
        case TaskSortBy.titleAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      }
    });
    return filtered;
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _confirmDelete(MaintenanceTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onDeleteTask(task.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _processedTasks;
    final categories = widget.tasks.map((t) => t.category).toSet().toList();
    final members = widget.tasks.map((t) => t.assignedTo).toSet().toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Management',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) =>
                    TaskCreationDialog(onCreateTask: widget.onAddTask),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Task'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 280,
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search title, location, member...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                    ),
                  ),
                ),
                DropdownButton<TaskStatus?>(
                  value: _statusFilter,
                  hint: const Text('Status: All'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Statuses')),
                    ...TaskStatus.values.map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(StatusBadge.labelFor(s)),
                        )),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v),
                ),
                DropdownButton<TaskPriority?>(
                  value: _priorityFilter,
                  hint: const Text('Priority: All'),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('All Priorities')),
                    ...TaskPriority.values.map((p) => DropdownMenuItem(
                          value: p,
                          child: Text(p.name.toUpperCase()),
                        )),
                  ],
                  onChanged: (v) => setState(() => _priorityFilter = v),
                ),
                DropdownButton<String?>(
                  value: _categoryFilter,
                  hint: const Text('Category: All'),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('All Categories')),
                    ...categories.map(
                        (c) => DropdownMenuItem(value: c, child: Text(c))),
                  ],
                  onChanged: (v) => setState(() => _categoryFilter = v),
                ),
                DropdownButton<String?>(
                  value: _memberFilter,
                  hint: const Text('Member: All'),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('All Members')),
                    ...members.map(
                        (m) => DropdownMenuItem(value: m, child: Text(m))),
                  ],
                  onChanged: (v) => setState(() => _memberFilter = v),
                ),
                DropdownButton<DeadlineFilter>(
                  value: _deadlineFilter,
                  items: const [
                    DropdownMenuItem(
                      value: DeadlineFilter.all,
                      child: Text('Deadline: All'),
                    ),
                    DropdownMenuItem(
                      value: DeadlineFilter.overdue,
                      child: Text('Overdue'),
                    ),
                    DropdownMenuItem(
                      value: DeadlineFilter.dueToday,
                      child: Text('Due Today'),
                    ),
                    DropdownMenuItem(
                      value: DeadlineFilter.dueThisWeek,
                      child: Text('Due This Week'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _deadlineFilter = v);
                  },
                ),
                DropdownButton<TaskSortBy>(
                  value: _sortBy,
                  items: const [
                    DropdownMenuItem(
                      value: TaskSortBy.deadlineAsc,
                      child: Text('Sort: Deadline (Earliest)'),
                    ),
                    DropdownMenuItem(
                      value: TaskSortBy.deadlineDesc,
                      child: Text('Sort: Deadline (Latest)'),
                    ),
                    DropdownMenuItem(
                      value: TaskSortBy.priorityHigh,
                      child: Text('Sort: Highest Priority'),
                    ),
                    DropdownMenuItem(
                      value: TaskSortBy.titleAsc,
                      child: Text('Sort: Title (A–Z)'),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _sortBy = v);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: tasks.isEmpty
                  ? const Center(child: Text('No tasks found.'))
                  : ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final t = tasks[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            title: Text(
                              t.title,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '${t.category} · ${t.location} · ${t.assignedTo} · Due ${_formatDate(t.scheduledDate)}',
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                StatusBadge(status: t.status),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  tooltip: 'Edit task',
                                  onPressed: () => showDialog<void>(
                                    context: context,
                                    builder: (_) => TaskCreationDialog(
                                      initialTask: t,
                                      onCreateTask: widget.onUpdateTask,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFEF4444),
                                  ),
                                  tooltip: 'Delete task',
                                  onPressed: () => _confirmDelete(t),
                                ),
                              ],
                            ),
                          ),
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
