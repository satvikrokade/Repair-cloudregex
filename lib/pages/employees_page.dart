import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  @override
  State<EmployeesPage> createState() => _EmployeesPageState();
}

class _EmployeesPageState extends State<EmployeesPage> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';
  bool _isLoading = false;

  // Use the shared store — no local copy
  List<AppEmployee> get _employees => AppStore.employees;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() => _isLoading = true);
    try {
      await ApiService.getEmployees();
      setState(() {});
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: AppColors.border)),
        duration: const Duration(seconds: 2),
      ));

  void _deleteEmployee(String name, int index) async {
    final success = await ApiService.deleteEmployee(name);
    if (success) {
      setState(() {
        AppStore.employees.removeAt(index);
        AppStore.addLog(
          action: 'EMPLOYEE_DELETE',
          details: "Deleted employee '$name'.",
        );
      });
      _snack('Employee deleted successfully!');
    } else {
      _snack('Failed to delete employee');
    }
  }

  void _showEmployeeForm({AppEmployee? employee, int? index}) {
    final nameCtrl = TextEditingController(text: employee?.name ?? '');
    final emailCtrl = TextEditingController(text: employee?.email ?? '');
    final mobileCtrl = TextEditingController(text: employee?.mobile ?? 'Not added');
    final pendingCtrl =
        TextEditingController(text: employee?.pendingWork.toString() ?? '0');
    final completedCtrl =
        TextEditingController(text: employee?.completedWork.toString() ?? '0');
    bool isActive = employee?.isActive ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (context, setDialogState) {
        return AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.border)),
          title: Text(employee == null ? 'Create Employee' : 'Edit Employee',
              style: TextStyle(
                  color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                      labelText: 'Name',
                      labelStyle: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailCtrl,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: mobileCtrl,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                      labelText: 'Mobile',
                      labelStyle: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: pendingCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                      labelText: 'Pending Work',
                      labelStyle: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: completedCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                      labelText: 'Completed Work',
                      labelStyle: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Is Active',
                        style: TextStyle(color: AppColors.textSecondary)),
                    Switch(
                      value: isActive,
                      activeColor: AppColors.primary,
                      onChanged: (val) => setDialogState(() => isActive = val),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel',
                    style: TextStyle(color: AppColors.textSecondary))),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.isEmpty || emailCtrl.text.isEmpty) {
                  _snack('Name and Email are required');
                  return;
                }
                final newEmp = AppEmployee(
                  name: nameCtrl.text,
                  email: emailCtrl.text,
                  mobile: mobileCtrl.text,
                  pendingWork: int.tryParse(pendingCtrl.text) ?? 0,
                  completedWork: int.tryParse(completedCtrl.text) ?? 0,
                  isActive: isActive,
                );

                if (employee == null) {
                  final created = await ApiService.createEmployee(newEmp);
                  if (created != null) {
                    setState(() {
                      AppStore.employees.add(created);
                      AppStore.addLog(
                        action: 'EMPLOYEE_CREATE',
                        details: "Created new employee '${created.name}'.",
                      );
                    });
                    _snack('Employee created successfully!');
                  } else {
                    _snack('Failed to create employee');
                  }
                } else if (index != null) {
                  final updated = await ApiService.updateEmployee(employee.name, newEmp);
                  if (updated != null) {
                    setState(() {
                      AppStore.employees[index] = updated;
                      AppStore.addLog(
                        action: 'EMPLOYEE_UPDATE',
                        details: "Updated employee '${updated.name}'.",
                      );
                    });
                    _snack('Employee updated successfully!');
                  } else {
                    _snack('Failed to update employee');
                  }
                }
                Navigator.pop(ctx);
              },
              child: Text(employee == null ? 'Create' : 'Save'),
            ),
          ],
        );
      }),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.toLowerCase();
    final filteredList = _employees.where((e) {
      final matchesSearch = e.name.toLowerCase().contains(query) ||
          e.email.toLowerCase().contains(query);
      final matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Active' && e.isActive) ||
          (_selectedFilter == 'Deactive' && !e.isActive);
      return matchesSearch && matchesFilter;
    }).toList();

    return LayoutBuilder(builder: (ctx, constraints) {
      final isMobile = constraints.maxWidth < 650;
      final cols = isMobile ? 1 : (constraints.maxWidth < 950 ? 2 : 3);

      return Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            // 1. Header with Breadcrumbs & Action Buttons
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 14 : 22, vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Employees List',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage team members and review their current status.',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            // Trashed Button
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _snack('Opening Trashed employees...'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBackground,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(LucideIcons.trash2,
                                          size: 14, color: AppColors.textSecondary),
                                      SizedBox(width: 6),
                                      Text('Trashed',
                                          style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Create Button
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _showEmployeeForm(),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(LucideIcons.plus, size: 14, color: Colors.white),
                                      SizedBox(width: 6),
                                      Text('Create',
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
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
                                'Employees List',
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Manage team members and review their current status.',
                                style: TextStyle(
                                    color: AppColors.textSecondary, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Action Buttons
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Trashed Button
                            GestureDetector(
                              onTap: () => _snack('Opening Trashed employees...'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    Icon(LucideIcons.trash2,
                                        size: 14, color: AppColors.textSecondary),
                                    SizedBox(width: 6),
                                    Text('Trashed',
                                        style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Create Button
                            GestureDetector(
                              onTap: () => _showEmployeeForm(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(LucideIcons.plus, size: 14, color: Colors.white),
                                    SizedBox(width: 6),
                                    Text('Create',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),

            // 2. Search & Apply Filter Row
            Padding(
              padding: EdgeInsets.fromLTRB(
                  isMobile ? 14 : 22, 10, isMobile ? 14 : 22, 8),
              child: Row(
                children: [
                  // Text Search Field
                  Expanded(
                    child: SizedBox(
                      height: 42,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        style: TextStyle(
                            color: AppColors.textPrimary, fontSize: 13),
                        decoration: InputDecoration(
                          hintStyle: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13),
                          prefixIcon: Icon(LucideIcons.search,
                              size: 16, color: AppColors.textSecondary),
                          filled: true,
                          fillColor: AppColors.cardBackground,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  BorderSide(color: AppColors.border)),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  BorderSide(color: AppColors.primary)),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Dropdown Filter box
                  Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: PopupMenuButton<String>(
                      initialValue: _selectedFilter,
                      onSelected: (String value) {
                        setState(() {
                          _selectedFilter = value;
                        });
                      },
                      itemBuilder: (BuildContext context) => [
                        const PopupMenuItem(value: 'All', child: Text('All')),
                        const PopupMenuItem(
                            value: 'Active', child: Text('Active')),
                        const PopupMenuItem(
                            value: 'Deactive', child: Text('Deactive')),
                      ],
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.filter,
                              size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 8),
                          Text(_selectedFilter,
                              style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_drop_down,
                              size: 16, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Apply Button
                  GestureDetector(
                    onTap: () {
                      setState(() {});
                      _snack('Filter applied: $_selectedFilter');
                    },
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Apply',
                          style: TextStyle(
                              color: Colors.black,
                              fontSize: 13,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),

            // 3. Grid View
            Expanded(
              child: filteredList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.users,
                              color: AppColors.textMuted, size: 40),
                          SizedBox(height: 10),
                          Text('No employees found',
                              style: TextStyle(
                                  color: AppColors.textSecondary, fontSize: 15)),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: EdgeInsets.fromLTRB(
                          isMobile ? 14 : 22, 4, isMobile ? 14 : 22, 20),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 320,
                      ),
                      itemCount: filteredList.length,
                      itemBuilder: (_, i) {
                        final e = filteredList[i];
                        final origIndex = _employees.indexOf(e);
                        final pctVal = e.pct;

                        return Container(
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top status bar and Edit pencil
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Active dot & Label
                                      Row(
                                        children: [
                                          Container(
                                            width: 6,
                                            height: 6,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: e.isActive
                                                  ? AppColors.green
                                                  : AppColors.textMuted,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            e.isActive ? 'ACTIVE' : 'DEACTIVE',
                                            style: TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.8),
                                          ),
                                        ],
                                      ),
                                      // Pill & Pencil
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: e.isActive
                                                    ? AppColors.green
                                                    .withOpacity(0.3)
                                                    : AppColors.red
                                                    .withOpacity(0.3),
                                              ),
                                            ),
                                            child: Text(
                                              e.isActive ? 'ACTIVE' : 'DEACTIVE',
                                              style: TextStyle(
                                                  color: e.isActive
                                                      ? AppColors.green
                                                      : AppColors.red,
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                            onTap: () => _showEmployeeForm(
                                                employee: e, index: origIndex),
                                            child: Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: AppColors.border),
                                              ),
                                              alignment: Alignment.center,
                                              child: Icon(LucideIcons.pencil,
                                                  size: 11, color: AppColors.textSecondary),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          GestureDetector(
                                            onTap: () {
                                              showDialog(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                  backgroundColor: AppColors.cardBackground,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                    side: BorderSide(color: AppColors.border),
                                                  ),
                                                  title: Text('Delete Employee',
                                                      style: TextStyle(
                                                          color: AppColors.textPrimary,
                                                          fontWeight: FontWeight.bold)),
                                                  content: Text('Are you sure you want to delete ${e.name}?',
                                                      style: TextStyle(
                                                          color: AppColors.textSecondary)),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(ctx),
                                                      child: Text('Cancel',
                                                          style: TextStyle(color: AppColors.textSecondary)),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        Navigator.pop(ctx);
                                                        _deleteEmployee(e.name, origIndex);
                                                      },
                                                      style: ElevatedButton.styleFrom(
                                                          backgroundColor: AppColors.red),
                                                      child: const Text('Delete'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                            child: Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: AppColors.border),
                                              ),
                                              alignment: Alignment.center,
                                              child: Icon(LucideIcons.trash2,
                                                  size: 11, color: AppColors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Name & Email
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.name,
                                        style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        e.email,
                                        style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 11.5),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),

                                // Mobile row
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'MOBILE',
                                            style: TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.8),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            e.mobile,
                                            style: TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.background,
                                          border: Border.all(
                                              color: AppColors.borderLight),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(LucideIcons.user,
                                            size: 13,
                                            color: AppColors.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Pending Work & Completed
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: _metricBox('PENDING WORK',
                                              e.pendingWork.toString())),
                                      const SizedBox(width: 8),
                                      Expanded(
                                          child: _metricBox('COMPLETED',
                                              e.completedWork.toString())),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),

                                // Task Completion
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'TASK COMPLETION',
                                            style: TextStyle(
                                                color: AppColors.textMuted,
                                                fontSize: 8.5,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 0.8),
                                          ),
                                          Text(
                                            '${(pctVal * 100).toInt()}%',
                                            style: TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: pctVal,
                                          minHeight: 5,
                                          backgroundColor: AppColors.background,
                                          valueColor:
                                              AlwaysStoppedAnimation<
                                                  Color>(AppColors.textPrimary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),

                                // Bottom Call / Chat / History buttons
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                                  child: Row(
                                    children: [
                                      Expanded(
                                          child: _actionBtn(
                                              LucideIcons.phone,
                                              'Call',
                                              false,
                                              () => _snack('Calling ${e.name}...'))),
                                      const SizedBox(width: 6),
                                      Expanded(
                                          child: _actionBtn(
                                              LucideIcons.messageCircle,
                                              'Chat',
                                              false,
                                              () => _snack('Opening WhatsApp for ${e.name}...'))),
                                      const SizedBox(width: 6),
                                      Expanded(
                                          child: _actionBtn(
                                              LucideIcons.history,
                                              'History',
                                              true,
                                              () => _snack('Opening repair history for ${e.name}...'))),
                                    ],
                                  ),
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
      );
    });
  }

  Widget _metricBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ],
      ),
    );
  }

  Widget _actionBtn(
      IconData icon, String label, bool isHistory, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isHistory ? const Color(0xFF6B5B47) : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: isHistory
                  ? const Color(0xFF6B5B47)
                  : AppColors.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 13,
                color: isHistory ? Colors.white : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                  color: isHistory ? Colors.white : AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: isHistory ? FontWeight.bold : FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
