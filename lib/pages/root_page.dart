import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import 'dashboard_page.dart';
import 'repairs_page.dart';
import 'customers_page.dart';
import 'employees_page.dart';
import 'notifications_page.dart';
import 'settings_page.dart';
import 'attend_leaves_page.dart';
import 'audit_logs_page.dart';
import 'subscription_plan_page.dart';
import 'subscription_history_page.dart';
import 'database_backup_page.dart';

const double kMobileBreakpoint = 800;
const double kDrawerWidth = 240.0;

class RootPage extends StatefulWidget {
  const RootPage({super.key});
  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> with SingleTickerProviderStateMixin {
  int _selectedIndex = 9; // Set Subscription Plan (9) as default selected to match the screenshot!
  bool _drawerOpen = false;
  late final AnimationController _drawerCtrl;

  static const _pageTitles = [
    'Dashboard',
    'Repairs',
    'Customers',
    'Employees',
    'Attend & Leaves',
    'Notifications',
    'Employee Report',
    'Financial Report',
    'Audit Logs',
    'Subscription Plan',
    'Subscription History',
    'Database Backup',
    'Settings',
  ];

  @override
  void initState() {
    super.initState();
    _drawerCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 280));
  }

  @override
  void dispose() {
    _drawerCtrl.dispose();
    super.dispose();
  }

  void _openDrawer() {
    setState(() => _drawerOpen = true);
    _drawerCtrl.forward();
  }

  void _closeDrawer() {
    _drawerCtrl.reverse().then((_) { if (mounted) setState(() => _drawerOpen = false); });
  }

  void _navigate(int index) {
    setState(() => _selectedIndex = index);
    if (_drawerOpen) _closeDrawer();
  }

  List<Widget> _pages() => [
    const DashboardPage(),
    const RepairsPage(),
    const CustomersPage(),
    const EmployeesPage(),
    const AttendLeavesPage(),
    const NotificationsPage(count: 2), // Matches screen's count badge
    const EmployeeReportsPage(),
    const FinancialReportsPage(),
    const AuditLogsPage(),
    const SubscriptionPlanPage(),
    const SubscriptionHistoryPage(),
    const DatabaseBackupPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, constraints) {
      final isMobile = constraints.maxWidth < kMobileBreakpoint;
      if (!isMobile && _drawerOpen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _drawerCtrl.reverse();
          if (mounted) setState(() => _drawerOpen = false);
        });
      }
      return isMobile ? _buildMobile() : _buildDesktop();
    });
  }

  Widget _buildDesktop() {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(children: [
        _DesktopSidebar(selected: _selectedIndex, onTap: (i) => setState(() => _selectedIndex = i)),
        VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
        Expanded(child: IndexedStack(index: _selectedIndex, children: _pages())),
      ]),
    );
  }

  Widget _buildMobile() {
    final slideAnim = CurvedAnimation(parent: _drawerCtrl, curve: Curves.easeOutCubic);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        // Main content
        Column(children: [
          _MobileTopBar(
            title: _pageTitles[_selectedIndex],
            isOpen: _drawerOpen,
            onMenuTap: _drawerOpen ? _closeDrawer : _openDrawer,
          ),
          Expanded(child: IndexedStack(index: _selectedIndex, children: _pages())),
        ]),
        // Backdrop
        if (_drawerOpen)
          AnimatedBuilder(
            animation: _drawerCtrl,
            builder: (_, __) => GestureDetector(
              onTap: _closeDrawer,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: _drawerCtrl.value * 4, sigmaY: _drawerCtrl.value * 4),
                child: Container(color: Colors.black.withOpacity(0.55 * _drawerCtrl.value)),
              ),
            ),
          ),
        // Slide drawer
        if (_drawerOpen)
          AnimatedBuilder(
            animation: slideAnim,
            builder: (_, child) => Transform.translate(
              offset: Offset(-kDrawerWidth * (1 - slideAnim.value), 0),
              child: child,
            ),
            child: _MobileDrawer(selected: _selectedIndex, onNavigate: _navigate, onClose: _closeDrawer),
          ),
      ]),
    );
  }
}

// ─── Desktop Sidebar ──────────────────────────────────────────────────────────
class _DesktopSidebar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onTap;
  const _DesktopSidebar({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: AppColors.sidebarBg,
      child: Column(children: [
        _SidebarLogo(),
        const SizedBox(height: 6),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionLabel('MAIN'),
                _SideNavItem(icon: LucideIcons.pieChart,         label: 'Dashboard',            index: 0, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.wrench,           label: 'Repairs',              index: 1, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.users,            label: 'Customers',            index: 2, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.user,             label: 'Employees',            index: 3, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.calendarCheck,    label: 'Attend & Leaves',      index: 4, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.bell,             label: 'Notifications',        index: 5, selected: selected, onTap: onTap, badge: 2),
                _SectionLabel('REPORTS'),
                _SideNavItem(icon: LucideIcons.barChart2,        label: 'Employee Report',      index: 6, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.fileText,         label: 'Financial Report',     index: 7, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.history,          label: 'Audit Logs',           index: 8, selected: selected, onTap: onTap),
                _SectionLabel('SYSTEM'),
                _SideNavItem(icon: LucideIcons.creditCard,       label: 'Subscription Plan',    index: 9, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.history,          label: 'Subscription History', index: 10, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.database,         label: 'Database Backup',      index: 11, selected: selected, onTap: onTap),
                _SideNavItem(icon: LucideIcons.settings,         label: 'Settings',             index: 12, selected: selected, onTap: onTap),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.border),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: _LogoutBtn()),
        _SidebarFooter(),
      ]),
    );
  }
}

// ─── Mobile Top Bar ───────────────────────────────────────────────────────────
class _MobileTopBar extends StatelessWidget {
  final String title;
  final bool isOpen;
  final VoidCallback onMenuTap;
  const _MobileTopBar({required this.title, required this.isOpen, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(12, top + 8, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(children: [
        // Animated hamburger button
        GestureDetector(
          onTap: onMenuTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: isOpen ? AppColors.primary.withOpacity(0.18) : AppColors.cardBackground,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isOpen ? AppColors.primary.withOpacity(0.5) : AppColors.border),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => RotationTransition(turns: anim, child: FadeTransition(opacity: anim, child: child)),
              child: Icon(
                isOpen ? LucideIcons.x : LucideIcons.menu,
                key: ValueKey(isOpen),
                size: 18,
                color: isOpen ? AppColors.primaryLight : AppColors.textSecondary,
              ),
            ),
          ),
        ),
        const Spacer(),
        // Mini logo
        Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Color(0xFF111111), shape: BoxShape.circle),
            child: const Icon(LucideIcons.zap, color: Colors.white, size: 10),
          ),
          const SizedBox(width: 5),
          Text('SHOP NAME', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700, fontSize: 12)),
        ]),
      ]),
    );
  }
}

// ─── Mobile Drawer ────────────────────────────────────────────────────────────
class _MobileDrawer extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onNavigate;
  final VoidCallback onClose;
  const _MobileDrawer({required this.selected, required this.onNavigate, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: kDrawerWidth,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(color: Color(0xFF111111), shape: BoxShape.circle),
                child: const Icon(LucideIcons.zap, color: Colors.white, size: 12),
              ),
              const SizedBox(width: 8),
              Text('SHOP NAME', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
              const Spacer(),
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 30, height: 30,
                  decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
                  child: Icon(LucideIcons.x, size: 15, color: AppColors.textSecondary),
                ),
              ),
            ]),
          ),
        ),
        Divider(height: 1, color: AppColors.border),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                _SectionLabel('MAIN'),
                _SideNavItem(icon: LucideIcons.pieChart,         label: 'Dashboard',          index: 0, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.wrench,           label: 'Repairs',            index: 1, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.users,           label: 'Customers',          index: 2, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.user,            label: 'Employees',          index: 3, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.calendarCheck,    label: 'Attend & Leaves',    index: 4, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.bell,            label: 'Notifications',      index: 5, selected: selected, onTap: onNavigate, badge: 2),
                _SectionLabel('REPORTS'),
                _SideNavItem(icon: LucideIcons.barChart2,        label: 'Employee Report',    index: 6, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.fileText,        label: 'Financial Report',   index: 7, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.history,          label: 'Audit Logs',         index: 8, selected: selected, onTap: onNavigate),
                _SectionLabel('SYSTEM'),
                _SideNavItem(icon: LucideIcons.creditCard,       label: 'Subscription Plan',  index: 9, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.history,          label: 'Subscription History', index: 10, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.database,         label: 'Database Backup',    index: 11, selected: selected, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.settings,        label: 'Settings',           index: 12, selected: selected, onTap: onNavigate),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.border),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: _LogoutBtn()),
        _SidebarFooter(),
      ]),
    );
  }
}

// ─── Shared sidebar widgets ────────────────────────────────────────────────────
class _SidebarLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: const BoxDecoration(color: Color(0xFF111111), shape: BoxShape.circle),
          child: const Icon(LucideIcons.zap, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          'SHOP NAME',
          style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              letterSpacing: 0.5),
        ),
      ]),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 18, top: 10, bottom: 4),
    child: Text(label, style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
  );
}

class _SidebarFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
    child: Text('Developed by CloudRegex Infotech Pvt Ltd', style: TextStyle(color: AppColors.textMuted, fontSize: 9.5), textAlign: TextAlign.center),
  );
}

class _SideNavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final int index;
  final int selected;
  final ValueChanged<int> onTap;
  final int? badge;
  const _SideNavItem({required this.icon, required this.label, required this.index, required this.selected, required this.onTap, this.badge});
  @override
  State<_SideNavItem> createState() => _SideNavItemState();
}

class _SideNavItemState extends State<_SideNavItem> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final isSelected = widget.selected == widget.index;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => widget.onTap(widget.index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withOpacity(0.12) : (_hovered ? AppColors.cardBackground : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppColors.primary.withOpacity(0.3) : Colors.transparent),
          ),
          child: Row(children: [
            Icon(widget.icon, size: 15, color: isSelected ? AppColors.primaryLight : AppColors.textSecondary),
            const SizedBox(width: 10),
            Expanded(child: Text(widget.label, style: TextStyle(color: isSelected ? AppColors.textPrimary : AppColors.textSecondary, fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400))),
            if (widget.badge != null && widget.badge! > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(10)),
                child: Text('${widget.badge}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
          ]),
        ),
      ),
    );
  }
}

class _LogoutBtn extends StatefulWidget {
  @override
  State<_LogoutBtn> createState() => _LogoutBtnState();
}
class _LogoutBtnState extends State<_LogoutBtn> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hov = true),
      onExit: (_) => setState(() => _hov = false),
      child: GestureDetector(
        onTap: () => showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.cardBackground,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.border)),
            title: Text('Logout', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
            content: Text('Are you sure you want to logout?', style: TextStyle(color: AppColors.textSecondary)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await ApiService.logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
                child: const Text('Logout'),
              ),
            ],
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: _hov ? AppColors.red.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _hov ? AppColors.red.withOpacity(0.4) : Colors.transparent),
          ),
          child: Row(children: [
            Icon(LucideIcons.logOut, size: 15, color: AppColors.red),
            const SizedBox(width: 10),
            Text('Logout', style: TextStyle(color: AppColors.red, fontSize: 13, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

// ─── Interactive Reports Pages ────────────────────────────────────────────────

class EmployeeReportsPage extends StatefulWidget {
  const EmployeeReportsPage({super.key});

  @override
  State<EmployeeReportsPage> createState() => _EmployeeReportsPageState();
}

class _EmployeeReportsPageState extends State<EmployeeReportsPage> {
  final List<String> _months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  final List<String> _years = [
    '2024', '2025', '2026', '2027', '2028', '2029', '2030'
  ];

  late String _tempMonth;
  late String _tempYear;
  late String _appliedMonth;
  late String _appliedYear;

  final List<_ReportEmployee> _employees = [
    _ReportEmployee(name: 'Amit', email: 'rksalesbmt@gmail.com'),
    _ReportEmployee(name: 'ASHWINI MADAM', email: 'rksales1577@gmail.com'),
    _ReportEmployee(name: 'AMAN', email: 'rksales8315@gmail.com'),
    _ReportEmployee(name: 'PRAVIN', email: 'rksales.93@gmail.com'),
    _ReportEmployee(name: 'Suhas Pandhare', email: 'pune.suhas@gmail.com'),
    _ReportEmployee(name: 'Test Employee', email: 'testemployee@gmail.com'),
  ];

  @override
  void initState() {
    super.initState();
    _tempMonth = 'June';
    _tempYear = '2026';
    _appliedMonth = 'June';
    _appliedYear = '2026';
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.border),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  int _getCompletions(String employeeName, String selectedMonth, String selectedYear) {
    int count = 0;
    for (var repair in AppData.allRepairs) {
      if (repair.assignedTo == employeeName && 
          (repair.status == RepairStatus.completed || repair.status == RepairStatus.dispatched)) {
        final parts = repair.deliveryDate.split(' ');
        if (parts.length >= 3) {
          final monthStr = parts[1].toLowerCase();
          final yearStr = parts[2];
          if (monthStr.startsWith(selectedMonth.toLowerCase().substring(0, 3)) && yearStr == selectedYear) {
            count++;
          }
        }
      }
    }
    return count;
  }

  int _getDailyCompletions(int day, String selectedMonth, String selectedYear) {
    int count = 0;
    for (var repair in AppData.allRepairs) {
      if (repair.status == RepairStatus.completed || repair.status == RepairStatus.dispatched) {
        final parts = repair.deliveryDate.split(' ');
        if (parts.length >= 3) {
          final dayStr = parts[0];
          final monthStr = parts[1].toLowerCase();
          final yearStr = parts[2];
          if (int.tryParse(dayStr) == day &&
              monthStr.startsWith(selectedMonth.toLowerCase().substring(0, 3)) &&
              yearStr == selectedYear) {
            count++;
          }
        }
      }
    }
    return count;
  }

  int _getDaysInMonth(String monthName, String yearStr) {
    final year = int.tryParse(yearStr) ?? 2026;
    switch (monthName.toLowerCase()) {
      case 'january': return 31;
      case 'february':
        if ((year % 4 == 0 && year % 100 != 0) || (year % 400 == 0)) {
          return 29;
        }
        return 28;
      case 'march': return 31;
      case 'april': return 30;
      case 'may': return 31;
      case 'june': return 30;
      case 'july': return 31;
      case 'august': return 31;
      case 'september': return 30;
      case 'october': return 31;
      case 'november': return 30;
      case 'december': return 31;
      default: return 30;
    }
  }

  List<FlSpot> _getChartSpots(String month, String year) {
    final days = _getDaysInMonth(month, year);
    return List.generate(days, (index) {
      final day = index + 1;
      final count = _getDailyCompletions(day, month, year);
      return FlSpot(day.toDouble(), count.toDouble());
    });
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    required double width,
  }) {
    return Container(
      height: 38,
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          dropdownColor: AppColors.cardBackground,
          icon: const SizedBox.shrink(),
          style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
          alignment: Alignment.center,
          items: items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(item.toString()),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _appliedMonth = _tempMonth;
          _appliedYear = _tempYear;
        });
        _snack('Filter applied for $_appliedMonth $_appliedYear');
      },
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.isDark ? AppColors.primary : const Color(0xFF1E1A15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.filter, size: 13, color: Colors.white),
            const SizedBox(width: 6),
            Text('Filter', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int maxDaily = 0;
    final daysInMonth = _getDaysInMonth(_appliedMonth, _appliedYear);
    for (int d = 1; d <= daysInMonth; d++) {
      int count = _getDailyCompletions(d, _appliedMonth, _appliedYear);
      if (count > maxDaily) {
        maxDaily = count;
      }
    }
    double maxY = 1.0;
    double interval = 0.1;
    if (maxDaily > 0) {
      maxY = maxDaily.toDouble();
      interval = 1.0;
    }

    final List<_ReportEmployee> sortedEmployees = List.from(_employees);
    final Map<String, int> completionsMap = {};
    for (var emp in sortedEmployees) {
      completionsMap[emp.name] = _getCompletions(emp.name, _appliedMonth, _appliedYear);
    }
    sortedEmployees.sort((a, b) {
      final compA = completionsMap[a.name] ?? 0;
      final compB = completionsMap[b.name] ?? 0;
      if (compB != compA) {
        return compB.compareTo(compA);
      }
      return a.name.compareTo(b.name);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 750;
            final paddingVal = isMobile ? 12.0 : 22.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(paddingVal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  isMobile
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Top Performing Employees',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'See who closed the highest number of repairs in the selected period.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _buildDropdown<String>(
                                  value: _tempMonth,
                                  items: _months,
                                  onChanged: (val) {
                                    if (val != null) setState(() => _tempMonth = val);
                                  },
                                  width: 100,
                                ),
                                _buildDropdown<String>(
                                  value: _tempYear,
                                  items: _years,
                                  onChanged: (val) {
                                    if (val != null) setState(() => _tempYear = val);
                                  },
                                  width: 80,
                                ),
                                _buildFilterButton(),
                              ],
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Top Performing Employees',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'See who closed the highest number of repairs in the selected period.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Row(
                              children: [
                                _buildDropdown<String>(
                                  value: _tempMonth,
                                  items: _months,
                                  onChanged: (val) {
                                    if (val != null) setState(() => _tempMonth = val);
                                  },
                                  width: 100,
                                ),
                                const SizedBox(width: 8),
                                _buildDropdown<String>(
                                  value: _tempYear,
                                  items: _years,
                                  onChanged: (val) {
                                    if (val != null) setState(() => _tempYear = val);
                                  },
                                  width: 80,
                                ),
                                const SizedBox(width: 8),
                                _buildFilterButton(),
                              ],
                            ),
                          ],
                        ),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.trendingUp, color: const Color(0xFF10B981), size: 16),
                            const SizedBox(width: 8),
                            Text(
                              'Monthly Completion Trend',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 260,
                          child: LineChart(
                            LineChartData(
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: true,
                                drawHorizontalLine: true,
                                getDrawingHorizontalLine: (_) => FlLine(color: AppColors.border.withOpacity(0.3), strokeWidth: 1),
                                getDrawingVerticalLine: (_) => FlLine(color: AppColors.border.withOpacity(0.3), strokeWidth: 1),
                              ),
                              titlesData: FlTitlesData(
                                show: true,
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: 1,
                                    reservedSize: 24,
                                    getTitlesWidget: (v, _) {
                                      final day = v.toInt();
                                      if (day >= 1 && day <= daysInMonth) {
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 6.0),
                                          child: Text(
                                            '$day',
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    interval: interval,
                                    reservedSize: 32,
                                    getTitlesWidget: (v, _) {
                                      if (interval < 1.0) {
                                        return Text(v.toStringAsFixed(1), style: TextStyle(color: AppColors.textSecondary, fontSize: 10));
                                      } else {
                                        return Text(v.toInt().toString(), style: TextStyle(color: AppColors.textSecondary, fontSize: 10));
                                      }
                                    },
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(
                                show: true,
                                border: Border(
                                  bottom: BorderSide(color: AppColors.border, width: 1),
                                  left: BorderSide(color: AppColors.border, width: 1),
                                ),
                              ),
                              minX: 1,
                              maxX: daysInMonth.toDouble(),
                              minY: 0,
                              maxY: maxY,
                              lineBarsData: [
                                LineChartBarData(
                                  spots: _getChartSpots(_appliedMonth, _appliedYear),
                                  isCurved: false,
                                  color: const Color(0xFF10B981),
                                  barWidth: 2,
                                  isStrokeCapRound: true,
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                                      radius: 3,
                                      color: const Color(0xFF10B981),
                                      strokeWidth: 0,
                                    ),
                                  ),
                                  belowBarData: BarAreaData(
                                    show: true,
                                    color: const Color(0xFF10B981).withOpacity(0.05),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  ...List.generate(sortedEmployees.length, (index) {
                    final emp = sortedEmployees[index];
                    final completions = completionsMap[emp.name] ?? 0;
                    return _EmployeeRowItem(
                      rank: index + 1,
                      name: emp.name,
                      email: emp.email,
                      completions: completions,
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReportEmployee {
  final String name;
  final String email;
  _ReportEmployee({required this.name, required this.email});
}

class _EmployeeRowItem extends StatefulWidget {
  final int rank;
  final String name;
  final String email;
  final int completions;

  const _EmployeeRowItem({
    required this.rank,
    required this.name,
    required this.email,
    required this.completions,
  });

  @override
  State<_EmployeeRowItem> createState() => _EmployeeRowItemState();
}

class _EmployeeRowItemState extends State<_EmployeeRowItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _isHovered ? AppColors.cardBackgroundHover : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _isHovered ? AppColors.primary.withOpacity(0.5) : AppColors.border,
            width: 1,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFF00897B),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${widget.rank}',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.email,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${widget.completions}',
                  style: const TextStyle(color: Color(0xFF00897B), fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'completed',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FinancialReportsPage extends StatefulWidget {
  const FinancialReportsPage({super.key});

  @override
  State<FinancialReportsPage> createState() => _FinancialReportsPageState();
}

class _FinancialReportsPageState extends State<FinancialReportsPage> {
  DateTime? _startDate;
  DateTime? _endDate;

  final List<Map<String, dynamic>> _reports = [
    {
      'id': '1',
      'repairCode': '#1268',
      'repairName': 'Laptop Repair',
      'customer': 'Sanket Jadhav',
      'partsCount': 1,
      'purchase': 5000.0,
      'sold': 6000.0,
      'margin': 1000.0,
    }
  ];

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: AppColors.border),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String _formatMoney(double val) {
    final parts = val.toStringAsFixed(2).split('.');
    final integerPart = parts[0];
    final decimalPart = parts[1];
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final formattedInt = integerPart.replaceAllMapped(reg, (Match m) => '${m[1]},');
    return '$formattedInt.$decimalPart';
  }

  @override
  Widget build(BuildContext context) {
    final totalPurchase = _reports.fold<double>(0, (sum, item) => sum + (item['purchase'] as double));
    final totalSold = _reports.fold<double>(0, (sum, item) => sum + (item['sold'] as double));
    final totalMargin = totalSold - totalPurchase;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 750;
            final horizontalPadding = isMobile ? 12.0 : 22.0;

            return SingleChildScrollView(
              padding: EdgeInsets.all(horizontalPadding),
              child: Container(
                padding: EdgeInsets.all(isMobile ? 14.0 : 20.0),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header section
                    isMobile
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Financial Reports',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Track parts purchased vs sold per repair, and view combined margins.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _buildDatePickerField(context, 'mm/dd/yyyy', _startDate, (d) => setState(() => _startDate = d)),
                                  _buildDatePickerField(context, 'mm/dd/yyyy', _endDate, (d) => setState(() => _endDate = d)),
                                  _buildFilterButton(),
                                ],
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Financial Reports',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Track parts purchased vs sold per repair, and view combined margins.',
                                      style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Row(
                                children: [
                                  _buildDatePickerField(context, 'mm/dd/yyyy', _startDate, (d) => setState(() => _startDate = d)),
                                  const SizedBox(width: 8),
                                  _buildDatePickerField(context, 'mm/dd/yyyy', _endDate, (d) => setState(() => _endDate = d)),
                                  const SizedBox(width: 8),
                                  _buildFilterButton(),
                                ],
                              ),
                            ],
                          ),
                    const SizedBox(height: 20),

                    // Summary cards
                    LayoutBuilder(
                      builder: (context, cardConstraints) {
                        final isCardMobile = cardConstraints.maxWidth < 600;
                        final labelSize = isCardMobile ? 9.0 : 11.0;
                        final valueSize = isCardMobile ? 13.0 : 18.0;
                        final vertPadding = isCardMobile ? 8.0 : 12.0;
                        final horizPadding = isCardMobile ? 6.0 : 16.0;

                        return Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: isCardMobile ? 60 : 75,
                                child: _reportStatCard(
                                  'Total Purchase',
                                  '₹${_formatMoney(totalPurchase)}',
                                  AppColors.textPrimary,
                                  labelSize: labelSize,
                                  valueSize: valueSize,
                                  verticalPadding: vertPadding,
                                  horizontalPadding: horizPadding,
                                ),
                              ),
                            ),
                            SizedBox(width: isCardMobile ? 6 : 12),
                            Expanded(
                              child: SizedBox(
                                height: isCardMobile ? 60 : 75,
                                child: _reportStatCard(
                                  'Total Sold',
                                  '₹${_formatMoney(totalSold)}',
                                  AppColors.textPrimary,
                                  labelSize: labelSize,
                                  valueSize: valueSize,
                                  verticalPadding: vertPadding,
                                  horizontalPadding: horizPadding,
                                ),
                              ),
                            ),
                            SizedBox(width: isCardMobile ? 6 : 12),
                            Expanded(
                              child: SizedBox(
                                height: isCardMobile ? 60 : 75,
                                child: _reportStatCard(
                                  'Total Margin',
                                  '₹${_formatMoney(totalMargin)}',
                                  const Color(0xFF10B981), // positive green color
                                  labelSize: labelSize,
                                  valueSize: valueSize,
                                  verticalPadding: vertPadding,
                                  horizontalPadding: horizPadding,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    // Table section
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: _buildCustomTable(isMobile),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCustomTable(bool isMobile) {
    // Column definitions: (label, flex value)
    final cols = [
      ('#', 1),
      ('Repair', 3),
      ('Customer', 3),
      ('Parts', 1),
      ('Total Purchase', 2),
      ('Total Sold', 2),
      ('Total Margin', 2),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final minWidth = isMobile ? 800.0 : constraints.maxWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: minWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.isDark ? const Color(0xFF1E293B) : const Color(0xFFFAF8F5),
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: cols.map((col) {
                      return Expanded(
                        flex: col.$2,
                        child: Text(
                          col.$1,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                // Data rows
                ..._reports.map((item) {
                  final marginVal = (item['sold'] as double) - (item['purchase'] as double);
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.borderLight)),
                    ),
                    child: Row(
                      children: [
                        // #
                        Expanded(
                          flex: 1,
                          child: Text(item['id'].toString(), style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ),
                        // Repair (blue link text)
                        Expanded(
                          flex: 3,
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: GestureDetector(
                              onTap: () => _snack('Opening ${item['repairCode']} details...'),
                              child: Text(
                                '${item['repairCode']} - ${item['repairName']}',
                                style: const TextStyle(
                                  color: Color(0xFF3B82F6), // Link blue color
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Customer
                        Expanded(
                          flex: 3,
                          child: Text(item['customer'].toString(), style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                        ),
                        // Parts
                        Expanded(
                          flex: 1,
                          child: Text(item['partsCount'].toString(), style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                        ),
                        // Total Purchase
                        Expanded(
                          flex: 2,
                          child: Text('₹${_formatMoney(item['purchase'] as double)}', style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                        ),
                        // Total Sold
                        Expanded(
                          flex: 2,
                          child: Text('₹${_formatMoney(item['sold'] as double)}', style: TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                        ),
                        // Total Margin (positive green color)
                        Expanded(
                          flex: 2,
                          child: Text(
                            '₹${_formatMoney(marginVal)}',
                            style: const TextStyle(
                              color: Color(0xFF10B981), // positive green color
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _reportStatCard(
    String label,
    String value,
    Color valueColor, {
    double labelSize = 11,
    double valueSize = 18,
    double verticalPadding = 12,
    double horizontalPadding = 16,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: labelSize,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: valueSize,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerField(BuildContext context, String hint, DateTime? date, Function(DateTime) onSelected) {
    final displayStr = date == null ? hint : '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) {
          onSelected(picked);
        }
      },
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayStr,
              style: TextStyle(
                color: date == null ? AppColors.textSecondary : AppColors.textPrimary,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 8),
            Icon(LucideIcons.calendar, size: 13, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    return GestureDetector(
      onTap: () {
        _snack('Applying filter...');
      },
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF4A3B32), // Dark brown color
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.filter, size: 13, color: Colors.white),
            const SizedBox(width: 6),
            Text('Filter', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
