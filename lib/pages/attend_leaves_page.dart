import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AttendLeavesPage extends StatefulWidget {
  const AttendLeavesPage({super.key});

  @override
  State<AttendLeavesPage> createState() => _AttendLeavesPageState();
}

class _AttendLeavesPageState extends State<AttendLeavesPage> {
  int _selectedTab = 0; // 0 for Live Tracker, 1 for Leave Approvals
  DateTime _selectedDate = DateTime(2026, 6, 23);

  List<Map<String, dynamic>> _attendance = [];

  @override
  void initState() {
    super.initState();
    _loadEmployeesAndAttendance();
  }

  void _loadEmployeesAndAttendance() async {
    try {
      if (AppStore.employees.isEmpty) {
        await ApiService.getEmployees();
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _attendance = AppStore.employees.map((e) {
          return {
            'name': e.name,
            'username': '@${e.name.toLowerCase().replaceAll(' ', '')}',
            'checkIn': '--:--',
            'checkOut': '--:--',
            'status': 'Absent',
            'hours': '0h',
            'checkInImage': null,
            'checkOutImage': null,
            'checkInGps': 'GPS N/A',
            'checkOutGps': 'GPS N/A',
          };
        }).toList();

        // Override with known present statuses for existing staff
        _setStatus('Amit',          checkIn: '09:05 AM', checkOut: '06:15 PM', status: 'Present', hours: '9.1h');
        _setStatus('ASHWINI MADAM', checkIn: '09:30 AM', checkOut: '06:00 PM', status: 'Late',    hours: '8.5h');
        _setStatus('AMAN',          checkIn: '08:55 AM', checkOut: '06:05 PM', status: 'Present', hours: '9.1h');
        _setStatus('Suhas Pandhare',checkIn: '09:12 AM', checkOut: '06:02 PM', status: 'Present', hours: '8.8h');
      });
    }
  }

  void _setStatus(String name, {required String checkIn, required String checkOut, required String status, required String hours}) {
    final idx = _attendance.indexWhere((a) => a['name'] == name);
    if (idx != -1) {
      _attendance[idx]['checkIn']  = checkIn;
      _attendance[idx]['checkOut'] = checkOut;
      _attendance[idx]['status']   = status;
      _attendance[idx]['hours']    = hours;
    }
  }

  final List<Map<String, dynamic>> _leaveRequests = [
    {
      'id': 'L-101',
      'name': 'PRAVIN',
      'type': 'Sick Leave',
      'dates': '24 Jun 2026 - 25 Jun 2026',
      'reason': 'Medical checkup',
      'status': 'Pending'
    },
    {
      'id': 'L-102',
      'name': 'Amit',
      'type': 'Casual Leave',
      'dates': '29 Jun 2026',
      'reason': 'Family function',
      'status': 'Approved'
    },
    {
      'id': 'L-103',
      'name': 'AMAN',
      'type': 'Casual Leave',
      'dates': '18 Jun 2026',
      'reason': 'Personal work',
      'status': 'Rejected'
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

  String get _selectedDateStr =>
      '${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.year}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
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
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _captureSelfie(int index, bool isCheckIn) async {
    try {
      final ImagePicker picker = ImagePicker();

      // On Flutter Web: ImageSource.camera opens browser's capture dialog (requires HTTPS or localhost).
      // The browser will show a native permission prompt for webcam access.
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 80,
        maxWidth: 640,
        maxHeight: 640,
      );

      if (photo != null) {
        final bytes = await photo.readAsBytes();
        final empName = _attendance[index]['name'] as String;
        setState(() {
          if (isCheckIn) {
            _attendance[index]['checkInImage'] = bytes;
            _attendance[index]['checkInGps'] = '18.5204° N, 73.8567° E';
            _attendance[index]['checkIn'] = _formatTime(DateTime.now());
            _attendance[index]['status'] = 'Present';
          } else {
            _attendance[index]['checkOutImage'] = bytes;
            _attendance[index]['checkOutGps'] = '18.5204° N, 73.8567° E';
            _attendance[index]['checkOut'] = _formatTime(DateTime.now());
            _attendance[index]['hours'] = '8.5h';
          }
        });

        // Log to audit trail
        AppStore.addLog(
          action: 'ATTENDANCE',
          details: "${isCheckIn ? 'Check-in' : 'Check-out'} recorded for '$empName' via selfie.",
        );

        _snack('${isCheckIn ? 'Check-in' : 'Check-out'} selfie captured for $empName!');
      } else {
        _snack('No photo selected — camera was closed.');
      }
    } on Exception catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('permission') || msg.contains('denied')) {
        _snack('Camera permission denied. Allow camera access in your browser and retry.');
      } else if (msg.contains('not supported') || msg.contains('unsupported')) {
        _snack('Camera not supported on this device/browser.');
      } else {
        _snack('Camera error: ${e.toString().replaceAll('Exception:', '').trim()}');
      }
    }
  }

  String _formatTime(DateTime dt) {
    final hr = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${hr.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $ampm';
  }

  void _showLocationDialog(String employeeName, String gps) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.border)),
        title: Text('Live Location - $employeeName', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Coordinates: $gps', style: TextStyle(color: AppColors.textPrimary, fontSize: 14)),
            const SizedBox(height: 16),
            Container(
              height: 180,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(LucideIcons.map, size: 48, color: AppColors.textMuted),
                  Positioned(
                    top: 40,
                    child: Icon(LucideIcons.mapPin, size: 24, color: AppColors.red),
                  ),
                  Positioned(
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text('Simulated Live Map View', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Close', style: TextStyle(color: AppColors.primaryLight, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
      case 'approved':
        return const Color(0xFF10B981);
      case 'late':
      case 'pending':
        return AppColors.yellow;
      case 'absent':
      case 'rejected':
        return AppColors.red;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 750;
        final paddingVal = isMobile ? 12.0 : 22.0;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(paddingVal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tab switcher row and Date selector
                  isMobile
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTabSwitcher(),
                            const SizedBox(height: 12),
                            _buildDateSelector(),
                          ],
                        )
                      : Row(
                          children: [
                            _buildTabSwitcher(),
                            const Spacer(),
                            _buildDateSelector(),
                          ],
                        ),
                  const SizedBox(height: 20),

                  // Content based on tab selection
                  _selectedTab == 0 ? _buildLiveTrackerView(isMobile, constraints, paddingVal) : _buildLeaveApprovalsView(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabSwitcher() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => setState(() => _selectedTab = 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedTab == 0 ? const Color(0xFF1E293B) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.scanFace, size: 14, color: _selectedTab == 0 ? Colors.white : AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text('Live Tracker', style: TextStyle(color: _selectedTab == 0 ? Colors.white : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => setState(() => _selectedTab = 1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _selectedTab == 1 ? const Color(0xFF1E293B) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.calendarCheck, size: 14, color: _selectedTab == 1 ? Colors.white : AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text('Leave Approvals', style: TextStyle(color: _selectedTab == 1 ? Colors.white : AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select Date: ', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            Text(_selectedDateStr, style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            Icon(LucideIcons.calendar, size: 13, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveTrackerView(bool isMobile, BoxConstraints constraints, double paddingVal) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Attendance Tracker',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'List of employees who checked in today, along with their selfie and live location.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  _snack('Attendance tracker updated!');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.refreshCw, size: 13, color: AppColors.textPrimary),
                      const SizedBox(width: 6),
                      Text('Refresh', style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: AppColors.border),
          const SizedBox(height: 16),

          // Wrap grid of employee cards
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: List.generate(_attendance.length, (index) {
              final emp = _attendance[index];
              final status = emp['status'] as String;
              final avatarLetter = emp['name'].isNotEmpty ? emp['name'][0].toUpperCase() : '?';

              return Container(
                width: 320,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.cardBackground,
                          child: Text(
                            avatarLetter,
                            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                emp['name'],
                                style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              Text(
                                emp['username'] ?? '',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: _getStatusColor(status).withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: _getStatusColor(status).withOpacity(0.3)),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: _getStatusColor(status),
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Divider(color: AppColors.borderLight),
                    const SizedBox(height: 12),

                    // Check-In and Check-Out Columns
                    Row(
                      children: [
                        // Check-In Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Check-In:', style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => _captureSelfie(index, true),
                                child: Container(
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1A16),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  alignment: Alignment.center,
                                  child: emp['checkInImage'] == null
                                      ? Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(LucideIcons.camera, size: 16, color: AppColors.textMuted),
                                            const SizedBox(height: 4),
                                            Text(
                                              emp['checkIn'] != '--:--' ? emp['checkIn'] : 'No Image',
                                              style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        )
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(9),
                                          child: Image.memory(
                                            emp['checkInImage'],
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () {
                                  if (emp['checkInGps'] != 'GPS N/A') {
                                    _showLocationDialog(emp['name'], emp['checkInGps']);
                                  } else {
                                    _snack('No GPS data available');
                                  }
                                },
                                child: Container(
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBackground,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.borderLight),
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(LucideIcons.mapPin, size: 10, color: AppColors.textSecondary),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          emp['checkInGps'],
                                          style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Check-Out Column
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Check-Out:', style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => _captureSelfie(index, false),
                                child: Container(
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E1A16),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  alignment: Alignment.center,
                                  child: emp['checkOutImage'] == null
                                      ? Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(LucideIcons.camera, size: 16, color: AppColors.textMuted),
                                            const SizedBox(height: 4),
                                            Text(
                                              emp['checkOut'] != '--:--' ? emp['checkOut'] : 'No Check-Out',
                                              style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
                                            ),
                                          ],
                                        )
                                      : ClipRRect(
                                          borderRadius: BorderRadius.circular(9),
                                          child: Image.memory(
                                            emp['checkOutImage'],
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () {
                                  if (emp['checkOutGps'] != 'GPS N/A') {
                                    _showLocationDialog(emp['name'], emp['checkOutGps']);
                                  } else {
                                    _snack('No GPS data available');
                                  }
                                },
                                child: Container(
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBackground,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.borderLight),
                                  ),
                                  alignment: Alignment.center,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(LucideIcons.mapPin, size: 10, color: AppColors.textSecondary),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          emp['checkOutGps'],
                                          style: TextStyle(color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w500),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaveApprovalsView() {
    return Container(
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
              Icon(LucideIcons.plane, color: AppColors.primaryLight, size: 16),
              const SizedBox(width: 8),
              Text(
                "Leave Requests",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ..._leaveRequests.map((request) {
            final isPending = request['status'] == 'Pending';
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              request['name'],
                              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: _getStatusColor(request['status']).withOpacity(0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                request['status'],
                                style: TextStyle(color: _getStatusColor(request['status']), fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${request['type']} • ${request['dates']}",
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Reason: ${request['reason']}",
                          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  if (isPending)
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(LucideIcons.checkCircle, color: Color(0xFF10B981), size: 20),
                          onPressed: () {
                            setState(() {
                              request['status'] = 'Approved';
                            });
                            _snack("Approved leave request ${request['id']}");
                          },
                          tooltip: 'Approve',
                        ),
                        IconButton(
                          icon: Icon(LucideIcons.xCircle, color: AppColors.red, size: 20),
                          onPressed: () {
                            setState(() {
                              request['status'] = 'Rejected';
                            });
                            _snack("Rejected leave request ${request['id']}");
                          },
                          tooltip: 'Reject',
                        ),
                      ],
                    ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
