# Maintena

**App Number:** 281  
**App Name:** Maintena  

## App Description
Maintena is a modern, responsive Maintenance Scheduler application built for local communities and facility teams. It provides an integrated portal for scheduling preventive and reactive maintenance, managing categories and project milestones, assigning responsibilities to community members, tracking progress, and communicating updates in real time.

## Technical Flows
1. **Authentication & RBAC Flow**: Users sign in or register via `AuthScreen` (`AuthService` with salted password hashing and `SharedPreferences` session persistence). Administrators access full management tabs, while Community Members see a personalized `MemberDashboardScreen`.
2. **Task Lifecycle & Persistence Flow**: Tasks (`MaintenanceTask`) are created/edited via `TaskCreationDialog`, persisted locally as JSON via `DatabaseService`, and transition through `Not Started` → `Pending` → `In Progress` → `Completed` / `Overdue`. Recurring tasks (`daily`, `weekly`, `monthly`, `yearly`) automatically generate their next occurrence upon completion.
3. **Scheduling, Milestones & Timeline Flow**: `CalendarScreen` renders Daily, Weekly, and Monthly views; `MilestonesScreen` tracks project targets and progress sliders; `TimelineScreen` automatically logs task creation, assignments, progress updates, and completions.
4. **Communication & Notifications Flow**: `MessagesScreen` enables in-app messaging between administrators and members, while `NotificationsSheet` surfaces unread assignment, deadline, overdue, and completion alerts.

## End Users
- **Community Administrators / Facility Managers**: Oversee dashboards, create and assign maintenance tasks, manage categories and community members, and track milestones and analytics.
- **Community Members / Technicians**: View personalized assigned tasks, upcoming deadlines, and responsibilities, update task completion status, and exchange maintenance updates.
