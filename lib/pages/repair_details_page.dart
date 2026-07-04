import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';
import '../models/models.dart';
import 'repair_edit_page.dart';

class RepairDetailsPage extends StatefulWidget {
  final Repair repair;
  final VoidCallback? onUpdate; // Callback to notify parent pages to refresh
  const RepairDetailsPage({super.key, required this.repair, this.onUpdate});

  @override
  State<RepairDetailsPage> createState() => _RepairDetailsPageState();
}

class _RepairDetailsPageState extends State<RepairDetailsPage> {
  late RepairStatus _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.repair.status;
  }

  Color _statusColor(RepairStatus status) {
    switch (status) {
      case RepairStatus.pending:    return const Color(0xFF6B5B47);
      case RepairStatus.working:    return const Color(0xFF0284C7);
      case RepairStatus.completed:  return const Color(0xFF10B981);
      case RepairStatus.dispatched: return const Color(0xFF0EA5E9);
    }
  }

  String _statusLabel(RepairStatus status) {
    return status.name.toUpperCase();
  }

  void _changeStatus(RepairStatus status) {
    setState(() {
      _currentStatus = status;
      widget.repair.status = status;
    });
    widget.onUpdate?.call();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Status updated to ${_statusLabel(status)}'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.border)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final sc = _statusColor(_currentStatus);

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
                  // 1. Breadcrumbs & Top Action Bar
                  Row(
                    children: [
                      // Breadcrumb
                      Expanded(
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('Dashboard', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Text('/', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ),
                            Text('Repairs', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Text('/', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ),
                            Text('Details', style: TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      // Top Buttons
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _TopBarBtn(
                            icon: LucideIcons.arrowLeft,
                            label: 'Back',
                            onTap: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 10),
                          _TopBarBtn(
                            icon: LucideIcons.pencil,
                            label: 'Edit',
                            onTap: () async {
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
                              if (mounted) {
                                setState(() {
                                  _currentStatus = widget.repair.status;
                                });
                              }
                              widget.onUpdate?.call();
                            },
                          ),
                          const SizedBox(width: 10),
                          _TopBarBtn(
                            icon: LucideIcons.messageCircle,
                            label: 'Send Invoice',
                            bg: const Color(0xFF6B5B47),
                            textColor: Colors.white,
                            iconColor: Colors.white,
                            onTap: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 2. Badge, Title & Subtitle
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: sc.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: sc.withOpacity(0.5)),
                        ),
                        child: Text(
                          _statusLabel(_currentStatus),
                          style: TextStyle(color: sc, fontSize: 9, fontWeight: FontWeight.w600, letterSpacing: 0.8),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'REPAIR #${widget.repair.id}',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.repair.issue,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Repair tracked for ${widget.repair.customer} and managed by ${widget.repair.assignedTo}.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 24),

                  // 3. Two Columns Layout
                  isMobile
                      ? Column(
                          children: [
                            _buildLeftColumn(),
                            const SizedBox(height: 20),
                            _buildRightColumn(),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 2, child: _buildLeftColumn()),
                            const SizedBox(width: 20),
                            Expanded(flex: 1, child: _buildRightColumn()),
                          ],
                        ),
                  const SizedBox(height: 30),

                  // 4. Status Bar Overlay at the bottom
                  Center(child: _buildStatusBarControl()),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLeftColumn() {
    return Column(
      children: [
        // Overview Card
        _DetailCard(
          title: 'Overview',
          subtitle: 'Core repair information',
          child: GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2.8,
            children: [
              _InfoItem('CUSTOMER', widget.repair.customer),
              _InfoItem('REPAIR PRICE', '₹${widget.repair.amount.toStringAsFixed(2)}'),
              _InfoItem('ASSIGNED TO', widget.repair.assignedTo),
              _InfoItem('ASSIGNED BY', 'Amit'),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Issues & Pricing Card
        _DetailCard(
          title: 'Issues & Pricing',
          subtitle: '0 items',
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                child: Row(
                  children: [
                    Expanded(flex: 1, child: Text('#', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold))),
                    Expanded(flex: 5, child: Text('Issue', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text('Price', style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                  ],
                ),
              ),
              Divider(color: AppColors.border),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                child: Row(
                  children: [
                    Expanded(flex: 6, child: Text('Total', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text('₹${widget.repair.amount.toStringAsFixed(2)}', style: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Dispatch Notes Card
        _DetailCard(
          title: 'Dispatch Notes',
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                widget.repair.dispatchNotes != null && widget.repair.dispatchNotes!.isNotEmpty
                    ? widget.repair.dispatchNotes!
                    : 'No notes provided.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightColumn() {
    return Column(
      children: [
        // Dates & Status Card
        _DetailCard(
          title: 'Dates & Status',
          child: Column(
            children: [
              _InfoBoxRow('ENTRY DATE', widget.repair.entryDate),
              const SizedBox(height: 10),
              _InfoBoxRow('DELIVERY DATE', widget.repair.deliveryDate),
              const SizedBox(height: 10),
              _InfoBoxRow('EXPECTED DELIVERY', widget.repair.expected),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Repair Images Card
        _DetailCard(
          title: 'Repair Images',
          subtitle: '1',
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLight),
              ),
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.image, color: AppColors.textSecondary, size: 24),
                  SizedBox(height: 4),
                  Text('image', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBarControl() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: RepairStatus.values.map((status) {
          final isSelected = _currentStatus == status;
          final color = _statusColor(status);
          return GestureDetector(
            onTap: () => _changeStatus(status),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: isSelected ? null : Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected) ...[
                    const Icon(LucideIcons.check, size: 14, color: Colors.white),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    status.name[0].toUpperCase() + status.name.substring(1),
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _TopBarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? bg;
  final Color? textColor;
  final Color? iconColor;

  const _TopBarBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.bg,
    this.textColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg ?? AppColors.cardBackground,
          borderRadius: BorderRadius.circular(8),
          border: bg == null ? Border.all(color: AppColors.border) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor ?? AppColors.textPrimary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: textColor ?? AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _DetailCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;
  const _InfoItem(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InfoBoxRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoBoxRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
