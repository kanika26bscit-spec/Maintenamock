import 'package:flutter/material.dart';
import '../models/maintenance_task.dart';
import '../widgets/kpi_card.dart';
import '../widgets/status_badge.dart';

class MemberDashboardScreen extends StatelessWidget {
  final String memberName;
  final List<MaintenanceTask> tasks;
  final ValueChanged<MaintenanceTask> onToggleStatus;

  const MemberDashboardScreen({
    super.key,
    required this.memberName,
    required this.tasks,
    required this.onToggleStatus,
  });

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final myTasks = tasks
        .where((t) => t.assignedTo.toLowerCase() == memberName.toLowerCase())
        .toList();
    final activeTasks =
        myTasks.where((t) => t.status != TaskStatus.completed).toList()
          ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    final completedTasks =
        myTasks.where((t) => t.status == TaskStatus.completed).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Welcome, $memberName',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isWide ? 2.1 : 1.75,
                  children: [
                    KpiCard(
                      title: 'Assigned Tasks',
                      value: '${myTasks.length}',
                      icon: Icons.assignment_ind_outlined,
                      color: const Color(0xFF2563EB),
                    ),
                    KpiCard(
                      title: 'Upcoming Deadlines',
                      value: '${activeTasks.length}',
                      icon: Icons.event_outlined,
                      color: const Color(0xFFF59E0B),
                    ),
                    KpiCard(
                      title: 'Completed Activities',
                      value: '${completedTasks.length}',
                      icon: Icons.task_alt_outlined,
                      color: const Color(0xFF10B981),
                    ),
                    KpiCard(
                      title: 'Responsibilities',
                      value: '${activeTasks.map((t) => t.category).toSet().length}',
                      icon: Icons.work_outline,
                      color: const Color(0xFF6366F1),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Current Responsibilities & Upcoming Deadlines',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (activeTasks.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No active responsibilities assigned.'),
                    ),
                  )
                else
                  ...activeTasks.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            leading: IconButton(
                              icon: const Icon(Icons.radio_button_unchecked),
                              onPressed: () => onToggleStatus(t),
                            ),
                            title: Text(
                              t.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${t.category} · ${t.location} · Deadline: ${_fmt(t.scheduledDate)}',
                            ),
                            trailing: StatusBadge(status: t.status),
                          ),
                        ),
                      )),
                const SizedBox(height: 20),
                const Text(
                  'Completed Activities',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (completedTasks.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text('No completed activities yet.'),
                    ),
                  )
                else
                  ...completedTasks.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.check_circle,
                              color: Color(0xFF10B981),
                            ),
                            title: Text(t.title),
                            subtitle: Text('${t.location} · ${_fmt(t.scheduledDate)}'),
                            trailing: StatusBadge(status: t.status),
                          ),
                        ),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}
