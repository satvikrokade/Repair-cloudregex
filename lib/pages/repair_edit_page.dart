import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class RepairEditPage extends StatefulWidget {
  final Repair repair;
  final VoidCallback? onUpdate;
  const RepairEditPage({super.key, required this.repair, this.onUpdate});

  @override
  State<RepairEditPage> createState() => _RepairEditPageState();
}

class _RepairEditPageState extends State<RepairEditPage> {
  late TextEditingController _titleCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _vehicleCtrl;
  late String _fuelType;
  late String _customer;
  late String _assignedTo;
  late String _statusStr;
  late String _entryDate;
  late String _deliveryDate;
  late String _expectedDate;

  final List<String> _customers = ['SHREE ENTERPRISES', 'Randhir G', 'Anil kayegude', 'Ganesh t', 'OM Humbare', 'Praveen jagatap', 'Priya Sharma', 'Rajesh Kumar'];
  List<String> get _employees => AppStore.activeEmployeeNames;
  final List<String> _statuses = ['Pending', 'Working', 'Completed', 'Dispatched'];

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.repair.issue);
    _priceCtrl = TextEditingController(text: widget.repair.amount.toStringAsFixed(2));
    _descCtrl = TextEditingController(text: '0'); // Matches screenshot placeholder/default description
    _vehicleCtrl = TextEditingController(text: widget.repair.bikeVehicleNo ?? '');
    _fuelType = widget.repair.fuelType ?? 'Petrol';
    _customer = _customers.contains(widget.repair.customer) ? widget.repair.customer : _customers.first;
    _assignedTo = _employees.contains(widget.repair.assignedTo) ? widget.repair.assignedTo : _employees.first;
    _statusStr = _statusToLabel(widget.repair.status);
    _entryDate = widget.repair.entryDate;
    _deliveryDate = widget.repair.deliveryDate;
    _expectedDate = widget.repair.expected;
  }

  String _statusToLabel(RepairStatus status) {
    switch (status) {
      case RepairStatus.pending:    return 'Pending';
      case RepairStatus.working:    return 'Working';
      case RepairStatus.completed:  return 'Completed';
      case RepairStatus.dispatched: return 'Dispatched';
    }
  }

  RepairStatus _labelToStatus(String label) {
    switch (label) {
      case 'Pending':    return RepairStatus.pending;
      case 'Working':    return RepairStatus.working;
      case 'Completed':  return RepairStatus.completed;
      case 'Dispatched': return RepairStatus.dispatched;
      default:           return RepairStatus.pending;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
    _descCtrl.dispose();
    _vehicleCtrl.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, String current, Function(String) onSelected) async {
    // A simplified simulated date picker for standard web/mobile
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
      final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final formatted = '${picked.day} ${months[picked.month-1]} ${picked.year}';
      setState(() => onSelected(formatted));
    }
  }

  Future<void> _save() async {
    // Update the Repair fields via API
    final updatedRepair = Repair(
      id: widget.repair.id,
      customer: _customer,
      issue: _titleCtrl.text,
      amount: double.tryParse(_priceCtrl.text) ?? 0.0,
      status: _labelToStatus(_statusStr),
      assignedTo: _assignedTo,
      entryDate: _entryDate,
      expected: _expectedDate,
      deliveryDate: _deliveryDate,
      progress: widget.repair.progress,
      bikeVehicleNo: _vehicleCtrl.text.trim().isEmpty ? null : _vehicleCtrl.text.trim(),
      fuelType: _fuelType,
    );

    final result = await ApiService.updateRepair(updatedRepair);
    if (result != null) {
      widget.repair.status = result.status;
      widget.repair.issue = result.issue;
      widget.repair.customer = result.customer;
      widget.repair.amount = result.amount;
      widget.repair.assignedTo = result.assignedTo;
      widget.repair.entryDate = result.entryDate;
      widget.repair.deliveryDate = result.deliveryDate;
      widget.repair.expected = result.expected;
      widget.repair.bikeVehicleNo = result.bikeVehicleNo;
      widget.repair.fuelType = result.fuelType;

      // Log this action to the shared audit log
      AppStore.addLog(
        action: 'REPAIR_UPDATE',
        details: "Updated repair #${widget.repair.id} — '${widget.repair.issue}' assigned to ${widget.repair.assignedTo}.",
      );

      widget.onUpdate?.call();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Repair updated successfully!'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.border)),
        ));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Failed to update repair'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.border)),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 900;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header with Breadcrumbs & Action Button
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Repair Edit',
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('Repairs', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 6),
                                  child: Text('/', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                ),
                                Text('Edit Repair', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Repairs List Button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(LucideIcons.list, size: 14, color: Colors.white),
                              SizedBox(width: 6),
                              Text('Repairs List', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // 2. Input Fields Column / Grid
                  isMobile
                      ? Column(
                          children: _buildFields(isMobile),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: Column(children: _buildLeftFields())),
                            const SizedBox(width: 24),
                            Expanded(child: Column(children: _buildRightFields())),
                          ],
                        ),
                  const SizedBox(height: 24),

                  // 3. Repair Images Upload & Thumbnails Card
                  _FormCard(
                    title: 'Repair Images',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag & Drop Area
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border, style: BorderStyle.solid), // Border styling matching drag-drop
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(LucideIcons.uploadCloud, color: AppColors.textSecondary, size: 36),
                              SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Drag & Drop your images here or ', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                  Text('Browse', style: TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              SizedBox(height: 6),
                              Text('Supports PNG, JPG, JPEG, GIF', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Current Image Thumbnail
                        Container(
                          width: 150,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          alignment: Alignment.center,
                          child: Stack(
                            children: [
                              Center(
                                child: Text(
                                  'Repair Image',
                                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 4. Additional Issues Card
                  _FormCard(
                    title: 'Additional Issues',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _AddBtn(label: '+ Add Issue', onTap: () {}),
                        Text('Total: ₹ 0/-', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 5. Required Parts Card
                  _FormCard(
                    title: 'Required Parts',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _AddBtn(label: '+ Add Part', onTap: () {}),
                        Text('Total Margin: ₹ 0.00/-', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 6. Repair Description Card
                  _FormCard(
                    title: 'Repair Description',
                    child: TextFormField(
                      controller: _descCtrl,
                      maxLines: 4,
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.primary)),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 7. Update Repair Button at bottom
                  Center(
                    child: GestureDetector(
                      onTap: _save,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Update Repair',
                          style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildLeftFields() {
    return [
      _buildTextField('Repair Title', _titleCtrl),
      const SizedBox(height: 16),
      _buildCustomerDropdown(),
      const SizedBox(height: 16),
      _buildTextField('Repair Price', _priceCtrl, isNumeric: true),
      const SizedBox(height: 16),
      _buildDropdownField('Assigned To', _assignedTo, _employees, (v) => setState(() => _assignedTo = v!)),
      const SizedBox(height: 16),
      _buildTextField('Bike/Vehicle No.', _vehicleCtrl),
      const SizedBox(height: 16),
      _buildDropdownField('Fuel Type', _fuelType, ['Petrol', 'Diesel', 'CNG', 'Electric'], (v) => setState(() => _fuelType = v!)),
    ];
  }

  List<Widget> _buildRightFields() {
    return [
      _buildDatePickerField('Entry Date', _entryDate, (val) => _entryDate = val),
      const SizedBox(height: 16),
      _buildDatePickerField('Delivery Date', _deliveryDate, (val) => _deliveryDate = val),
      const SizedBox(height: 16),
      _buildDatePickerField('Expected Delivery Date', _expectedDate, (val) => _expectedDate = val),
      const SizedBox(height: 16),
      _buildDropdownField('Status', _statusStr, _statuses, (v) => setState(() => _statusStr = v!)),
    ];
  }

  List<Widget> _buildFields(bool isMobile) {
    return [
      ..._buildLeftFields(),
      const SizedBox(height: 16),
      ..._buildRightFields(),
    ];
  }

  Widget _buildTextField(String label, TextEditingController ctrl, {bool isNumeric = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.cardBackground,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.primary)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isExpanded: true,
              dropdownColor: AppColors.cardBackground,
              icon: Icon(LucideIcons.chevronDown, size: 14, color: AppColors.textSecondary),
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerField(String label, String value, Function(String) onSelected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => _selectDate(context, value, (formatted) {
            setState(() => onSelected(formatted));
          }),
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                  ),
                ),
                Icon(LucideIcons.calendar, size: 14, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Customer', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(LucideIcons.plus, size: 10, color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _customer,
              isExpanded: true,
              dropdownColor: AppColors.cardBackground,
              icon: Icon(LucideIcons.chevronDown, size: 14, color: AppColors.textSecondary),
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
              items: _customers.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _customer = v!),
            ),
          ),
        ),
      ],
    );
  }
}

class _FormCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _FormCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _AddBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _AddBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
