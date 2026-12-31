import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';
import '../widgets/status_badge.dart';

enum CalendarViewMode { daily, weekly, monthly }

class CalendarScreen extends StatefulWidget {
  final List<MaintenanceTask> tasks;

  const CalendarScreen({super.key, required this.tasks});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  CalendarViewMode _viewMode = CalendarViewMode.weekly;
  DateTime _focusedDate = DateTime.now();

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<MaintenanceTask> get _visibleTasks {
    return widget.tasks.where((t) {
      final d = t.scheduledDate;
      switch (_viewMode) {
        case CalendarViewMode.daily:
          return _isSameDay(d, _focusedDate);
        case CalendarViewMode.weekly:
          final startOfWeek = _focusedDate
              .subtract(Duration(days: _focusedDate.weekday - 1));
          final endOfWeek = startOfWeek.add(const Duration(days: 6));
          final dayOnly = DateTime(d.year, d.month, d.day);
          final startOnly =
              DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
          final endOnly =
              DateTime(endOfWeek.year, endOfWeek.month, endOfWeek.day);
          return !dayOnly.isBefore(startOnly) && !dayOnly.isAfter(endOnly);
        case CalendarViewMode.monthly:
          return d.year == _focusedDate.year && d.month == _focusedDate.month;
      }
    }).toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
  }

  void _stepDate(int direction) {
    setState(() {
      switch (_viewMode) {
        case CalendarViewMode.daily:
          _focusedDate = _focusedDate.add(Duration(days: direction));
        case CalendarViewMode.weekly:
          _focusedDate = _focusedDate.add(Duration(days: 7 * direction));
        case CalendarViewMode.monthly:
          _focusedDate = DateTime(
            _focusedDate.year,
            _focusedDate.month + direction,
            1,
          );
      }
    });
  }

  String _headerLabel() {
    final m = _focusedDate.month.toString().padLeft(2, '0');
    final d = _focusedDate.day.toString().padLeft(2, '0');
    return switch (_viewMode) {
      CalendarViewMode.daily => '${_focusedDate.year}-$m-$d',
      CalendarViewMode.weekly => 'Week of ${_focusedDate.year}-$m-$d',
      CalendarViewMode.monthly => '${_focusedDate.year}-$m',
    };
  }

  @override
  Widget build(BuildContext context) {
    final tasks = _visibleTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Maintenance Calendar',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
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
                SegmentedButton<CalendarViewMode>(
                  segments: const [
                    ButtonSegment(
                      value: CalendarViewMode.daily,
                      label: Text('Daily'),
                      icon: Icon(Icons.today_outlined),
                    ),
                    ButtonSegment(
                      value: CalendarViewMode.weekly,
                      label: Text('Weekly'),
                      icon: Icon(Icons.view_week_outlined),
                    ),
                    ButtonSegment(
                      value: CalendarViewMode.monthly,
                      label: Text('Monthly'),
                      icon: Icon(Icons.calendar_month_outlined),
                    ),
                  ],
                  selected: {_viewMode},
                  onSelectionChanged: (s) =>
                      setState(() => _viewMode = s.first),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => _stepDate(-1),
                      icon: const Icon(Icons.chevron_left),
                      tooltip: 'Previous',
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _focusedDate = DateTime.now()),
                      child: Text(
                        _headerLabel(),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _stepDate(1),
                      icon: const Icon(Icons.chevron_right),
                      tooltip: 'Next',
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: tasks.isEmpty
                  ? const Center(
                      child: Text('No maintenance scheduled for this period.'),
                    )
                  : ListView.separated(
                      itemCount: tasks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final t = tasks[index];
                        final d = t.scheduledDate;
                        final dateStr =
                            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                        return Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.event_note_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            title: Text(
                              t.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '$dateStr · ${t.location} · Priority: ${t.priority.name.toUpperCase()}',
                            ),
                            trailing: StatusBadge(status: t.status),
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
