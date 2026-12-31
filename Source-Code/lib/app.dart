import 'package:flutter/material.dart';
import 'core/app_config.dart';
import 'models/maintenance_task.dart';
import 'routes/app_routes.dart';
import 'screens/scheduler_dashboard_screen.dart';
import 'theme/app_theme.dart';

class MaintenanceSchedulerApp extends StatefulWidget {
  const MaintenanceSchedulerApp({super.key});

  @override
  State<MaintenanceSchedulerApp> createState() =>
      _MaintenanceSchedulerAppState();
}

class _MaintenanceSchedulerAppState extends State<MaintenanceSchedulerApp> {
  int _selectedIndex = 0;

  final List<MaintenanceTask> _tasks = [
    MaintenanceTask(
      id: '1',
      title: 'HVAC Filter Replacement & Coil Inspection',
      assetName: 'Rooftop Unit #3',
      category: 'HVAC',
      priority: TaskPriority.high,
      status: TaskStatus.scheduled,
      scheduledDate: DateTime.now().add(const Duration(days: 1)),
      assignedTo: 'Alex Rivera',
    ),
    MaintenanceTask(
      id: '2',
      title: 'Generator Load Bank Test',
      assetName: 'Backup Generator B2',
      category: 'Electrical',
      priority: TaskPriority.critical,
      status: TaskStatus.inProgress,
      scheduledDate: DateTime.now(),
      assignedTo: 'Jordan Lee',
    ),
    MaintenanceTask(
      id: '3',
      title: 'Conveyor Belt Tension Calibration',
      assetName: 'Packaging Line A',
      category: 'Mechanical',
      priority: TaskPriority.medium,
      status: TaskStatus.overdue,
      scheduledDate: DateTime.now().subtract(const Duration(days: 2)),
      assignedTo: 'Samira Patel',
    ),
    MaintenanceTask(
      id: '4',
      title: 'Fire Sprinkler Pressure Check',
      assetName: 'Building East Wing',
      category: 'Safety',
      priority: TaskPriority.high,
      status: TaskStatus.completed,
      scheduledDate: DateTime.now().subtract(const Duration(days: 1)),
      assignedTo: 'Chris Morgan',
    ),
  ];

  void _addTask(MaintenanceTask task) {
    setState(() {
      _tasks.insert(0, task);
    });
  }

  void _toggleStatus(MaintenanceTask task) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        final nextStatus = task.status == TaskStatus.completed
            ? TaskStatus.scheduled
            : TaskStatus.completed;
        _tasks[index] = task.copyWith(status: nextStatus);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;
          final body = IndexedStack(
            index: _selectedIndex,
            children: [
              SchedulerDashboardScreen(
                tasks: _tasks,
                onAddTask: _addTask,
                onToggleStatus: _toggleStatus,
              ),
              const _PlaceholderView(
                title: 'Calendar Schedule',
                subtitle: 'Timeline and calendar view coming in next updates.',
                icon: Icons.calendar_month_outlined,
              ),
              const _PlaceholderView(
                title: 'Equipment & Assets',
                subtitle: 'Asset registry and maintenance history.',
                icon: Icons.precision_manufacturing_outlined,
              ),
              const _PlaceholderView(
                title: 'Settings',
                subtitle: 'Notification and team preferences.',
                icon: Icons.settings_outlined,
              ),
            ],
          );

          if (isWide) {
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (i) =>
                        setState(() => _selectedIndex = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Icons.dashboard_outlined),
                        selectedIcon: Icon(Icons.dashboard),
                        label: Text('Dashboard'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.calendar_month_outlined),
                        selectedIcon: Icon(Icons.calendar_month),
                        label: Text('Schedule'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.precision_manufacturing_outlined),
                        selectedIcon: Icon(Icons.precision_manufacturing),
                        label: Text('Assets'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.settings_outlined),
                        selectedIcon: Icon(Icons.settings),
                        label: Text('Settings'),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: body),
                ],
              ),
            );
          }

          return Scaffold(
            body: body,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month),
                  label: 'Schedule',
                ),
                NavigationDestination(
                  icon: Icon(Icons.precision_manufacturing_outlined),
                  selectedIcon: Icon(Icons.precision_manufacturing),
                  label: 'Assets',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Settings',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PlaceholderView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _PlaceholderView({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(subtitle),
          ],
        ),
      ),
    );
  }
}
