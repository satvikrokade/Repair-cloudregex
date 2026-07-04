import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import '../models/models.dart';

class AuditLogsPage extends StatefulWidget {
  const AuditLogsPage({super.key});

  @override
  State<AuditLogsPage> createState() => _AuditLogsPageState();
}

class _AuditLogsPageState extends State<AuditLogsPage> {
  // Read from shared store — reflects employee additions in real time
  List<Map<String, dynamic>> get _logs => AppStore.auditLogs;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedEmployee = 'All Employees';
  DateTime? _startDate;
  DateTime? _endDate;

  List<String> get _employeeDropdownItems =>
      ['All Employees', ...AppStore.allEmployeeNames];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  String _formatDate(DateTime d) {
    return '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: AppColors.cardBackground,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  DateTime? _parseTimestamp(String ts) {
    try {
      final parts = ts.split(',');
      final dateParts = parts[0].trim().split(' ');
      final day = int.parse(dateParts[0]);
      final monthStr = dateParts[1].toLowerCase();
      final year = int.parse(dateParts[2]);

      int month = 1;
      if (monthStr.startsWith('jan')) month = 1;
      else if (monthStr.startsWith('feb')) month = 2;
      else if (monthStr.startsWith('mar')) month = 3;
      else if (monthStr.startsWith('apr')) month = 4;
      else if (monthStr.startsWith('may')) month = 5;
      else if (monthStr.startsWith('jun')) month = 6;
      else if (monthStr.startsWith('jul')) month = 7;
      else if (monthStr.startsWith('aug')) month = 8;
      else if (monthStr.startsWith('sep')) month = 9;
      else if (monthStr.startsWith('oct')) month = 10;
      else if (monthStr.startsWith('nov')) month = 11;
      else if (monthStr.startsWith('dec')) month = 12;

      return DateTime(year, month, day);
    } catch (e) {
      return null;
    }
  }

  Color _getActionColor(String action) {
    switch (action.toUpperCase()) {
      case 'LOGIN':
        return const Color(0xFFA855F7); // Purple
      case 'PROFILE_UPDATE':
        return const Color(0xFF3B82F6); // Blue
      case 'EMPLOYEE_CREATE':
        return const Color(0xFF10B981); // Green
      case 'EMPLOYEE_UPDATE':
        return const Color(0xFF06B6D4); // Cyan
      case 'REPAIR_CREATE':
        return const Color(0xFFF59E0B); // Amber
      case 'REPAIR_UPDATE':
        return const Color(0xFFEC4899); // Pink
      case 'ATTENDANCE':
        return const Color(0xFF14B8A6); // Teal
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredLogs = _logs.where((log) {
      final query = _searchQuery.toLowerCase();
      final matchesQuery = query.isEmpty ||
          log['user'].toString().toLowerCase().contains(query) ||
          log['action'].toString().toLowerCase().contains(query) ||
          log['details'].toString().toLowerCase().contains(query);
      if (!matchesQuery) return false;

      if (_selectedEmployee != null && _selectedEmployee != 'All Employees') {
        if (!log['user'].toString().toLowerCase().contains(_selectedEmployee!.toLowerCase())) {
          return false;
        }
      }

      final logDate = _parseTimestamp(log['timestamp']);
      if (logDate != null) {
        if (_startDate != null && logDate.isBefore(_startDate!)) {
          return false;
        }
        if (_endDate != null && logDate.isAfter(_endDate!.add(const Duration(days: 1)))) {
          return false;
        }
      }

      return true;
    }).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 850;
        final paddingVal = isMobile ? 12.0 : 22.0;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(paddingVal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Top Filter Row
                  isMobile
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitle(),
                            const SizedBox(height: 16),
                            _buildTopFilters(isMobile),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildTitle()),
                            const SizedBox(width: 16),
                            _buildTopFilters(isMobile),
                          ],
                        ),
                  const SizedBox(height: 24),

                  // Search Logs Bar
                  _buildSearchBar(),
                  const SizedBox(height: 20),

                  // Audit Cards List
                  if (filteredLogs.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.searchX, color: AppColors.textMuted, size: 40),
                            const SizedBox(height: 10),
                            Text('No audit logs found', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredLogs.length,
                      itemBuilder: (context, index) {
                        final log = filteredLogs[index];
                        final actionColor = _getActionColor(log['action']);

                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    width: 4,
                                    color: actionColor,
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Header row of card
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                decoration: BoxDecoration(
                                                  color: actionColor.withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: actionColor.withOpacity(0.3)),
                                                ),
                                                child: Text(
                                                  log['action'],
                                                  style: TextStyle(
                                                    color: actionColor,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 10,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Text(
                                                  log['user'],
                                                  style: TextStyle(
                                                    color: AppColors.textPrimary,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(LucideIcons.clock, size: 12, color: AppColors.textSecondary),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    log['timestamp'],
                                                    style: TextStyle(
                                                      color: AppColors.textSecondary,
                                                      fontSize: 11.5,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),
                                          // Body of card
                                          Text(
                                            log['details'],
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 13.5,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.history, color: AppColors.textPrimary, size: 24),
            const SizedBox(width: 8),
            Text(
              'System Audit Logs',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Track employee actions and critical updates in real-time.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildTopFilters(bool isMobile) {
    final children = [
      // Dropdown selector
      Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedEmployee,
            dropdownColor: AppColors.cardBackground,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w500),
            icon: Icon(LucideIcons.chevronDown, size: 14, color: AppColors.textSecondary),
            items: _employeeDropdownItems.map((emp) {
              return DropdownMenuItem<String>(
                value: emp,
                child: Text(emp),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedEmployee = val;
              });
            },
          ),
        ),
      ),
      const SizedBox(width: 8),

      // Date Picker 1
      GestureDetector(
        onTap: _pickStartDate,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _startDate == null ? 'mm/dd/yyyy' : _formatDate(_startDate!),
                style: TextStyle(color: _startDate == null ? AppColors.textMuted : AppColors.textPrimary, fontSize: 12),
              ),
              const SizedBox(width: 8),
              Icon(LucideIcons.calendar, size: 13, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
      const SizedBox(width: 8),

      // Date Picker 2
      GestureDetector(
        onTap: _pickEndDate,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _endDate == null ? 'mm/dd/yyyy' : _formatDate(_endDate!),
                style: TextStyle(color: _endDate == null ? AppColors.textMuted : AppColors.textPrimary, fontSize: 12),
              ),
              const SizedBox(width: 8),
              Icon(LucideIcons.calendar, size: 13, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
      const SizedBox(width: 8),

      // Filter Button
      GestureDetector(
        onTap: () {
          _snack('Filters applied');
        },
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(LucideIcons.filter, size: 13, color: AppColors.textPrimary),
              const SizedBox(width: 6),
              Text('Filter', style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
      const SizedBox(width: 8),

      // Refresh Button
      GestureDetector(
        onTap: () {
          setState(() {
            _selectedEmployee = 'All Employees';
            _startDate = null;
            _endDate = null;
            _searchQuery = '';
            _searchController.clear();
          });
          _snack('Logs refreshed');
        },
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.center,
          child: Icon(LucideIcons.refreshCw, size: 13, color: AppColors.textPrimary),
        ),
      ),
    ];

    if (isMobile) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: children,
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.search, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search logs...',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = _searchController.text;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.background,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(color: AppColors.border),
              ),
              elevation: 0,
            ),
            child: Text('Search', style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
