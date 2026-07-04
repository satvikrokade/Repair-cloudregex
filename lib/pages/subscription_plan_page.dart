import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';

class SubscriptionPlanPage extends StatefulWidget {
  const SubscriptionPlanPage({super.key});

  @override
  State<SubscriptionPlanPage> createState() => _SubscriptionPlanPageState();
}

class _SubscriptionPlanPageState extends State<SubscriptionPlanPage> {
  String _selectedPlan = 'Pro';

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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 800;
        final paddingVal = isMobile ? 12.0 : 22.0;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(paddingVal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subscription Plan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'View details of your active plan, features limit, and change plans.',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 20),

                  // Current active plan overview
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withOpacity(0.15),
                          AppColors.cardBackground,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(LucideIcons.creditCard, color: AppColors.primaryLight, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Professional Plan',
                                    style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981).withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text('Active', style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text('Renewal Date: July 22, 2026 • ₹4,999 / year', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                              const SizedBox(height: 12),
                              Text('Includes: Up to 50 employees, automated backups, advanced reports, and 24/7 priority support.', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Plans selection title
                  Text(
                    'Available Plans',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 12),

                  // Flexible plans grid
                  isMobile
                      ? Column(
                          children: [
                            _buildPlanCard('Basic', '₹0', 'Perfect for small local shops', [
                              'Up to 3 Employees',
                              'Standard Repairs Track',
                              'Basic Customer Log',
                              'Manual Backups Only',
                            ]),
                            const SizedBox(height: 16),
                            _buildPlanCard('Pro', '₹4,999/yr', 'Best for growing businesses', [
                              'Up to 50 Employees',
                              'Automated Backups',
                              'Advanced Reports',
                              'Email Alerts & Notices',
                            ], isPopular: true),
                            const SizedBox(height: 16),
                            _buildPlanCard('Enterprise', '₹9,999/yr', 'For multiple shop outlets', [
                              'Unlimited Employees',
                              'Multi-Branch Support',
                              'Dedicated Account Manager',
                              'Custom APIs & Logs',
                            ]),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildPlanCard('Basic', '₹0', 'Perfect for small local shops', [
                                'Up to 3 Employees',
                                'Standard Repairs Track',
                                'Basic Customer Log',
                                'Manual Backups Only',
                              ]),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildPlanCard('Pro', '₹4,999/yr', 'Best for growing businesses', [
                                'Up to 50 Employees',
                                'Automated Backups',
                                'Advanced Reports',
                                'Email Alerts & Notices',
                              ], isPopular: true),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildPlanCard('Enterprise', '₹9,999/yr', 'For multiple shop outlets', [
                                'Unlimited Employees',
                                'Multi-Branch Support',
                                'Dedicated Account Manager',
                                'Custom APIs & Logs',
                              ]),
                            ),
                          ],
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlanCard(String title, String price, String subtitle, List<String> features, {bool isPopular = false}) {
    final isSelected = _selectedPlan == title;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected 
              ? AppColors.primary
              : (isPopular ? AppColors.primary.withOpacity(0.4) : AppColors.border),
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isPopular
            ? [BoxShadow(color: AppColors.primary.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
              if (isPopular)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('RECOMMENDED', style: TextStyle(color: AppColors.primaryLight, fontSize: 9, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(price, style: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 16),
          Divider(color: AppColors.border),
          const SizedBox(height: 16),
          ...features.map((feature) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(LucideIcons.check, color: const Color(0xFF10B981), size: 14),
                  const SizedBox(width: 8),
                  Expanded(child: Text(feature, style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5))),
                ],
              ),
            );
          }).toList(),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isSelected 
                  ? null
                  : () {
                      setState(() {
                        _selectedPlan = title;
                      });
                      _snack('Plan changed to $title successfully!');
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? Colors.transparent : AppColors.primary,
                disabledBackgroundColor: AppColors.border.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                isSelected ? 'Current Plan' : 'Select Plan',
                style: TextStyle(
                  color: isSelected ? AppColors.textSecondary : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
