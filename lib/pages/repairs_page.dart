import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/repair_card.dart';
import '../services/api_service.dart';

class RepairsPage extends StatefulWidget {
  const RepairsPage({super.key});
  @override
  State<RepairsPage> createState() => _RepairsPageState();
}

class _RepairsPageState extends State<RepairsPage> {
  final _searchCtrl = TextEditingController();
  final _customerCtrl = TextEditingController(text: 'All Customers');
  final _employeeCtrl = TextEditingController(text: 'All Employees');
  final _vehicleCtrl = TextEditingController();
  String _status = 'All Statuses';
  String _employee = 'All Employees';
  String _customer = 'All Customers';
  String _fuelType = 'All Fuel Types';
  DateTime? _startDate;
  DateTime? _endDate;
  late List<Repair> _repairs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _repairs = List.from(AppData.allRepairs);
    _loadRepairs();
  }

  Future<void> _loadRepairs() async {
    setState(() => _isLoading = true);
    try {
      final list = await ApiService.getRepairs();
      setState(() {
        _repairs = list;
      });
    } catch (_) {}
    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _customerCtrl.dispose();
    _employeeCtrl.dispose();
    _vehicleCtrl.dispose();
    super.dispose();
  }

  List<Repair> get _filtered => _repairs.where((r) {
    final q = _searchCtrl.text.toLowerCase();
    final ms = q.isEmpty || r.issue.toLowerCase().contains(q) || r.customer.toLowerCase().contains(q) || r.id.contains(q);
    final mst = _status == 'All Statuses' || r.status.name.toLowerCase() == _status.toLowerCase();
    final me = _employee == 'All Employees' || _employee.trim().isEmpty || r.assignedTo.toLowerCase() == _employee.toLowerCase();
    final mc = _customer == 'All Customers' || _customer.trim().isEmpty || r.customer.toLowerCase() == _customer.toLowerCase();
    final mv = _vehicleCtrl.text.isEmpty || (r.bikeVehicleNo != null && r.bikeVehicleNo!.toLowerCase().contains(_vehicleCtrl.text.toLowerCase()));
    final mf = _fuelType == 'All Fuel Types' || (r.fuelType != null && r.fuelType!.toLowerCase() == _fuelType.toLowerCase());
    
    bool mDate = true;
    if (_startDate != null || _endDate != null) {
      try {
        final parsed = _parseDate(r.entryDate);
        if (parsed != null) {
          if (_startDate != null && parsed.isBefore(_startDate!)) mDate = false;
          if (_endDate != null && parsed.isAfter(_endDate!.add(const Duration(days: 1)))) mDate = false;
        }
      } catch (_) {}
    }
    return ms && mst && me && mc && mv && mf && mDate;
  }).toList();

  DateTime? _parseDate(String dateStr) {
    try {
      final clean = dateStr.split(',').first.trim();
      final parts = clean.split(' ');
      if (parts.length >= 3) {
        final day = int.parse(parts[0]);
        final monthStr = parts[1].toLowerCase();
        final year = int.parse(parts[2]);
        
        final months = ['jan','feb','mar','apr','may','jun','jul','aug','sep','oct','nov','dec'];
        final month = months.indexOf(monthStr.substring(0, 3)) + 1;
        if (month > 0) {
          return DateTime(year, month, day);
        }
      }
    } catch (_) {}
    return null;
  }

  String _formatDateShort(DateTime d) {
    return '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  List<String> get _employees => ['All Employees', ...{...AppData.allRepairs.map((r) => r.assignedTo)}];
  List<String> get _customers => ['All Customers', ...{...AppData.allRepairs.map((r) => r.customer)}];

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

  void _delete(String id) async {
    final success = await ApiService.deleteRepair(id);
    if (success) {
      setState(() {
        _repairs.removeWhere((r) => r.id == id);
        AppData.allRepairs.removeWhere((r) => r.id == id);
      });
      _snack('Repair deleted successfully');
    } else {
      _snack('Failed to delete repair');
    }
  }

  void _showCreate() => showDialog(
        context: context,
        builder: (_) => _CreateDialog(
          onCreated: (r) async {
            final created = await ApiService.createRepair(r);
            if (created != null) {
              setState(() {
                _repairs.insert(0, created);
                AppData.allRepairs.insert(0, created);
              });
              _snack('Repair created successfully');
            } else {
              _snack('Failed to create repair');
            }
          },
        ),
      );

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          Future<void> pickDate(bool isStart) async {
            final picked = await showDatePicker(
              context: ctx,
              initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) {
              setState(() {
                if (isStart) {
                  _startDate = picked;
                } else {
                  _endDate = picked;
                }
              });
              setSheet(() {});
            }
          }

          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Filters', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _status = 'All Statuses';
                            _employee = 'All Employees';
                            _customer = 'All Customers';
                            _customerCtrl.text = 'All Customers';
                            _employeeCtrl.text = 'All Employees';
                            _vehicleCtrl.clear();
                            _fuelType = 'All Fuel Types';
                            _startDate = null;
                            _endDate = null;
                          });
                          setSheet(() {});
                        },
                        child: Text('Reset', style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 14),
                      GestureDetector(onTap: () => Navigator.pop(ctx), child: Icon(LucideIcons.x, size: 18, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  
                  // Row 1: Status (Dropdown) & Employee (TypeAhead)
                  Row(
                    children: [
                      Expanded(
                        child: _FilterDrop(
                          LucideIcons.info,
                          _status,
                          ['All Statuses','Pending','Working','Completed','Dispatched'],
                          (v) {
                            setState(() => _status = v!);
                            setSheet(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FilterTypeAhead(
                          icon: LucideIcons.users,
                          label: 'Employee',
                          controller: _employeeCtrl,
                          items: _employees,
                          onSelected: (v) {
                            setState(() => _employee = v);
                            setSheet(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Row 2: Customer (TypeAhead, full width)
                  _FilterTypeAhead(
                    icon: LucideIcons.user,
                    label: 'Customer',
                    controller: _customerCtrl,
                    items: _customers,
                    onSelected: (v) {
                      setState(() => _customer = v);
                      setSheet(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  
                  // Row 3: Start Date & End Date Calendar Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _DateBtn(
                          LucideIcons.calendar,
                          _startDate == null ? '01/01/2026' : _formatDateShort(_startDate!),
                          () => pickDate(true),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _DateBtn(
                          LucideIcons.calendar,
                          _endDate == null ? '12/31/2026' : _formatDateShort(_endDate!),
                          () => pickDate(false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Row 4: Bike/Vehicle No & Fuel Type
                  Row(
                    children: [
                      Expanded(
                        child: _FilterTextField(
                          hintText: 'Bike/Vehicle No.',
                          controller: _vehicleCtrl,
                          onChanged: (v) {
                            setState(() {});
                            setSheet(() {});
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _FilterDropNoIcon(
                          _fuelType,
                          ['All Fuel Types', 'Petrol', 'Diesel', 'CNG', 'Electric'],
                          (v) {
                            setState(() => _fuelType = v!);
                            setSheet(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isMobile = constraints.maxWidth < 650;
      final filtered = _filtered;

      return Scaffold(
        backgroundColor: AppColors.background,
        body: Column(children: [
          // Header
          Padding(
            padding: EdgeInsets.fromLTRB(isMobile ? 14 : 22, 12, isMobile ? 14 : 22, 10),
            child: isMobile
              ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Repairs List', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  const SizedBox(height: 4),
                  Text('Monitor active, completed, and dispatched repairs.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: _ActionBtn(LucideIcons.trash2, 'Trashed', isPrimary: false, onTap: () {})),
                    const SizedBox(width: 12),
                    Expanded(child: _ActionBtn(LucideIcons.plus, 'Create', isPrimary: true, onTap: _showCreate)),
                  ]),
                ])
              : Row(children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Repairs List', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    SizedBox(height: 4),
                    Text('Monitor active, completed, and dispatched repairs.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  ]),
                  const Spacer(),
                  _ActionBtn(LucideIcons.trash2, 'Trashed', isPrimary: false, onTap: () {}),
                  const SizedBox(width: 12),
                  _ActionBtn(LucideIcons.plus, 'Create', isPrimary: true, onTap: _showCreate),
                ]),
          ),

          // Search + Filter button row
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 14 : 22),
            child: Row(
              children: [
                Expanded(child: _SearchField(_searchCtrl, () => setState(() {}))),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _showFilterSheet,
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.slidersHorizontal, size: 15, color: AppColors.textSecondary),
                        const SizedBox(width: 7),
                        Text('Filter', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),


          Padding(
            padding: EdgeInsets.fromLTRB(isMobile ? 14 : 22, 10, isMobile ? 14 : 22, 6),
            child: Align(alignment: Alignment.centerLeft, child: Text('${filtered.length} repair${filtered.length != 1 ? "s" : ""} found', style: TextStyle(color: AppColors.textSecondary, fontSize: 11))),
          ),

          Expanded(
            child: filtered.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(LucideIcons.searchX, color: AppColors.textMuted, size: 40),
                  SizedBox(height: 10),
                  Text('No repairs found', style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                ]))
              : GridView.builder(
                  padding: EdgeInsets.fromLTRB(isMobile ? 14 : 22, 8, isMobile ? 14 : 22, 16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isMobile ? 1 : 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: isMobile ? 445 : 425,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => RepairCard(
                    repair: filtered[i],
                    onDelete: () => _delete(filtered[i].id),
                    onUpdate: () => setState(() {}),
                  ),
                ),
          ),
        ]),
      );
    });
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController ctrl;
  final VoidCallback onChange;
  const _SearchField(this.ctrl, this.onChange);
  @override
  Widget build(BuildContext context) => SizedBox(height: 44, child: TextField(
    controller: ctrl, onChanged: (_) => onChange(),
    style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
    decoration: InputDecoration(
      hintText: 'Search repairs...',
      hintStyle: TextStyle(
        color: AppColors.isDark ? const Color(0xFF94A3B8) : const Color(0xFF888888),
        fontSize: 14,
      ),
      prefixIcon: Icon(LucideIcons.search, size: 18, color: AppColors.isDark ? const Color(0xFF94A3B8) : const Color(0xFF888888)),
      filled: true, fillColor: AppColors.cardBackground,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide(color: AppColors.primary)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
    ),
  ));
}

class _FilterDrop extends StatelessWidget {
  final IconData icon;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _FilterDrop(this.icon, this.value, this.items, this.onChanged);
  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
    child: Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: DropdownButtonHideUnderline(child: DropdownButton<String>(
            value: items.contains(value) ? value : items.first,
            isExpanded: true,
            dropdownColor: AppColors.cardBackground,
            icon: const SizedBox.shrink(), // No chevron icon to match screenshot
            style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: onChanged,
          )),
        ),
      ],
    ),
  );
}

class _DateBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DateBtn(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: AppColors.cardBackground, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
          Icon(LucideIcons.calendarDays, size: 14, color: AppColors.textSecondary), // Secondary calendar icon on the right
        ],
      ),
    ),
  );
}

class _ActionBtn extends StatelessWidget {
  final IconData icon; 
  final String label; 
  final bool isPrimary; 
  final VoidCallback onTap;
  const _ActionBtn(this.icon, this.label, {required this.isPrimary, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isPrimary ? Colors.white : AppColors.cardBackground, 
        borderRadius: BorderRadius.circular(10),
        border: isPrimary ? null : Border.all(color: AppColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: isPrimary ? Colors.black : Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: isPrimary ? Colors.black : Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    ),
  );
}

// ─── Create Dialog ─────────────────────────────────────────────────────────────
class _CreateDialog extends StatefulWidget {
  final Function(Repair) onCreated;
  const _CreateDialog({required this.onCreated});
  @override
  State<_CreateDialog> createState() => _CreateDialogState();
}

class _CreateDialogState extends State<_CreateDialog> {
  final _issue = TextEditingController();
  final _customer = TextEditingController();
  final _phone = TextEditingController();
  final _amount = TextEditingController(text: '0');
  final _vehicleNo = TextEditingController();
  String _fuelType = 'Petrol';
  String _assignedTo = AppStore.activeEmployeeNames.isNotEmpty ? AppStore.activeEmployeeNames.first : 'Amit';
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _issue.dispose();
    _customer.dispose();
    _phone.dispose();
    _amount.dispose();
    _vehicleNo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sw = MediaQuery.of(context).size.width;
    return Dialog(
      backgroundColor: AppColors.cardBackground,
      insetPadding: EdgeInsets.symmetric(horizontal: sw < 600 ? 16 : 80, vertical: 40),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: AppColors.border)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('Create Repair', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const Spacer(),
            IconButton(icon: Icon(LucideIcons.x, color: AppColors.textSecondary, size: 16), onPressed: () => Navigator.pop(context)),
          ]),
          const SizedBox(height: 16),
          _FField('Issue', _issue, 'e.g. Laptop screen broken', validator: (v) => v!.isEmpty ? 'Required' : null),
          const SizedBox(height: 12),
          _FField('Customer', _customer, 'e.g. Ramesh Kumar', validator: (v) => v!.isEmpty ? 'Required' : null),
          const SizedBox(height: 12),
          _FField('Phone', _phone, 'e.g. 9876543210'),
          const SizedBox(height: 12),
          _FField('Amount (₹)', _amount, '0', keyboard: TextInputType.number),
          const SizedBox(height: 12),
          _FField('Bike/Vehicle No.', _vehicleNo, 'e.g. MH12 AB 1234'),
          const SizedBox(height: 12),
          Text('Fuel Type', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          _Drop(_fuelType, ['Petrol', 'Diesel', 'CNG', 'Electric'], (v) => setState(() => _fuelType = v!)),
          const SizedBox(height: 12),
          Text('Assigned To', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          _Drop(_assignedTo, AppStore.activeEmployeeNames, (v) => setState(() => _assignedTo = v!)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(height: 40, decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)), alignment: Alignment.center, child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
            )),
            const SizedBox(width: 12),
            Expanded(child: GestureDetector(
              onTap: () {
                if (_form.currentState!.validate()) {
                  final now = DateTime.now();
                  const ms = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
                  final ds = '${now.day} ${ms[now.month-1]} ${now.year}';
                  final newRepair = Repair(
                    id: (1300 + AppData.allRepairs.length).toString(),
                    status: RepairStatus.pending, issue: _issue.text, customer: _customer.text,
                    assignedTo: _assignedTo, expected: ds, entryDate: ds, deliveryDate: ds,
                    progress: 0, amount: double.tryParse(_amount.text) ?? 0, phone: _phone.text,
                    bikeVehicleNo: _vehicleNo.text.trim().isEmpty ? null : _vehicleNo.text.trim(),
                    fuelType: _fuelType,
                  );
                  AppStore.addLog(
                    action: 'REPAIR_CREATE',
                    details: "Created repair '${newRepair.issue}' for customer '${newRepair.customer}'.",
                  );
                  widget.onCreated(newRepair);
                  Navigator.pop(context);
                }
              },
              child: Container(height: 40, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)), alignment: Alignment.center, child: const Text('Create', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600))),
            )),
          ]),
        ])),
      ),
    );
  }
}

class _FField extends StatelessWidget {
  final String label, hint;
  final TextEditingController ctrl;
  final String? Function(String?)? validator;
  final TextInputType? keyboard;
  const _FField(this.label, this.ctrl, this.hint, {this.validator, this.keyboard});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
    const SizedBox(height: 5),
    TextFormField(
      controller: ctrl, validator: validator, keyboardType: keyboard,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
      decoration: InputDecoration(
        hintText: hint, hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 13),
        filled: true, fillColor: AppColors.background,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.primary)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
    ),
  ]);
}

class _Drop extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _Drop(this.value, this.items, this.onChanged);
  @override
  Widget build(BuildContext context) => Container(
    height: 38,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(color: AppColors.inputBackground, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
    child: DropdownButtonHideUnderline(child: DropdownButton<String>(
      value: items.contains(value) ? value : items.first,
      isExpanded: true,
      dropdownColor: AppColors.cardBackground,
      icon: Icon(LucideIcons.chevronDown, size: 13, color: AppColors.textSecondary),
      style: TextStyle(color: AppColors.textPrimary, fontSize: 12),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
      onChanged: onChanged,
    )),
  );
}

class _FilterTypeAhead extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;
  final List<String> items;
  final ValueChanged<String> onSelected;

  const _FilterTypeAhead({
    required this.icon,
    required this.label,
    required this.controller,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: TypeAheadField<String>(
        textFieldConfiguration: TextFieldConfiguration(
          controller: controller,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 14, color: AppColors.textSecondary),
            suffixIcon: Icon(LucideIcons.chevronDown, size: 13, color: AppColors.textSecondary),
            hintText: label,
            hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          ),
        ),
        suggestionsCallback: (search) {
          return items
              .where((item) => item.toLowerCase().contains(search.toLowerCase()))
              .toList();
        },
        itemBuilder: (context, item) {
          return ListTile(
            dense: true,
            title: Text(
              item,
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
            ),
          );
        },
        onSuggestionSelected: (suggestion) {
          controller.text = suggestion;
          onSelected(suggestion);
        },
        noItemsFoundBuilder: (context) => Padding(
          padding: const EdgeInsets.all(12),
          child: Text('No results found', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        ),
      ),
    );
  }
}

class _FilterDropNoIcon extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _FilterDropNoIcon(this.value, this.items, this.onChanged);

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Expanded(
          child: DropdownButtonHideUnderline(child: DropdownButton<String>(
            value: items.contains(value) ? value : items.first,
            isExpanded: true,
            dropdownColor: AppColors.cardBackground,
            icon: Icon(LucideIcons.chevronDown, size: 14, color: AppColors.textSecondary),
            style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis))).toList(),
            onChanged: onChanged,
          )),
        ),
      ],
    ),
  );
}

class _FilterTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _FilterTextField({required this.hintText, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.border),
    ),
    child: TextField(
      controller: controller,
      onChanged: onChanged,
      style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500),
        border: InputBorder.none,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
      ),
    ),
  );
}
