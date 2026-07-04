import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../core/theme.dart';

class NotificationItem {
  final String title;
  final String subtitle;
  final String time;
  bool isRead;

  NotificationItem({
    required this.title,
    required this.subtitle,
    required this.time,
    this.isRead = false,
  });
}

class NotificationsPage extends StatefulWidget {
  final int count;
  const NotificationsPage({super.key, this.count = 0});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final List<NotificationItem> _notifications = [
    NotificationItem(
      title: 'Repair Status Updated by AMAN',
      subtitle: "The status of repair 'Lenovo ThinkPad cpu antivirus' has been updated to 'dispatched'.",
      time: '5 days ago',
    ),
    NotificationItem(
      title: 'Repair Status Updated by Amit',
      subtitle: "The status of repair 'Acer laptop restart issue' has been updated to 'dispatched'.",
      time: '5 days ago',
    ),
    NotificationItem(
      title: 'Repair Status Updated by AMAN',
      subtitle: "The status of repair 'ARTIS CPU' has been updated to 'dispatched'.",
      time: '5 days ago',
    ),
    NotificationItem(
      title: 'Repair Status Updated by NEHA MADAM',
      subtitle: "The status of repair 'HIKVISION 128 GB SATA SSD' has been updated to 'dispatched'.",
      time: '5 days ago',
    ),
    NotificationItem(
      title: 'Repair Status Updated by NEHA MADAM',
      subtitle: "The status of repair 'Ganesh laptop monitor checking' has been updated to 'dispatched'.",
      time: '5 days ago',
    ),
  ];

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.cardBackground,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: AppColors.border)),
        duration: const Duration(seconds: 2),
      ));

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 650;
    final unreadList = _notifications.where((n) => !n.isRead).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header with Breadcrumbs & Action Buttons
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 14 : 22, vertical: 16),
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
                        'Notifications',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Stay updated with recent alerts and system activity.',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // "Mark All as Read" Button
                if (unreadList.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        for (final n in _notifications) {
                          n.isRead = true;
                        }
                      });
                      _snack('All notifications marked as read.');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Mark All as Read',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // 2. Notification List
          Expanded(
            child: _notifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(LucideIcons.bellOff,
                            color: AppColors.textMuted, size: 40),
                        SizedBox(height: 10),
                        Text('No notifications',
                            style: TextStyle(
                                color: AppColors.textSecondary, fontSize: 15)),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(isMobile ? 14 : 22),
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final n = _notifications[i];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon container
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              alignment: Alignment.center,
                              child: Icon(
                                LucideIcons.bell,
                                color: AppColors.textPrimary,
                                size: 16,
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Text columns
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Title
                                      Expanded(
                                        child: Text(
                                          n.title,
                                          style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Time
                                      Text(
                                        n.time,
                                        style: TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 11),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  // Subtitle details
                                  Text(
                                    n.subtitle,
                                    style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12.5,
                                        height: 1.4),
                                  ),
                                  // Action Button below details (only visible if unread)
                                  if (!n.isRead) ...[
                                    const SizedBox(height: 10),
                                    GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          n.isRead = true;
                                        });
                                        _snack('Notification marked as read.');
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: AppColors.border),
                                        ),
                                        child: Text(
                                          'Mark as Read',
                                          style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
