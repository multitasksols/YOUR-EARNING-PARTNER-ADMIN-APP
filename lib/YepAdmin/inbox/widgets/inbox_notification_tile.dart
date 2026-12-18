import 'package:flutter/material.dart';
import '../models/inbox_model.dart';

class InboxNotificationTile extends StatelessWidget {
  final InboxNotificationModel notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;
  final bool showDivider;

  const InboxNotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDismiss,
    this.showDivider = true,
  });

  static String formatTimeAgo(DateTime dt) {
    final now = DateTime.now();
    final difference = now.difference(dt);

    if (difference.isNegative || difference.inSeconds < 45) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      final m = difference.inMinutes;
      return '$m ${m == 1 ? 'minute' : 'minutes'} ago';
    } else if (difference.inHours < 24) {
      final h = difference.inHours;
      return '$h ${h == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inDays < 7) {
      final d = difference.inDays;
      return '$d ${d == 1 ? 'day' : 'days'} ago';
    } else if (difference.inDays < 30) {
      final w = (difference.inDays / 7).floor();
      return '$w ${w == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final mo = (difference.inDays / 30).floor();
      return '$mo ${mo == 1 ? 'month' : 'months'} ago';
    } else {
      final y = (difference.inDays / 365).floor();
      return '$y ${y == 1 ? 'year' : 'years'} ago';
    }
  }

  (IconData, Color) _getIconAndColor(InboxNotificationModel notification) {
    final title = notification.title.toLowerCase();
    final message = notification.message.toLowerCase();

    // 1. Product / Product Approval (Package / Inventory icon)
    if (title.contains('product') || message.contains('product')) {
      return (Icons.inventory_2_outlined, const Color(0xFFD97706)); // Amber / Orange
    }

    // 2. Order / Shipment / Delivery
    if (title.contains('order') || message.contains('order') || title.contains('delivery')) {
      return (Icons.receipt_long_outlined, const Color(0xFF059669)); // Emerald Green
    }

    // 3. User / Account / KYC Approval
    if (title.contains('user approval') || title.contains('account') || (notification.type == NotificationType.approval && !title.contains('product'))) {
      return (Icons.person_outline_rounded, const Color(0xFF8B5CF6)); // Violet
    }

    // 4. Payment / Payout / Withdrawal
    if (notification.type == NotificationType.payment ||
        title.contains('payment') ||
        title.contains('payout') ||
        title.contains('withdraw') ||
        title.contains('earning')) {
      return (Icons.account_balance_wallet_outlined, const Color(0xFF10B981)); // Green
    }

    // 5. Message / Chat / Inquiry / Support Thread
    if (notification.type == NotificationType.message ||
        title.contains('message') ||
        title.contains('reply') ||
        title.contains('chat') ||
        title.contains('inquiry')) {
      return (Icons.chat_bubble_outline_rounded, const Color(0xFF2563EB)); // Royal Blue
    }

    // 6. Vendor / Store
    if (title.contains('vendor') || title.contains('store')) {
      return (Icons.storefront_outlined, const Color(0xFFEC4899)); // Pink / Rose
    }

    // Default System / General
    return (Icons.notifications_none_rounded, const Color(0xFF6366F1)); // Indigo
  }

  @override
  Widget build(BuildContext context) {
    final (iconData, iconColor) = _getIconAndColor(notification);

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismiss(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: const Color(0xFFFEE2E2),
        child: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onTap,
            splashColor: const Color(0xFFF1F5F9),
            highlightColor: const Color(0xFFF8FAFC),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Website-matched rounded squircle icon container
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 4,
                          offset: Offset(0, 1.5),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Icon(iconData, color: iconColor, size: 22),
                  ),
                  const SizedBox(width: 14),

                  // Notification content matching website typography
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                notification.title,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                  letterSpacing: -0.2,
                                  fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
                                ),
                              ),
                            ),
                            if (!notification.isRead) ...[
                              const SizedBox(width: 8),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF2563EB),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          notification.message,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF64748B),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatTimeAgo(notification.timestamp),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showDivider)
            const Divider(
              height: 1,
              thickness: 1,
              color: Color(0xFFF1F5F9),
              indent: 18,
              endIndent: 18,
            ),
        ],
      ),
    );
  }
}
