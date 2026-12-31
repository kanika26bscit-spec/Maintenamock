import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';

class TaskCreationDialog extends StatefulWidget {
  final ValueChanged<MaintenanceTask> onCreateTask;
  final MaintenanceTask? initialTask;

  const TaskCreationDialog({
    super.key,
    required this.onCreateTask,
    this.initialTask,
  });

  @override
  State<TaskCreationDialog> createState() => _TaskCreationDialogState();
}

class _TaskCreationDialogState extends State<TaskCreationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _memberCtrl = TextEditingController();

  String _category = 'HVAC';
  TaskPriority _priority = TaskPriority.medium;
  RecurrenceFrequency _recurrence = RecurrenceFrequency.none;
  DateTime _startDate = DateTime.now();
  DateTime _deadline = DateTime.now().add(const Duration(days: 2));

  @override
  void initState() {
    super.initState();
    final t = widget.initialTask;
    if (t != null) {
      _titleCtrl.text = t.title;
      _descCtrl.text = t.notes;
      _locationCtrl.text = t.location;
      _memberCtrl.text = t.assignedTo;
      if (_categories.contains(t.category)) _category = t.category;
      _priority = t.priority;
      _recurrence = t.recurrence;
      _startDate = t.startDate;
      _deadline = t.scheduledDate;
    }
  }

  static const _categories = [
    'HVAC',
    'Electrical',
    'Mechanical',
    'Plumbing',
    'Safety',
    'Grounds',
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locationCtrl.dispose();
    _memberCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _deadline;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_deadline.isBefore(_startDate)) {
            _deadline = _startDate.add(const Duration(days: 1));
          }
        } else {
          _deadline = picked;
        }
      });
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialTask != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit Maintenance Task' : 'Create Maintenance Task'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Task Title *',
                    hintText: 'e.g., HVAC Filter Replacement',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a task title'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Scope of work, parts needed, or safety notes...',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<RecurrenceFrequency>(
                  value: _recurrence,
                  decoration: const InputDecoration(labelText: 'Recurrence'),
                  items: RecurrenceFrequency.values
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.name.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _recurrence = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _category,
                        decoration: const InputDecoration(labelText: 'Category'),
                        items: _categories
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _category = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<TaskPriority>(
                        value: _priority,
                        decoration: const InputDecoration(labelText: 'Priority'),
                        items: TaskPriority.values
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.name.toUpperCase()),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _priority = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Location *',
                    hintText: 'e.g., Building B · Rooftop Unit #3',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter a location'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _memberCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Assignment Member',
                    hintText: 'e.g., Alex Rivera',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<RecurrenceFrequency>(
                  value: _recurrence,
                  decoration: const InputDecoration(labelText: 'Recurrence'),
                  items: RecurrenceFrequency.values
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.name.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _recurrence = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: true),
                        icon: const Icon(Icons.play_arrow_outlined, size: 18),
                        label: Text('Start: ${_formatDate(_startDate)}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: false),
                        icon: const Icon(Icons.event_outlined, size: 18),
                        label: Text('Deadline: ${_formatDate(_deadline)}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            widget.onCreateTask(
              MaintenanceTask(
                id: widget.initialTask?.id ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
                title: _titleCtrl.text.trim(),
                assetName: _locationCtrl.text.trim(),
                location: _locationCtrl.text.trim(),
                category: _category,
                priority: _priority,
                status: widget.initialTask?.status ?? TaskStatus.notStarted,
                recurrence: _recurrence,
                startDate: _startDate,
                scheduledDate: _deadline,
                assignedTo: _memberCtrl.text.trim().isEmpty
                    ? 'Unassigned'
                    : _memberCtrl.text.trim(),
                notes: _descCtrl.text.trim(),
              ),
            );
            Navigator.pop(context);
          },
          child: Text(isEditing ? 'Save Changes' : 'Create Task'),
        ),
      ],
    );
  }
}
