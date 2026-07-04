import 'package:go_router/go_router.dart';
import '../widgets/app_shell.dart';
import '../pages/dashboard_page.dart';
import '../pages/repairs_page.dart';
import '../pages/customers_page.dart';
import '../pages/employees_page.dart';
import '../pages/notifications_page.dart';
import '../pages/settings_page.dart';
import '../pages/root_page.dart'; // EmployeeReportsPage & FinancialReportsPage
import '../pages/attend_leaves_page.dart';
import '../pages/audit_logs_page.dart';
import '../pages/subscription_plan_page.dart';
import '../pages/subscription_history_page.dart';
import '../pages/database_backup_page.dart';
import '../pages/auth_page.dart';
import '../services/api_service.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final loggedIn = ApiService.isAuthenticated;
    final loggingIn = state.uri.path == '/login';
    
    // Redirect to login if not authenticated
    if (!loggedIn && !loggingIn) return '/login';
    
    // Redirect to home if authenticated and trying to access login
    if (loggedIn && loggingIn) return '/';
    
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const AuthPage(),
    ),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/',                      builder: (context, state) => const DashboardPage()),
        GoRoute(path: '/repairs',               builder: (context, state) => const RepairsPage()),
        GoRoute(path: '/customers',             builder: (context, state) => const CustomersPage()),
        GoRoute(path: '/employees',             builder: (context, state) => const EmployeesPage()),
        GoRoute(path: '/notifications',         builder: (context, state) => const NotificationsPage(count: 2)),
        GoRoute(path: '/settings',              builder: (context, state) => const SettingsPage()),
        GoRoute(path: '/employee-reports',      builder: (context, state) => const EmployeeReportsPage()),
        GoRoute(path: '/financial-reports',     builder: (context, state) => const FinancialReportsPage()),
        GoRoute(path: '/attend-leaves',         builder: (context, state) => const AttendLeavesPage()),
        GoRoute(path: '/audit-logs',            builder: (context, state) => const AuditLogsPage()),
        GoRoute(path: '/subscription-plan',     builder: (context, state) => const SubscriptionPlanPage()),
        GoRoute(path: '/subscription-history',  builder: (context, state) => const SubscriptionHistoryPage()),
        GoRoute(path: '/database-backup',       builder: (context, state) => const DatabaseBackupPage()),
      ],
    ),
  ],
);
