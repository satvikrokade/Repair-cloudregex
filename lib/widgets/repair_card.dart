import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../core/theme.dart';
import '../pages/repair_details_page.dart';
import '../pages/repair_edit_page.dart';

class RepairCard extends StatefulWidget {
  final Repair repair;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onUpdate;
  const RepairCard({super.key, required this.repair, this.onDelete, this.onEdit, this.onUpdate});
  @override
  State<RepairCard> createState() => _RepairCardState();
}

class _RepairCardState extends State<RepairCard> {
  bool _hovered = false;

  Color _statusColor() {
    switch (widget.repair.status) {
      case RepairStatus.pending:    return const Color(0xFF6B5B47); // Pending Accent
      case RepairStatus.working:    return const Color(0xFF0284C7); // Success Status (Blue)
      case RepairStatus.completed:  return const Color(0xFF10B981); // Green
      case RepairStatus.dispatched: return const Color(0xFF0EA5E9); // Primary Accent (Blue)
    }
  }

  String _statusLabel() {
    switch (widget.repair.status) {
      case RepairStatus.pending:    return 'PENDING';
      case RepairStatus.working:    return 'WORKING';
      case RepairStatus.completed:  return 'COMPLETED';
      case RepairStatus.dispatched: return 'DISPATCHED';
    }
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: AppColors.cardBackground,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.border)),
    duration: const Duration(seconds: 2),
  ));

  void _viewDialog() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RepairDetailsPage(
          repair: widget.repair,
          onUpdate: () {
            if (mounted) setState(() {});
            widget.onUpdate?.call();
          },
        ),
      ),
    );
    if (mounted) setState(() {});
    widget.onUpdate?.call();
  }

  void _editPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RepairEditPage(
          repair: widget.repair,
          onUpdate: () {
            if (mounted) setState(() {});
            widget.onUpdate?.call();
          },
        ),
      ),
    );
    if (mounted) setState(() {});
    widget.onUpdate?.call();
  }

  void _showDispatchDialog() {
    final notesCtrl = TextEditingController(text: widget.repair.dispatchNotes ?? '');
    DateTime dispatchDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) {
          String fmtDate(DateTime d) =>
              '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}/${d.year}';

          return Dialog(
            backgroundColor: AppColors.cardBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: AppColors.border),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dispatch Description',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Dispatch Date
                    Text(
                      'Dispatch Date',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: dispatchDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null) setDialog(() => dispatchDate = picked);
                      },
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                fmtDate(dispatchDate),
                                style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                              ),
                            ),
                            Icon(LucideIcons.calendar, size: 16, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Notes
                    Text(
                      'Notes',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: notesCtrl,
                      maxLines: 3,
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.background,
                            foregroundColor: AppColors.textPrimary,
                            elevation: 0,
                            side: BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: const Text('Cancel', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 14),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              widget.repair.dispatchNotes = notesCtrl.text;
                              widget.repair.status = RepairStatus.dispatched;
                              widget.repair.progress = 100.0;
                            });
                            widget.onUpdate?.call();
                            Navigator.pop(ctx);
                            _snack('Repair #${widget.repair.id} dispatched successfully!');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4A3B32),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          ),
                          child: const Text(
                            'Save & Dispatch',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _deleteDialog() => showDialog(context: context, builder: (ctx) => AlertDialog(
    backgroundColor: AppColors.cardBackground,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AppColors.border)),
    title: Text('Delete Repair', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
    content: Text('Delete Repair #${widget.repair.id}?', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: TextStyle(color: AppColors.textSecondary))),
      ElevatedButton(onPressed: () { Navigator.pop(ctx); widget.onDelete?.call(); }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.red), child: const Text('Delete')),
    ],
  ));

  Color _progressColor(Color sc) {
    if (widget.repair.status == RepairStatus.pending) {
      return const Color(0xFFCBD5E1); // Light Gray
    }
    return sc;
  }

  @override
  Widget build(BuildContext context) {
    final sc = _statusColor();
    final pc = _progressColor(sc);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.cardBackgroundHover : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _hovered ? AppColors.border : AppColors.borderLight),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Badge(label: _statusLabel(), color: sc),
            const SizedBox(width: 8),
            Expanded(child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('REPAIR #${widget.repair.id}', style: TextStyle(color: AppColors.textMuted, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5), overflow: TextOverflow.ellipsis),
            )),
            const SizedBox(width: 4),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('AMOUNT', style: TextStyle(color: AppColors.textSecondary, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 1.0)),
              const SizedBox(height: 2),
              Text('₹${widget.repair.amount.toStringAsFixed(2)}', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
          ]),
          const SizedBox(height: 6),
          Text(widget.repair.issue, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(widget.repair.customer, style: TextStyle(color: AppColors.textSecondary, fontSize: 14), overflow: TextOverflow.ellipsis, maxLines: 1),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _InfoBox('ASSIGNED TO', widget.repair.assignedTo)),
            const SizedBox(width: 10),
            Expanded(child: _InfoBox('EXPECTED', widget.repair.expected)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: _InfoBox('ENTRY DATE', widget.repair.entryDate)),
            const SizedBox(width: 10),
            Expanded(child: _InfoBox('DELIVERY', widget.repair.deliveryDate)),
          ]),
          if (widget.repair.bikeVehicleNo != null || widget.repair.fuelType != null) ...[
            const SizedBox(height: 6),
            Row(children: [
              if (widget.repair.bikeVehicleNo != null)
                Expanded(child: _InfoBox('VEHICLE NO.', widget.repair.bikeVehicleNo!)),
              if (widget.repair.bikeVehicleNo != null && widget.repair.fuelType != null)
                const SizedBox(width: 10),
              if (widget.repair.fuelType != null)
                Expanded(child: _InfoBox('FUEL TYPE', widget.repair.fuelType!)),
            ]),
          ],
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.borderLight)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('PROGRESS', style: TextStyle(color: AppColors.textSecondary, fontSize: 9, letterSpacing: 0.8, fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('${widget.repair.progress.toInt()}%', style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w600, fontSize: 10)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(
                value: widget.repair.progress / 100, minHeight: 4,
                backgroundColor: AppColors.borderLight, valueColor: AlwaysStoppedAnimation<Color>(pc),
              )),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            _ActBtn(LucideIcons.phone, AppColors.textSecondary, () => _snack('Calling ${widget.repair.customer}...')),
            const SizedBox(width: 8),
            _ActBtn(LucideIcons.messageCircle, AppColors.textSecondary, () => _snack('Opening WhatsApp...')),
            const Spacer(),
            _ActBtn(LucideIcons.eye, AppColors.textSecondary, _viewDialog),
            const SizedBox(width: 8),
            _ActBtn(LucideIcons.pencil, AppColors.textSecondary, _editPage),
            const SizedBox(width: 8),
            _ActBtn(LucideIcons.trash2, AppColors.textSecondary, _deleteDialog),
            const SizedBox(width: 8),
            widget.repair.status == RepairStatus.pending 
              ? _ActBtn(LucideIcons.truck, Colors.white, _showDispatchDialog, bg: const Color(0xFF332C23), border: const Color(0xFF4D4133))
              : _ActBtn(LucideIcons.check, AppColors.textSecondary, () {}, bg: const Color(0xFF1E293B)),
          ]),
        ]),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label; final Color color;
  const _Badge({required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withOpacity(0.5))),
    child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
  );
}

class _InfoBox extends StatelessWidget {
  final String label, value;
  const _InfoBox(this.label, this.value);
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.borderLight)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 9, letterSpacing: 0.8, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis, maxLines: 1),
    ]),
  );
}

class _ActBtn extends StatefulWidget {
  final IconData icon; final Color color; final Color? bg; final Color? border; final VoidCallback onTap;
  const _ActBtn(this.icon, this.color, this.onTap, {this.bg, this.border});
  @override
  State<_ActBtn> createState() => _ActBtnState();
}

class _ActBtnState extends State<_ActBtn> {
  bool _hov = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hov = true),
    onExit: (_) => setState(() => _hov = false),
    child: GestureDetector(
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: _hov ? (widget.bg ?? AppColors.border).withOpacity(0.8) : (widget.bg ?? AppColors.background),
          shape: BoxShape.circle,
          border: Border.all(color: widget.border ?? AppColors.borderLight),
        ),
        child: Icon(widget.icon, size: 14, color: _hov ? Colors.white : widget.color),
      ),
    ),
  );
}


