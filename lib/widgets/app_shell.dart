import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import '../services/api_service.dart';

const double kMobileBreakpoint = 800;
const double kSidebarWidth = 240.0;

class AppShell extends StatefulWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with SingleTickerProviderStateMixin {
  bool _drawerOpen = false;
  late final AnimationController _drawerCtrl;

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
    _drawerCtrl.reverse().then((_) {
      if (mounted) setState(() => _drawerOpen = false);
    });
  }

  String _pageTitle(String path) {
    switch (path) {
      case '/': return 'Dashboard';
      case '/repairs': return 'Repairs';
      case '/customers': return 'Customers';
      case '/employees': return 'Employees';
      case '/attend-leaves': return 'Attend & Leaves';
      case '/notifications': return 'Notifications';
      case '/employee-reports': return 'Employee Report';
      case '/financial-reports': return 'Financial Report';
      case '/audit-logs': return 'Audit Logs';
      case '/subscription-plan': return 'Subscription Plan';
      case '/subscription-history': return 'Subscription History';
      case '/database-backup': return 'Database Backup';
      case '/settings': return 'Settings';
      default: return 'Dashboard';
    }
  }

  Widget _buildOfflineBanner() {
    return ValueListenableBuilder<bool>(
      valueListenable: ApiService.isOnline,
      builder: (context, online, _) {
        if (online) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          color: AppColors.red.withOpacity(0.9),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.alertTriangle, color: Colors.white, size: 14),
              const SizedBox(width: 8),
              const Text(
                'Running in Offline Mode (Server on http://localhost:3000 is not reachable)',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeNotifier,
      builder: (context, currentMode, _) {
        return LayoutBuilder(builder: (ctx, constraints) {
          final isMobile = constraints.maxWidth < kMobileBreakpoint;
          if (!isMobile && _drawerOpen) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _drawerCtrl.reverse();
              if (mounted) setState(() => _drawerOpen = false);
            });
          }
          return isMobile ? _buildMobile(context, path, currentMode) : _buildDesktop(path, currentMode);
        });
      },
    );
  }

  Widget _buildDesktop(String path, ThemeMode currentMode) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(children: [
        _DesktopSidebar(currentPath: path),
        VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
        Expanded(
          child: Column(
            children: [
              _DesktopHeader(title: _pageTitle(path)),
              _buildOfflineBanner(),
              Expanded(
                child: KeyedSubtree(
                  key: ValueKey(currentMode),
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _buildMobile(BuildContext context, String path, ThemeMode currentMode) {
    final slideAnim = CurvedAnimation(parent: _drawerCtrl, curve: Curves.easeOutCubic);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        Column(children: [
          _MobileTopBar(
            title: _pageTitle(path),
            isOpen: _drawerOpen,
            onMenuTap: _drawerOpen ? _closeDrawer : _openDrawer,
          ),
          _buildOfflineBanner(),
          Expanded(
            child: KeyedSubtree(
              key: ValueKey(currentMode),
              child: widget.child,
            ),
          ),
        ]),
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
        if (_drawerOpen)
          AnimatedBuilder(
            animation: slideAnim,
            builder: (_, child) => Transform.translate(
              offset: Offset(-kSidebarWidth * (1 - slideAnim.value), 0),
              child: child,
            ),
            child: _MobileDrawer(
              currentPath: path,
              onNavigate: (p) { context.go(p); _closeDrawer(); },
            ),
          ),
      ]),
      bottomNavigationBar: _BottomNavBar(currentPath: path),
    );
  }
}

// ─── Desktop Sidebar ──────────────────────────────────────────────────────────
class _DesktopSidebar extends StatelessWidget {
  final String currentPath;
  const _DesktopSidebar({required this.currentPath});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: kSidebarWidth,
      color: AppColors.sidebarBg,
      child: Column(children: [
        _SidebarLogo(),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                _SectionLabel('MAIN'),
                _SideNavItem(icon: LucideIcons.pieChart,         label: 'Dashboard',          path: '/',                  currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.wrench,           label: 'Repairs',            path: '/repairs',           currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.users,           label: 'Customers',          path: '/customers',         currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.user,            label: 'Employees',          path: '/employees',         currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.calendarCheck,    label: 'Attend & Leaves',    path: '/attend-leaves',     currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.bell,            label: 'Notifications',      path: '/notifications',     currentPath: currentPath, badge: 2),
                _SectionLabel('REPORTS'),
                _SideNavItem(icon: LucideIcons.barChart2,        label: 'Employee Report',    path: '/employee-reports',  currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.fileText,        label: 'Financial Report',   path: '/financial-reports', currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.history,          label: 'Audit Logs',         path: '/audit-logs',        currentPath: currentPath),
                _SectionLabel('SYSTEM'),
                _SideNavItem(icon: LucideIcons.creditCard,       label: 'Subscription Plan',  path: '/subscription-plan', currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.history,          label: 'Subscription History', path: '/subscription-history', currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.database,         label: 'Database Backup',    path: '/database-backup',   currentPath: currentPath),
                _SideNavItem(icon: LucideIcons.settings,        label: 'Settings',           path: '/settings',          currentPath: currentPath),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.sidebarBorderColor),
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
    final isDark = AppTheme.themeNotifier.value == ThemeMode.dark;
    return Container(
      padding: EdgeInsets.fromLTRB(12, top + 8, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(bottom: BorderSide(color: AppColors.sidebarBorderColor)),
      ),
      child: Row(children: [
        GestureDetector(
          onTap: onMenuTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: isOpen ? AppColors.primary.withOpacity(0.25) : AppColors.sidebarBorderColor.withOpacity(0.4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: isOpen ? AppColors.primary.withOpacity(0.5) : AppColors.sidebarBorderColor),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) => RotationTransition(turns: anim, child: FadeTransition(opacity: anim, child: child)),
              child: Icon(
                isOpen ? LucideIcons.x : LucideIcons.menu,
                key: ValueKey(isOpen),
                size: 20,
                color: isOpen ? AppColors.primaryLight : AppColors.sidebarTextSecondary,
              ),
            ),
          ),
        ),
        const Spacer(),
        // Mobile Theme Toggle Button
        GestureDetector(
          onTap: () {
            AppTheme.themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.sidebarBorderColor.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.sidebarBorderColor),
            ),
            child: Icon(
              isDark ? LucideIcons.sun : LucideIcons.moon,
              size: 16,
              color: AppColors.sidebarTextPrimary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(LucideIcons.zap, color: AppColors.primaryLight, size: 15),
          const SizedBox(width: 5),
          Text('REPAIR ADMIN', style: TextStyle(color: AppColors.sidebarTextPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
        ]),
      ]),
    );
  }
}

// ─── Mobile Drawer (slide-out full menu) ──────────────────────────────────────
class _MobileDrawer extends StatelessWidget {
  final String currentPath;
  final ValueChanged<String> onNavigate;
  const _MobileDrawer({required this.currentPath, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: kSidebarWidth,
      height: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(right: BorderSide(color: AppColors.sidebarBorderColor)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Color(0xFF111111),
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.zap, color: Colors.white, size: 14),
              ),
              const SizedBox(width: 8),
              Text('SHOP NAME', style: TextStyle(color: AppColors.sidebarTextPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
              const Spacer(),
              GestureDetector(
                onTap: () => onNavigate(currentPath),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(color: AppColors.sidebarBorderColor.withOpacity(0.5), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.sidebarBorderColor)),
                  child: Icon(LucideIcons.x, size: 16, color: AppColors.sidebarTextSecondary),
                ),
              ),
            ]),
          ),
        ),
        Divider(height: 1, color: AppColors.sidebarBorderColor),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                _SectionLabel('MAIN'),
                _SideNavItem(icon: LucideIcons.pieChart,         label: 'Dashboard',          path: '/',                  currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.wrench,           label: 'Repairs',            path: '/repairs',           currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.users,           label: 'Customers',          path: '/customers',         currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.user,            label: 'Employees',          path: '/employees',         currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.calendarCheck,    label: 'Attend & Leaves',    path: '/attend-leaves',     currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.bell,            label: 'Notifications',      path: '/notifications',     currentPath: currentPath, onTap: onNavigate, badge: 2),
                _SectionLabel('REPORTS'),
                _SideNavItem(icon: LucideIcons.barChart2,        label: 'Employee Report',    path: '/employee-reports',  currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.fileText,        label: 'Financial Report',   path: '/financial-reports', currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.history,          label: 'Audit Logs',         path: '/audit-logs',        currentPath: currentPath, onTap: onNavigate),
                _SectionLabel('SYSTEM'),
                _SideNavItem(icon: LucideIcons.creditCard,       label: 'Subscription Plan',  path: '/subscription-plan', currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.history,          label: 'Subscription History', path: '/subscription-history', currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.database,         label: 'Database Backup',    path: '/database-backup',   currentPath: currentPath, onTap: onNavigate),
                _SideNavItem(icon: LucideIcons.settings,        label: 'Settings',           path: '/settings',          currentPath: currentPath, onTap: onNavigate),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: AppColors.sidebarBorderColor),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: _LogoutBtn()),
        _SidebarFooter(),
      ]),
    );
  }
}

// ─── Bottom Nav Bar (4 main items, mobile only) ───────────────────────────────
class _BottomNavBar extends StatelessWidget {
  final String currentPath;
  const _BottomNavBar({required this.currentPath});

  static const _items = [
    (icon: LucideIcons.layoutDashboard, label: 'Dashboard',  path: '/'),
    (icon: LucideIcons.clipboardList,   label: 'Repairs',    path: '/repairs'),
    (icon: LucideIcons.users,           label: 'Customers',  path: '/customers'),
    (icon: LucideIcons.userCheck,       label: 'Employees',  path: '/employees'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.sidebarBg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: _items.map((item) {
              final isSelected = currentPath == item.path;
              return Expanded(
                child: InkWell(
                  onTap: () => context.go(item.path),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: isSelected ? AppColors.primaryLight : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          item.icon,
                          size: 22,
                          color: isSelected ? AppColors.sidebarAccent : AppColors.textMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                            color: isSelected ? AppColors.sidebarAccent : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ─── Shared Sidebar Widgets ───────────────────────────────────────────────────
class _SidebarLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.sidebarBorderColor))),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFF111111),
            shape: BoxShape.circle,
          ),
          child: const Icon(LucideIcons.zap, color: Colors.white, size: 18),
        ),
        const SizedBox(width: 10),
        Text('SHOP NAME', style: TextStyle(color: AppColors.sidebarTextPrimary, fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 0.5)),
      ]),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 18, top: 12, bottom: 4),
    child: Text(label, style: TextStyle(color: AppColors.sidebarTextMuted, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
  );
}

class _SidebarFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.sidebarBorderColor))),
    child: Text('Developed by CloudRegex Infotech Pvt Ltd', style: TextStyle(color: AppColors.sidebarTextMuted, fontSize: 10), textAlign: TextAlign.center),
  );
}

class _SideNavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final String path;
  final String currentPath;
  final ValueChanged<String>? onTap;
  final int? badge;
  const _SideNavItem({required this.icon, required this.label, required this.path, required this.currentPath, this.onTap, this.badge});
  @override
  State<_SideNavItem> createState() => _SideNavItemState();
}

class _SideNavItemState extends State<_SideNavItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.currentPath == widget.path;
    final isDark = AppColors.isDark;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () {
          if (widget.onTap != null) {
            widget.onTap!(widget.path);
          } else {
            context.go(widget.path);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: isSelected 
                ? (isDark ? Colors.white.withOpacity(0.12) : AppColors.sidebarBorderColor)
                : (_hovered 
                    ? (isDark ? AppColors.sidebarBorderColor.withOpacity(0.4) : AppColors.sidebarBorderColor.withOpacity(0.25))
                    : Colors.transparent),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected 
                  ? (isDark ? Colors.white.withOpacity(0.25) : AppColors.sidebarBorderColor)
                  : Colors.transparent,
            ),
          ),
          child: Row(children: [
            Icon(widget.icon, size: 17, color: isSelected ? AppColors.sidebarAccent : AppColors.sidebarTextSecondary),
            const SizedBox(width: 11),
            Expanded(child: Text(
              widget.label,
              style: TextStyle(
                color: isSelected ? AppColors.sidebarTextPrimary : AppColors.sidebarTextSecondary,
                fontSize: 15,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            )),
            if (widget.badge != null && widget.badge! > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(10)),
                child: Text('${widget.badge}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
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
            title: Text('Logout', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 17)),
            content: Text('Are you sure you want to logout?', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await ApiService.logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                child: Text('Logout', style: TextStyle(color: AppColors.red)),
              ),
            ],
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            color: _hov ? AppColors.red.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: _hov ? AppColors.red.withOpacity(0.4) : Colors.transparent),
          ),
          child: Row(children: [
            Icon(LucideIcons.logOut, size: 17, color: AppColors.red),
            const SizedBox(width: 11),
            Text('Logout', style: TextStyle(color: AppColors.red, fontSize: 15, fontWeight: FontWeight.w500)),
          ]),
        ),
      ),
    );
  }
}

// ─── Desktop Top Header Bar ──────────────────────────────────────────────────
class _DesktopHeader extends StatelessWidget {
  final String title;
  const _DesktopHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.themeNotifier.value == ThemeMode.dark;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const Spacer(),
          // Theme Toggle Button
          GestureDetector(
            onTap: () {
              AppTheme.themeNotifier.value =
                  isDark ? ThemeMode.light : ThemeMode.dark;
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                isDark ? LucideIcons.sun : LucideIcons.moon,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Notifications Button
          GestureDetector(
            onTap: () => context.go('/notifications'),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(
                    LucideIcons.bell,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ),
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Profile Button
          GestureDetector(
            onTap: () => context.go('/settings'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cardBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.primary.withOpacity(0.15),
                    child: Icon(LucideIcons.user, size: 12, color: AppColors.primaryLight),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Admin',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    LucideIcons.chevronDown,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
