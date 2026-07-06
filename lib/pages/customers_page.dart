import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import '../services/api_service.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});
  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _search = TextEditingController();
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getCustomers();
      setState(() {
        _customers = list;
      });
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: AppColors.cardBackground,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.border)),
    duration: const Duration(seconds: 2),
  ));

  void _deleteCustomer(String phone, int index) async {
    final success = await ApiService.deleteCustomer(phone);
    if (success) {
      setState(() {
        _customers.removeAt(index);
      });
      _snack('Customer deleted successfully!');
    } else {
      _snack('Failed to delete customer');
    }
  }

  void _showCustomerForm({Map<String, dynamic>? customer, int? index}) {
    final nameCtrl = TextEditingController(text: customer?['name']?.toString() ?? '');
    final emailCtrl = TextEditingController(text: customer?['email']?.toString() ?? '');
    final phoneCtrl = TextEditingController(text: customer?['phone']?.toString() ?? '');
    final pendingCtrl = TextEditingController(text: customer?['pending']?.toString() ?? '0');
    final doneCtrl = TextEditingController(text: customer?['done']?.toString() ?? '0');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.border),
            ),
            title: Text(customer == null ? 'Add Customer' : 'Edit Customer',
                style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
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
                    controller: phoneCtrl,
                    style: TextStyle(color: AppColors.textPrimary),
                    enabled: customer == null,
                    decoration: InputDecoration(
                        labelText: 'Phone',
                        labelStyle: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: pendingCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                        labelText: 'Pending Repairs',
                        labelStyle: TextStyle(color: AppColors.textSecondary)),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: doneCtrl,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                        labelText: 'Completed Repairs',
                        labelStyle: TextStyle(color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.isEmpty || phoneCtrl.text.isEmpty) {
                    _snack('Name and Phone are required');
                    return;
                  }
                  final Map<String, dynamic> cMap = {
                    'name': nameCtrl.text,
                    'email': emailCtrl.text.isEmpty ? null : emailCtrl.text,
                    'phone': phoneCtrl.text,
                    'pending': int.tryParse(pendingCtrl.text) ?? 0,
                    'done': int.tryParse(doneCtrl.text) ?? 0,
                  };

                  if (customer == null) {
                    final created = await ApiService.createCustomer(cMap);
                    if (created != null) {
                      setState(() {
                        _customers.add(created);
                      });
                      _snack('Customer added successfully!');
                    } else {
                      _snack('Failed to add customer');
                    }
                  } else if (index != null) {
                    final updated = await ApiService.updateCustomer(customer['phone'], cMap);
                    if (updated != null) {
                      setState(() {
                        _customers[index] = updated;
                      });
                      _snack('Customer updated successfully!');
                    } else {
                      _snack('Failed to update customer');
                    }
                  }
                  Navigator.pop(ctx);
                },
                child: Text(customer == null ? 'Add' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.toLowerCase();
    final list = _customers.where((c) => q.isEmpty || c['name'].toString().toLowerCase().contains(q) || c['phone'].toString().contains(q)).toList();

    return LayoutBuilder(builder: (ctx, constraints) {
      final w = constraints.maxWidth;
      final isMobile = w < 650;
      final crossCount = isMobile ? 1 : (w < 950 ? 2 : 3);

      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(children: [
            // 1. Header with Breadcrumbs & Action Buttons
            Container(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 22, vertical: 10),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Customers List',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Browse and manage your customer records.',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            // Trashed Button
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _snack('Opening Trashed customers...'),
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
                                      Icon(LucideIcons.trash2, size: 14, color: AppColors.textSecondary),
                                      SizedBox(width: 6),
                                      Text('Trashed', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Add Customer Button
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _showCustomerForm(),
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
                                      Text('Add Customer', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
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
                                'Customers List',
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Browse and manage your customer records.',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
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
                              onTap: () => _snack('Opening Trashed customers...'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    Icon(LucideIcons.trash2, size: 14, color: AppColors.textSecondary),
                                    SizedBox(width: 6),
                                    Text('Trashed', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Add Customer Button
                            GestureDetector(
                              onTap: () => _showCustomerForm(),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(LucideIcons.plus, size: 14, color: Colors.white),
                                    SizedBox(width: 6),
                                    Text('Add Customer', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),

            // 2. Search Field
            Padding(
              padding: EdgeInsets.fromLTRB(isMobile ? 14 : 22, 10, isMobile ? 14 : 22, 8),
              child: SizedBox(
                height: 42,
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Search customers...',
                    hintStyle: TextStyle(
                      color: AppColors.isDark ? const Color(0xFF94A3B8) : const Color(0xFF888888),
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(LucideIcons.search, size: 16, color: AppColors.isDark ? const Color(0xFF94A3B8) : const Color(0xFF888888)),
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.primary)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
              ),
            ),

            // 3. Customers Grid
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.searchX, color: AppColors.textMuted, size: 40),
                          SizedBox(height: 10),
                          Text('No customers found', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: EdgeInsets.fromLTRB(isMobile ? 14 : 22, 4, isMobile ? 14 : 22, 20),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossCount,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                        mainAxisExtent: 225,
                      ),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final c = list[i];
                        final pending = c['pending'] as int;
                        final done = c['done'] as int;
                        final total = pending + done;
                        final progressVal = total == 0 ? 0.0 : (done / total);
                        final progressPercentStr = '${(progressVal * 100).toInt()}%';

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
                                // Card Top Padding / Header
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                                  child: Row(
                                    children: [
                                      // Avatar frame
                                      CircleAvatar(
                                        radius: 20,
                                        backgroundColor: AppColors.background,
                                        child: Icon(LucideIcons.user, color: AppColors.textSecondary, size: 18),
                                      ),
                                      const SizedBox(width: 12),
                                      // Name & Phone details
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              c['name'].toString(),
                                              style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 14),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              c['email']?.toString() ?? 'No email added',
                                              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '+91 ${c['phone']}',
                                              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          GestureDetector(
                                            onTap: () => _showCustomerForm(customer: c, index: i),
                                            child: Container(
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(color: AppColors.border),
                                              ),
                                              alignment: Alignment.center,
                                              child: Icon(LucideIcons.pencil, size: 11, color: AppColors.textSecondary),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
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
                                                  title: Text('Delete Customer',
                                                      style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
                                                  content: Text('Are you sure you want to delete ${c['name']}?',
                                                      style: TextStyle(color: AppColors.textSecondary)),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.pop(ctx),
                                                      child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                                                    ),
                                                    ElevatedButton(
                                                      onPressed: () {
                                                        Navigator.pop(ctx);
                                                        _deleteCustomer(c['phone'].toString(), i);
                                                      },
                                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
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
                                                border: Border.all(color: AppColors.border),
                                              ),
                                              alignment: Alignment.center,
                                              child: Icon(LucideIcons.trash2, size: 11, color: AppColors.red),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                // Metrics Row (PENDING, DONE, PROGRESS)
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => CustomerHistoryPage(
                                                customerName: c['name'].toString(),
                                                pending: pending,
                                                done: done,
                                                initialStatus: 'Pending',
                                              ),
                                            ),
                                          ),
                                          child: _metricBox('PENDING', pending.toString(), clickable: true),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: GestureDetector(
                                          onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => CustomerHistoryPage(
                                                customerName: c['name'].toString(),
                                                pending: pending,
                                                done: done,
                                                initialStatus: 'Completed',
                                              ),
                                            ),
                                          ),
                                          child: _metricBox('DONE', done.toString(), clickable: true),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: _metricBox('PROGRESS', progressPercentStr)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Progress Indicator row
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Column(
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text('COMPLETION', style: TextStyle(color: AppColors.textSecondary, fontSize: 8, fontWeight: FontWeight.bold)),
                                          Text('$done/$total', style: TextStyle(color: AppColors.textSecondary, fontSize: 9)),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: progressVal,
                                          minHeight: 4,
                                          backgroundColor: AppColors.background,
                                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.textPrimary),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Spacer(),

                                // Bottom action buttons
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border(top: BorderSide(color: AppColors.border)),
                                  ),
                                  child: Row(
                                    children: [
                                      // Call Button
                                      Expanded(
                                        child: InkWell(
                                          onTap: () => _snack('Calling ${c['name']}...'),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(LucideIcons.phone, size: 13, color: AppColors.textSecondary),
                                                SizedBox(width: 6),
                                                Text('Call', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(width: 1, height: 36, color: AppColors.border),
                                      // Chat Button
                                      Expanded(
                                        child: InkWell(
                                          onTap: () => _snack('Opening WhatsApp Chat...'),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(LucideIcons.messageCircle, size: 13, color: AppColors.textSecondary),
                                                SizedBox(width: 6),
                                                Text('Chat', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      // History Button
                                      Expanded(
                                        child: InkWell(
                                          onTap: () {
                                             Navigator.push(
                                               context,
                                               MaterialPageRoute(
                                                 builder: (_) => CustomerHistoryPage(
                                                   customerName: c['name'].toString(),
                                                   pending: pending,
                                                   done: done,
                                                 ),
                                               ),
                                             );
                                           },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF6B5B47),
                                            ),
                                            child: const Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(LucideIcons.history, size: 13, color: Colors.white),
                                                SizedBox(width: 6),
                                                Text('History', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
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
          ]),
        ),
      );
    });
  }

  Widget _metricBox(String label, String value, {bool clickable = false}) {
    return MouseRegion(
      cursor: clickable ? SystemMouseCursors.click : MouseCursor.defer,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: clickable ? AppColors.border : AppColors.borderLight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: clickable ? AppColors.primary : AppColors.textSecondary,
                fontSize: 8,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Customer History Page
// ────────────────────────────────────────────────────────────────────────────
class CustomerHistoryPage extends StatefulWidget {
  final String customerName;
  final int pending;
  final int done;
  final String initialStatus;

  const CustomerHistoryPage({
    super.key,
    required this.customerName,
    required this.pending,
    required this.done,
    this.initialStatus = 'Completed',
  });

  @override
  State<CustomerHistoryPage> createState() => _CustomerHistoryPageState();
}

class _CustomerHistoryPageState extends State<CustomerHistoryPage> {
  late String _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus;
  }
  DateTime? _startDate;
  DateTime? _endDate;

  final List<Map<String, dynamic>> _allRepairs = [
    {'title': 'Hp intel i5 board issues', 'date': '17 Aug 2025, 02:53 AM', 'amount': '₹0.00', 'status': 'Completed'},
    {'title': 'Zhebstar monitor no display', 'date': '29 Aug 2025, 10:50 AM', 'amount': '₹0.00', 'status': 'Completed'},
    {'title': 'Dell desktop', 'date': '24 Jul 2025, 06:09 AM', 'amount': '₹0.00', 'status': 'Completed'},
    {'title': 'Foxin monitor', 'date': '19 Jul 2025, 06:05 AM', 'amount': '₹0.00', 'status': 'Completed'},
    {'title': 'Samsung phone screen crack', 'date': '10 Jun 2025, 11:00 AM', 'amount': '₹1500.00', 'status': 'Pending'},
    {'title': 'HP laptop keyboard fix', 'date': '05 Jun 2025, 09:30 AM', 'amount': '₹800.00', 'status': 'Working'},
    {'title': 'Lenovo charger port', 'date': '01 Jun 2025, 03:00 PM', 'amount': '₹600.00', 'status': 'Dispatched'},
  ];

  List<Map<String, dynamic>> get _filtered {
    if (_selectedStatus == 'All') return _allRepairs;
    return _allRepairs.where((r) => r['status'] == _selectedStatus).toList();
  }

  int get _pendingCount => _allRepairs.where((r) => r['status'] == 'Pending').length;
  int get _workingCount => _allRepairs.where((r) => r['status'] == 'Working').length;
  int get _completedCount => _allRepairs.where((r) => r['status'] == 'Completed').length;
  int get _dispatchedCount => _allRepairs.where((r) => r['status'] == 'Dispatched').length;

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending': return const Color(0xFFF59E0B);
      case 'Working': return const Color(0xFF3B82F6);
      case 'Completed': return const Color(0xFF10B981);
      case 'Dispatched': return const Color(0xFF8B5CF6);
      default: return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 650;
            final hPad = isMobile ? 14.0 : 22.0;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──────────────────────────────────────────────
                Container(
                  padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'History',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Repair timeline and activity for ${widget.customerName}.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4A3B32),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.arrowLeft, size: 13, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(
                                isMobile ? 'Back' : 'Back to Customers',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Scrollable body ──────────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(hPad),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Status Tabs ──────────────────────────────────
                        Row(
                          children: [
                            _statusTab('Pending', _pendingCount, isMobile),
                            const SizedBox(width: 8),
                            _statusTab('Working', _workingCount, isMobile),
                            const SizedBox(width: 8),
                            _statusTab('Completed', _completedCount, isMobile),
                            const SizedBox(width: 8),
                            _statusTab('Dispatched', _dispatchedCount, isMobile),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // ── Filter Row ───────────────────────────────────
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.end,
                            children: [
                              _datePicker('Start Date', _startDate, (d) => setState(() => _startDate = d)),
                              _datePicker('End Date', _endDate, (d) => setState(() => _endDate = d)),
                              _statusDropdown(),
                              GestureDetector(
                                onTap: () => setState(() {}),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4A3B32),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(LucideIcons.filter, size: 13, color: Colors.white),
                                      const SizedBox(width: 6),
                                      const Text('Filter', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // ── Repair List ──────────────────────────────────
                        ..._filtered.map((repair) => _repairCard(repair)),

                        if (_filtered.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Column(
                                children: [
                                  Icon(LucideIcons.clipboardX, size: 40, color: AppColors.textMuted),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No repairs with status "$_selectedStatus"',
                                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _statusTab(String label, int count, bool isMobile) {
    final isSelected = _selectedStatus == label;
    final color = _statusColor(label);
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedStatus = label),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: isMobile ? 10 : 14),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : AppColors.border,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: isMobile ? 18 : 22,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? color : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: isMobile ? 9 : 11,
                  color: isSelected ? color : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _repairCard(Map<String, dynamic> repair) {
    final status = repair['status'] as String;
    final color = _statusColor(status);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  repair['title'],
                  style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Text(
                  '${repair['date']}  ${repair['amount']}',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(status, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.isDark ? const Color(0xFF1E293B) : AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(LucideIcons.eye, size: 14, color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datePicker(String label, DateTime? date, Function(DateTime) onPicked) {
    final display = date == null
        ? 'mm/dd/yyyy'
        : '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        );
        if (picked != null) onPicked(picked);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  display,
                  style: TextStyle(
                    color: date == null ? AppColors.textSecondary : AppColors.textPrimary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(LucideIcons.calendar, size: 12, color: AppColors.textSecondary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusDropdown() {
    const statuses = ['All', 'Pending', 'Working', 'Completed', 'Dispatched'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Status', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: statuses.contains(_selectedStatus) ? _selectedStatus : 'Completed',
              isDense: true,
              dropdownColor: AppColors.cardBackground,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
              icon: Icon(LucideIcons.chevronDown, size: 13, color: AppColors.textSecondary),
              onChanged: (v) => setState(() => _selectedStatus = v!),
              items: statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
