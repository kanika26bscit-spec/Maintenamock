import 'package:flutter/material.dart';
import 'core/app_config.dart';
import 'models/app_notification.dart';
import 'models/community_member.dart';
import 'models/maintenance_category.dart';
import 'models/maintenance_message.dart';
import 'models/maintenance_task.dart';
import 'models/milestone.dart';
import 'models/timeline_event.dart';
import 'routes/app_routes.dart';
import 'screens/auth_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/member_dashboard_screen.dart';
import 'screens/members_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/milestones_screen.dart';
import 'screens/progress_tracking_screen.dart';
import 'screens/scheduler_dashboard_screen.dart';
import 'screens/task_management_screen.dart';
import 'screens/team_assignment_screen.dart';
import 'screens/timeline_screen.dart';
import 'services/auth_service.dart';
import 'services/database_service.dart';
import 'theme/app_theme.dart';
import 'widgets/notifications_sheet.dart';

class MaintenanceSchedulerApp extends StatefulWidget {
  const MaintenanceSchedulerApp({super.key});

  @override
  State<MaintenanceSchedulerApp> createState() =>
      _MaintenanceSchedulerAppState();
}

class _MaintenanceSchedulerAppState extends State<MaintenanceSchedulerApp> {
  final AuthService _authService = AuthService();
  final DatabaseService _db = DatabaseService();
  AppUser? _currentUser;
  bool _isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    final user = await _authService.restoreSession();
    final loadedTasks = await _db.loadTasks(_tasks);
    if (mounted) {
      setState(() {
        _currentUser = user;
        _tasks
          ..clear()
          ..addAll(loadedTasks);
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (mounted) {
      setState(() {
        _currentUser = null;
        _selectedIndex = 0;
      });
    }
  }
  final List<MaintenanceCategory> _categories = MaintenanceCategory.defaults();

  final List<MaintenanceTask> _tasks = [
    MaintenanceTask(
      id: '1',
      title: 'HVAC Filter Replacement & Coil Inspection',
      assetName: 'Rooftop Unit #3',
      category: 'HVAC',
      priority: TaskPriority.high,
      status: TaskStatus.pending,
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

  final List<TimelineEvent> _timeline = [
    TimelineEvent(
      id: 'e1',
      title: 'Fire Sprinkler Pressure Check',
      description: 'Completed by Chris Morgan at Building East Wing',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      type: TimelineEventType.completed,
    ),
    TimelineEvent(
      id: 'e2',
      title: 'Q1 Preventive HVAC & Electrical Audit',
      description: 'Milestone progress updated to 65% by Alex Rivera',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      type: TimelineEventType.progressUpdate,
    ),
    TimelineEvent(
      id: 'e3',
      title: 'Generator Load Bank Test',
      description: 'Assigned to Jordan Lee',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      type: TimelineEventType.assigned,
    ),
    TimelineEvent(
      id: 'e4',
      title: 'HVAC Filter Replacement & Coil Inspection',
      description: 'Task created for Rooftop Unit #3',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      type: TimelineEventType.taskCreated,
    ),
  ];

  void _recordEvent(String title, String description, TimelineEventType type) {
    _timeline.insert(
      0,
      TimelineEvent(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        timestamp: DateTime.now(),
        type: type,
      ),
    );
  }

  void _addTask(MaintenanceTask task) {
    setState(() {
      _tasks.insert(0, task);
      _recordEvent(
        task.title,
        'Created for ${task.location} · Assigned to ${task.assignedTo}',
        TimelineEventType.taskCreated,
      );
    });
    _db.saveTasks(_tasks);
  }

  void _updateTask(MaintenanceTask updated) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == updated.id);
      if (index != -1) {
        _tasks[index] = updated;
      }
    });
    _db.saveTasks(_tasks);
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
    _db.saveTasks(_tasks);
  }

  void _toggleStatus(MaintenanceTask task) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        final nextStatus = task.status == TaskStatus.completed
            ? TaskStatus.pending
            : TaskStatus.completed;
        _tasks[index] = task.copyWith(status: nextStatus);
        if (nextStatus == TaskStatus.completed) {
          _recordEvent(
            task.title,
            'Completed by ${task.assignedTo}',
            TimelineEventType.completed,
          );
          final nextTask = task.generateNextOccurrence();
          if (nextTask != null) {
            _tasks.insert(0, nextTask);
          }
        }
      }
    });
    _db.saveTasks(_tasks);
  }

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Overdue Task Alert',
      body: 'Conveyor Belt Tension Calibration is past its deadline.',
      type: NotificationType.overdue,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Upcoming Deadline',
      body: 'HVAC Filter Replacement & Coil Inspection is due tomorrow.',
      type: NotificationType.deadline,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  void _markAllNotificationsRead() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => NotificationsSheet(
        notifications: _notifications,
        onMarkAllRead: _markAllNotificationsRead,
      ),
    );
  }

  final List<MaintenanceMessage> _messages = [
    MaintenanceMessage(
      id: 'msg1',
      senderName: 'Community Admin',
      senderRole: 'ADMIN',
      content: 'Please prioritize the Rooftop Unit #3 filter replacement before Friday.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
    MaintenanceMessage(
      id: 'msg2',
      senderName: 'Alex Rivera',
      senderRole: 'MEMBER',
      content: 'Filters are in stock. Starting inspection tomorrow morning.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
  ];

  void _sendMessage(String content) {
    final user = _currentUser;
    if (user == null) return;
    setState(() {
      _messages.add(
        MaintenanceMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderName: user.name,
          senderRole: user.role.name.toUpperCase(),
          content: content,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  final List<CommunityMember> _communityMembers = [
    const CommunityMember(
      id: 'mem1',
      name: 'Alex Rivera',
      role: 'HVAC Technician',
      email: 'alex.rivera@oakridge.org',
      phone: '555-0101',
      unitOrZone: 'North Wing',
    ),
    const CommunityMember(
      id: 'mem2',
      name: 'Jordan Lee',
      role: 'Electrical Lead',
      email: 'jordan.lee@oakridge.org',
      phone: '555-0102',
      unitOrZone: 'Power & Backup',
    ),
    const CommunityMember(
      id: 'mem3',
      name: 'Samira Patel',
      role: 'Grounds & Mechanical',
      email: 'samira.patel@oakridge.org',
      phone: '555-0103',
      unitOrZone: 'Courtyard & Line A',
    ),
    const CommunityMember(
      id: 'mem4',
      name: 'Chris Morgan',
      role: 'Safety Inspector',
      email: 'chris.morgan@oakridge.org',
      phone: '555-0104',
      unitOrZone: 'East Wing',
    ),
  ];

  void _addMember(CommunityMember member) {
    setState(() => _communityMembers.add(member));
  }

  void _updateMember(CommunityMember updated) {
    setState(() {
      final idx = _communityMembers.indexWhere((m) => m.id == updated.id);
      if (idx != -1) _communityMembers[idx] = updated;
    });
  }

  void _removeMember(String id) {
    setState(() => _communityMembers.removeWhere((m) => m.id == id));
  }

  final List<String> _members = const [
    'Alex Rivera',
    'Jordan Lee',
    'Samira Patel',
    'Chris Morgan',
    'Taylor Chen',
  ];

  final List<Milestone> _milestones = [
    Milestone(
      id: 'm1',
      title: 'Q1 Preventive HVAC & Electrical Audit',
      targetDate: DateTime.now().add(const Duration(days: 10)),
      assignedTo: 'Alex Rivera',
      progress: 0.65,
    ),
    Milestone(
      id: 'm2',
      title: 'Community Garden & Grounds Refresh',
      targetDate: DateTime.now().add(const Duration(days: 25)),
      assignedTo: 'Samira Patel',
      progress: 0.30,
    ),
  ];

  void _addMilestone(Milestone milestone) {
    setState(() => _milestones.insert(0, milestone));
  }

  void _updateMilestoneProgress(String id, double progress) {
    setState(() {
      final idx = _milestones.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _milestones[idx] = _milestones[idx].copyWith(progress: progress);
      }
    });
  }

  void _assignTask(String taskId, String member) {
    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) {
        _tasks[idx] = _tasks[idx].copyWith(assignedTo: member);
        _recordEvent(
          _tasks[idx].title,
          'Assigned to $member',
          TimelineEventType.assigned,
        );
      }
    });
    _db.saveTasks(_tasks);
  }

  void _addCategory(String name) {
    setState(() {
      _categories.add(
        MaintenanceCategory(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          icon: Icons.category_outlined,
          color: const Color(0xFF2563EB),
        ),
      );
    });
  }

  void _renameCategory(String id, String newName) {
    setState(() {
      final idx = _categories.indexWhere((c) => c.id == id);
      if (idx != -1) {
        final old = _categories[idx];
        _categories[idx] = MaintenanceCategory(
          id: old.id,
          name: newName,
          icon: old.icon,
          color: old.color,
        );
      }
    });
  }

  void _deleteCategory(String id) {
    setState(() {
      _categories.removeWhere((c) => c.id == id);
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
      home: _isLoading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _currentUser == null
              ? AuthScreen(
              authService: _authService,
              onAuthenticated: (user) => setState(() => _currentUser = user),
            )
          : LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;
          final mainContent = IndexedStack(
            index: _selectedIndex,
            children: [
              if (_currentUser?.role == UserRole.member)
                MemberDashboardScreen(
                  memberName: _currentUser!.name,
                  tasks: _tasks,
                  onToggleStatus: _toggleStatus,
                )
              else
                SchedulerDashboardScreen(
                  tasks: _tasks,
                  onAddTask: _addTask,
                  onToggleStatus: _toggleStatus,
                ),
              TaskManagementScreen(
                tasks: _tasks,
                onAddTask: _addTask,
                onUpdateTask: _updateTask,
                onDeleteTask: _deleteTask,
              ),
              CategoriesScreen(
                categories: _categories,
                onAddCategory: _addCategory,
                onRenameCategory: _renameCategory,
                onDeleteCategory: _deleteCategory,
              ),
              TeamAssignmentScreen(
                tasks: _tasks,
                members: _members,
                onAssignTask: _assignTask,
              ),
              CalendarScreen(tasks: _tasks),
              MilestonesScreen(
                milestones: _milestones,
                members: _members,
                onAddMilestone: _addMilestone,
                onUpdateProgress: _updateMilestoneProgress,
              ),
              TimelineScreen(events: _timeline),
              MembersScreen(
                members: _communityMembers,
                tasks: _tasks,
                onAddMember: _addMember,
                onUpdateMember: _updateMember,
                onRemoveMember: _removeMember,
              ),
              MessagesScreen(
                messages: _messages,
                currentUserName: _currentUser!.name,
                onSendMessage: _sendMessage,
              ),
              ProgressTrackingScreen(
                tasks: _tasks,
                milestones: _milestones,
              ),
            ],
          );

          final sidebar = _CommunitySidebar(
            selectedIndex: _selectedIndex,
            onSelect: (i) => setState(() => _selectedIndex = i),
          );

          return Scaffold(
            appBar: isWide
                ? null
                : AppBar(
                    title: Text(
                      AppConfig.communityName,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
            drawer: isWide ? null : Drawer(child: sidebar),
            body: Row(
              children: [
                if (isWide) sidebar,
                if (isWide) const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      if (isWide)
                        _TopNavBar(
                          selectedIndex: _selectedIndex,
                          user: _currentUser!,
                          unreadCount:
                              _notifications.where((n) => !n.isRead).length,
                          onOpenNotifications: () =>
                              _showNotifications(context),
                          onLogout: _logout,
                        ),
                      Expanded(child: mainContent),
                      const _AppFooter(),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: isWide
                ? null
                : NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (i) =>
                        setState(() => _selectedIndex = i),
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
                        label: 'Team',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.event_note_outlined),
                        selectedIcon: Icon(Icons.event_note),
                        label: 'Calendar',
                      ),
                      NavigationDestination(
                        icon: Icon(Icons.flag_outlined),
                        selectedIcon: Icon(Icons.flag),
                        label: 'Milestones',
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _CommunitySidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _CommunitySidebar({
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Overdue Task Alert',
      body: 'Conveyor Belt Tension Calibration is past its deadline.',
      type: NotificationType.overdue,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Upcoming Deadline',
      body: 'HVAC Filter Replacement & Coil Inspection is due tomorrow.',
      type: NotificationType.deadline,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  void _markAllNotificationsRead() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => NotificationsSheet(
        notifications: _notifications,
        onMarkAllRead: _markAllNotificationsRead,
      ),
    );
  }

  final List<MaintenanceMessage> _messages = [
    MaintenanceMessage(
      id: 'msg1',
      senderName: 'Community Admin',
      senderRole: 'ADMIN',
      content: 'Please prioritize the Rooftop Unit #3 filter replacement before Friday.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
    MaintenanceMessage(
      id: 'msg2',
      senderName: 'Alex Rivera',
      senderRole: 'MEMBER',
      content: 'Filters are in stock. Starting inspection tomorrow morning.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
  ];

  void _sendMessage(String content) {
    final user = _currentUser;
    if (user == null) return;
    setState(() {
      _messages.add(
        MaintenanceMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderName: user.name,
          senderRole: user.role.name.toUpperCase(),
          content: content,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  final List<CommunityMember> _communityMembers = [
    const CommunityMember(
      id: 'mem1',
      name: 'Alex Rivera',
      role: 'HVAC Technician',
      email: 'alex.rivera@oakridge.org',
      phone: '555-0101',
      unitOrZone: 'North Wing',
    ),
    const CommunityMember(
      id: 'mem2',
      name: 'Jordan Lee',
      role: 'Electrical Lead',
      email: 'jordan.lee@oakridge.org',
      phone: '555-0102',
      unitOrZone: 'Power & Backup',
    ),
    const CommunityMember(
      id: 'mem3',
      name: 'Samira Patel',
      role: 'Grounds & Mechanical',
      email: 'samira.patel@oakridge.org',
      phone: '555-0103',
      unitOrZone: 'Courtyard & Line A',
    ),
    const CommunityMember(
      id: 'mem4',
      name: 'Chris Morgan',
      role: 'Safety Inspector',
      email: 'chris.morgan@oakridge.org',
      phone: '555-0104',
      unitOrZone: 'East Wing',
    ),
  ];

  void _addMember(CommunityMember member) {
    setState(() => _communityMembers.add(member));
  }

  void _updateMember(CommunityMember updated) {
    setState(() {
      final idx = _communityMembers.indexWhere((m) => m.id == updated.id);
      if (idx != -1) _communityMembers[idx] = updated;
    });
  }

  void _removeMember(String id) {
    setState(() => _communityMembers.removeWhere((m) => m.id == id));
  }

  final List<String> _members = const [
    'Alex Rivera',
    'Jordan Lee',
    'Samira Patel',
    'Chris Morgan',
    'Taylor Chen',
  ];

  final List<Milestone> _milestones = [
    Milestone(
      id: 'm1',
      title: 'Q1 Preventive HVAC & Electrical Audit',
      targetDate: DateTime.now().add(const Duration(days: 10)),
      assignedTo: 'Alex Rivera',
      progress: 0.65,
    ),
    Milestone(
      id: 'm2',
      title: 'Community Garden & Grounds Refresh',
      targetDate: DateTime.now().add(const Duration(days: 25)),
      assignedTo: 'Samira Patel',
      progress: 0.30,
    ),
  ];

  void _addMilestone(Milestone milestone) {
    setState(() => _milestones.insert(0, milestone));
  }

  void _updateMilestoneProgress(String id, double progress) {
    setState(() {
      final idx = _milestones.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _milestones[idx] = _milestones[idx].copyWith(progress: progress);
      }
    });
  }

  void _assignTask(String taskId, String member) {
    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) {
        _tasks[idx] = _tasks[idx].copyWith(assignedTo: member);
        _recordEvent(
          _tasks[idx].title,
          'Assigned to $member',
          TimelineEventType.assigned,
        );
      }
    });
    _db.saveTasks(_tasks);
  }

  void _addCategory(String name) {
    setState(() {
      _categories.add(
        MaintenanceCategory(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          icon: Icons.category_outlined,
          color: const Color(0xFF2563EB),
        ),
      );
    });
  }

  void _renameCategory(String id, String newName) {
    setState(() {
      final idx = _categories.indexWhere((c) => c.id == id);
      if (idx != -1) {
        final old = _categories[idx];
        _categories[idx] = MaintenanceCategory(
          id: old.id,
          name: newName,
          icon: old.icon,
          color: old.color,
        );
      }
    });
  }

  void _deleteCategory(String id) {
    setState(() {
      _categories.removeWhere((c) => c.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.dashboard_outlined, Icons.dashboard, 'Dashboard'),
      (Icons.calendar_month_outlined, Icons.calendar_month, 'Schedule'),
      (
        Icons.precision_manufacturing_outlined,
        Icons.precision_manufacturing,
        'Assets'
      ),
      (Icons.settings_outlined, Icons.settings, 'Team'),
      (Icons.event_note_outlined, Icons.event_note, 'Calendar'),
      (Icons.flag_outlined, Icons.flag, 'Milestones'),
      (Icons.timeline_outlined, Icons.timeline, 'Timeline'),
      (Icons.people_outline, Icons.people, 'Members'),
      (Icons.chat_bubble_outline, Icons.chat_bubble, 'Messages'),
      (Icons.analytics_outlined, Icons.analytics, 'Progress'),
    ];

    return Container(
      width: 240,
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.apartment_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConfig.communityName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Community Portal',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final (icon, activeIcon, label) = items[index];
                final selected = selectedIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: ListTile(
                    selected: selected,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    leading: Icon(selected ? activeIcon : icon),
                    title: Text(
                      label,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                    onTap: () => onSelect(index),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TopNavBar extends StatelessWidget {
  final int selectedIndex;
  final AppUser user;
  final int unreadCount;
  final VoidCallback onOpenNotifications;
  final VoidCallback onLogout;

  const _TopNavBar({
    required this.selectedIndex,
    required this.user,
    required this.unreadCount,
    required this.onOpenNotifications,
    required this.onLogout,
  });

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Overdue Task Alert',
      body: 'Conveyor Belt Tension Calibration is past its deadline.',
      type: NotificationType.overdue,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Upcoming Deadline',
      body: 'HVAC Filter Replacement & Coil Inspection is due tomorrow.',
      type: NotificationType.deadline,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  void _markAllNotificationsRead() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => NotificationsSheet(
        notifications: _notifications,
        onMarkAllRead: _markAllNotificationsRead,
      ),
    );
  }

  final List<MaintenanceMessage> _messages = [
    MaintenanceMessage(
      id: 'msg1',
      senderName: 'Community Admin',
      senderRole: 'ADMIN',
      content: 'Please prioritize the Rooftop Unit #3 filter replacement before Friday.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
    MaintenanceMessage(
      id: 'msg2',
      senderName: 'Alex Rivera',
      senderRole: 'MEMBER',
      content: 'Filters are in stock. Starting inspection tomorrow morning.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
  ];

  void _sendMessage(String content) {
    final user = _currentUser;
    if (user == null) return;
    setState(() {
      _messages.add(
        MaintenanceMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderName: user.name,
          senderRole: user.role.name.toUpperCase(),
          content: content,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  final List<CommunityMember> _communityMembers = [
    const CommunityMember(
      id: 'mem1',
      name: 'Alex Rivera',
      role: 'HVAC Technician',
      email: 'alex.rivera@oakridge.org',
      phone: '555-0101',
      unitOrZone: 'North Wing',
    ),
    const CommunityMember(
      id: 'mem2',
      name: 'Jordan Lee',
      role: 'Electrical Lead',
      email: 'jordan.lee@oakridge.org',
      phone: '555-0102',
      unitOrZone: 'Power & Backup',
    ),
    const CommunityMember(
      id: 'mem3',
      name: 'Samira Patel',
      role: 'Grounds & Mechanical',
      email: 'samira.patel@oakridge.org',
      phone: '555-0103',
      unitOrZone: 'Courtyard & Line A',
    ),
    const CommunityMember(
      id: 'mem4',
      name: 'Chris Morgan',
      role: 'Safety Inspector',
      email: 'chris.morgan@oakridge.org',
      phone: '555-0104',
      unitOrZone: 'East Wing',
    ),
  ];

  void _addMember(CommunityMember member) {
    setState(() => _communityMembers.add(member));
  }

  void _updateMember(CommunityMember updated) {
    setState(() {
      final idx = _communityMembers.indexWhere((m) => m.id == updated.id);
      if (idx != -1) _communityMembers[idx] = updated;
    });
  }

  void _removeMember(String id) {
    setState(() => _communityMembers.removeWhere((m) => m.id == id));
  }

  final List<String> _members = const [
    'Alex Rivera',
    'Jordan Lee',
    'Samira Patel',
    'Chris Morgan',
    'Taylor Chen',
  ];

  final List<Milestone> _milestones = [
    Milestone(
      id: 'm1',
      title: 'Q1 Preventive HVAC & Electrical Audit',
      targetDate: DateTime.now().add(const Duration(days: 10)),
      assignedTo: 'Alex Rivera',
      progress: 0.65,
    ),
    Milestone(
      id: 'm2',
      title: 'Community Garden & Grounds Refresh',
      targetDate: DateTime.now().add(const Duration(days: 25)),
      assignedTo: 'Samira Patel',
      progress: 0.30,
    ),
  ];

  void _addMilestone(Milestone milestone) {
    setState(() => _milestones.insert(0, milestone));
  }

  void _updateMilestoneProgress(String id, double progress) {
    setState(() {
      final idx = _milestones.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _milestones[idx] = _milestones[idx].copyWith(progress: progress);
      }
    });
  }

  void _assignTask(String taskId, String member) {
    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) {
        _tasks[idx] = _tasks[idx].copyWith(assignedTo: member);
        _recordEvent(
          _tasks[idx].title,
          'Assigned to $member',
          TimelineEventType.assigned,
        );
      }
    });
    _db.saveTasks(_tasks);
  }

  void _addCategory(String name) {
    setState(() {
      _categories.add(
        MaintenanceCategory(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          icon: Icons.category_outlined,
          color: const Color(0xFF2563EB),
        ),
      );
    });
  }

  void _renameCategory(String id, String newName) {
    setState(() {
      final idx = _categories.indexWhere((c) => c.id == id);
      if (idx != -1) {
        final old = _categories[idx];
        _categories[idx] = MaintenanceCategory(
          id: old.id,
          name: newName,
          icon: old.icon,
          color: old.color,
        );
      }
    });
  }

  void _deleteCategory(String id) {
    setState(() {
      _categories.removeWhere((c) => c.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    const titles = [
      'Dashboard',
      'Schedule',
      'Assets',
      'Team',
      'Calendar',
      'Milestones',
      'Timeline',
      'Members',
      'Messages',
      'Progress',
    ];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            titles[selectedIndex],
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Chip(
            label: Text(user.role.name.toUpperCase()),
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 8),
          Badge(
            isLabelVisible: unreadCount > 0,
            label: Text('$unreadCount'),
            child: IconButton(
              onPressed: onOpenNotifications,
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
            ),
          ),
          const SizedBox(width: 8),
          Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onLogout,
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
          ),
        ],
      ),
    );
  }
}

class _AppFooter extends StatelessWidget {
  const _AppFooter();

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Overdue Task Alert',
      body: 'Conveyor Belt Tension Calibration is past its deadline.',
      type: NotificationType.overdue,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Upcoming Deadline',
      body: 'HVAC Filter Replacement & Coil Inspection is due tomorrow.',
      type: NotificationType.deadline,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  void _markAllNotificationsRead() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => NotificationsSheet(
        notifications: _notifications,
        onMarkAllRead: _markAllNotificationsRead,
      ),
    );
  }

  final List<MaintenanceMessage> _messages = [
    MaintenanceMessage(
      id: 'msg1',
      senderName: 'Community Admin',
      senderRole: 'ADMIN',
      content: 'Please prioritize the Rooftop Unit #3 filter replacement before Friday.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
    MaintenanceMessage(
      id: 'msg2',
      senderName: 'Alex Rivera',
      senderRole: 'MEMBER',
      content: 'Filters are in stock. Starting inspection tomorrow morning.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
  ];

  void _sendMessage(String content) {
    final user = _currentUser;
    if (user == null) return;
    setState(() {
      _messages.add(
        MaintenanceMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderName: user.name,
          senderRole: user.role.name.toUpperCase(),
          content: content,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  final List<CommunityMember> _communityMembers = [
    const CommunityMember(
      id: 'mem1',
      name: 'Alex Rivera',
      role: 'HVAC Technician',
      email: 'alex.rivera@oakridge.org',
      phone: '555-0101',
      unitOrZone: 'North Wing',
    ),
    const CommunityMember(
      id: 'mem2',
      name: 'Jordan Lee',
      role: 'Electrical Lead',
      email: 'jordan.lee@oakridge.org',
      phone: '555-0102',
      unitOrZone: 'Power & Backup',
    ),
    const CommunityMember(
      id: 'mem3',
      name: 'Samira Patel',
      role: 'Grounds & Mechanical',
      email: 'samira.patel@oakridge.org',
      phone: '555-0103',
      unitOrZone: 'Courtyard & Line A',
    ),
    const CommunityMember(
      id: 'mem4',
      name: 'Chris Morgan',
      role: 'Safety Inspector',
      email: 'chris.morgan@oakridge.org',
      phone: '555-0104',
      unitOrZone: 'East Wing',
    ),
  ];

  void _addMember(CommunityMember member) {
    setState(() => _communityMembers.add(member));
  }

  void _updateMember(CommunityMember updated) {
    setState(() {
      final idx = _communityMembers.indexWhere((m) => m.id == updated.id);
      if (idx != -1) _communityMembers[idx] = updated;
    });
  }

  void _removeMember(String id) {
    setState(() => _communityMembers.removeWhere((m) => m.id == id));
  }

  final List<String> _members = const [
    'Alex Rivera',
    'Jordan Lee',
    'Samira Patel',
    'Chris Morgan',
    'Taylor Chen',
  ];

  final List<Milestone> _milestones = [
    Milestone(
      id: 'm1',
      title: 'Q1 Preventive HVAC & Electrical Audit',
      targetDate: DateTime.now().add(const Duration(days: 10)),
      assignedTo: 'Alex Rivera',
      progress: 0.65,
    ),
    Milestone(
      id: 'm2',
      title: 'Community Garden & Grounds Refresh',
      targetDate: DateTime.now().add(const Duration(days: 25)),
      assignedTo: 'Samira Patel',
      progress: 0.30,
    ),
  ];

  void _addMilestone(Milestone milestone) {
    setState(() => _milestones.insert(0, milestone));
  }

  void _updateMilestoneProgress(String id, double progress) {
    setState(() {
      final idx = _milestones.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _milestones[idx] = _milestones[idx].copyWith(progress: progress);
      }
    });
  }

  void _assignTask(String taskId, String member) {
    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) {
        _tasks[idx] = _tasks[idx].copyWith(assignedTo: member);
        _recordEvent(
          _tasks[idx].title,
          'Assigned to $member',
          TimelineEventType.assigned,
        );
      }
    });
    _db.saveTasks(_tasks);
  }

  void _addCategory(String name) {
    setState(() {
      _categories.add(
        MaintenanceCategory(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          icon: Icons.category_outlined,
          color: const Color(0xFF2563EB),
        ),
      );
    });
  }

  void _renameCategory(String id, String newName) {
    setState(() {
      final idx = _categories.indexWhere((c) => c.id == id);
      if (idx != -1) {
        final old = _categories[idx];
        _categories[idx] = MaintenanceCategory(
          id: old.id,
          name: newName,
          icon: old.icon,
          color: old.color,
        );
      }
    });
  }

  void _deleteCategory(String id) {
    setState(() {
      _categories.removeWhere((c) => c.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '© 2026 ${AppConfig.communityName} · Maintenance Scheduler',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            'v1.0.0',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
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

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Overdue Task Alert',
      body: 'Conveyor Belt Tension Calibration is past its deadline.',
      type: NotificationType.overdue,
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
    ),
    AppNotification(
      id: 'n2',
      title: 'Upcoming Deadline',
      body: 'HVAC Filter Replacement & Coil Inspection is due tomorrow.',
      type: NotificationType.deadline,
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  void _markAllNotificationsRead() {
    setState(() {
      for (var i = 0; i < _notifications.length; i++) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    });
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => NotificationsSheet(
        notifications: _notifications,
        onMarkAllRead: _markAllNotificationsRead,
      ),
    );
  }

  final List<MaintenanceMessage> _messages = [
    MaintenanceMessage(
      id: 'msg1',
      senderName: 'Community Admin',
      senderRole: 'ADMIN',
      content: 'Please prioritize the Rooftop Unit #3 filter replacement before Friday.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
    MaintenanceMessage(
      id: 'msg2',
      senderName: 'Alex Rivera',
      senderRole: 'MEMBER',
      content: 'Filters are in stock. Starting inspection tomorrow morning.',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      taskReference: 'HVAC Filter Replacement & Coil Inspection',
    ),
  ];

  void _sendMessage(String content) {
    final user = _currentUser;
    if (user == null) return;
    setState(() {
      _messages.add(
        MaintenanceMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderName: user.name,
          senderRole: user.role.name.toUpperCase(),
          content: content,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  final List<CommunityMember> _communityMembers = [
    const CommunityMember(
      id: 'mem1',
      name: 'Alex Rivera',
      role: 'HVAC Technician',
      email: 'alex.rivera@oakridge.org',
      phone: '555-0101',
      unitOrZone: 'North Wing',
    ),
    const CommunityMember(
      id: 'mem2',
      name: 'Jordan Lee',
      role: 'Electrical Lead',
      email: 'jordan.lee@oakridge.org',
      phone: '555-0102',
      unitOrZone: 'Power & Backup',
    ),
    const CommunityMember(
      id: 'mem3',
      name: 'Samira Patel',
      role: 'Grounds & Mechanical',
      email: 'samira.patel@oakridge.org',
      phone: '555-0103',
      unitOrZone: 'Courtyard & Line A',
    ),
    const CommunityMember(
      id: 'mem4',
      name: 'Chris Morgan',
      role: 'Safety Inspector',
      email: 'chris.morgan@oakridge.org',
      phone: '555-0104',
      unitOrZone: 'East Wing',
    ),
  ];

  void _addMember(CommunityMember member) {
    setState(() => _communityMembers.add(member));
  }

  void _updateMember(CommunityMember updated) {
    setState(() {
      final idx = _communityMembers.indexWhere((m) => m.id == updated.id);
      if (idx != -1) _communityMembers[idx] = updated;
    });
  }

  void _removeMember(String id) {
    setState(() => _communityMembers.removeWhere((m) => m.id == id));
  }

  final List<String> _members = const [
    'Alex Rivera',
    'Jordan Lee',
    'Samira Patel',
    'Chris Morgan',
    'Taylor Chen',
  ];

  final List<Milestone> _milestones = [
    Milestone(
      id: 'm1',
      title: 'Q1 Preventive HVAC & Electrical Audit',
      targetDate: DateTime.now().add(const Duration(days: 10)),
      assignedTo: 'Alex Rivera',
      progress: 0.65,
    ),
    Milestone(
      id: 'm2',
      title: 'Community Garden & Grounds Refresh',
      targetDate: DateTime.now().add(const Duration(days: 25)),
      assignedTo: 'Samira Patel',
      progress: 0.30,
    ),
  ];

  void _addMilestone(Milestone milestone) {
    setState(() => _milestones.insert(0, milestone));
  }

  void _updateMilestoneProgress(String id, double progress) {
    setState(() {
      final idx = _milestones.indexWhere((m) => m.id == id);
      if (idx != -1) {
        _milestones[idx] = _milestones[idx].copyWith(progress: progress);
      }
    });
  }

  void _assignTask(String taskId, String member) {
    setState(() {
      final idx = _tasks.indexWhere((t) => t.id == taskId);
      if (idx != -1) {
        _tasks[idx] = _tasks[idx].copyWith(assignedTo: member);
        _recordEvent(
          _tasks[idx].title,
          'Assigned to $member',
          TimelineEventType.assigned,
        );
      }
    });
    _db.saveTasks(_tasks);
  }

  void _addCategory(String name) {
    setState(() {
      _categories.add(
        MaintenanceCategory(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: name,
          icon: Icons.category_outlined,
          color: const Color(0xFF2563EB),
        ),
      );
    });
  }

  void _renameCategory(String id, String newName) {
    setState(() {
      final idx = _categories.indexWhere((c) => c.id == id);
      if (idx != -1) {
        final old = _categories[idx];
        _categories[idx] = MaintenanceCategory(
          id: old.id,
          name: newName,
          icon: old.icon,
          color: old.color,
        );
      }
    });
  }

  void _deleteCategory(String id) {
    setState(() {
      _categories.removeWhere((c) => c.id == id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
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
    );
  }
}
