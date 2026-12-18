import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/order_model.dart';
import 'order_status_chip.dart';

class OrderDetailsSheet extends StatelessWidget {
  final OrderModel order;
  final ValueChanged<OrderStatus> onStatusChanged;

  const OrderDetailsSheet({
    super.key,
    required this.order,
    required this.onStatusChanged,
  });

  static void show(
    BuildContext context, {
    required OrderModel order,
    required ValueChanged<OrderStatus> onStatusChanged,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderDetailsSheet(
        order: order,
        onStatusChanged: onStatusChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),

              // Header Row: Order ID + Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Order #${order.id}',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.3,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: () {
                                HapticFeedback.lightImpact();
                                Clipboard.setData(ClipboardData(text: order.id));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Copied Order #${order.id}'),
                                    duration: const Duration(milliseconds: 900),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(Icons.copy_rounded, size: 15, color: Color(0xFF64748B)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          order.timeline,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OrderStatusChip(status: order.status),
                ],
              ),

              const SizedBox(height: 18),

              // Visual Step Tracker for Standard Orders
              _buildProgressTracker(),

              const SizedBox(height: 20),

              // Product Information Card
              _buildSectionTitle('Purchased Product'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: (order.productImageUrl != null && order.productImageUrl!.isNotEmpty)
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Image.network(
                                order.productImageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.shopping_bag_rounded,
                                  color: Color(0xFF2563EB),
                                  size: 24,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.shopping_bag_rounded,
                              color: Color(0xFF2563EB),
                              size: 24,
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.productName,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Qty: ${order.itemCount} ${order.itemCount > 1 ? "units" : "unit"} • Standard Delivery',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rs ${order.revenue.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF059669),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Stakeholders Card with Contact Buttons
              _buildSectionTitle('Parties Involved'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildStakeholderCard(
                      context,
                      icon: Icons.person_rounded,
                      role: 'BUYER',
                      name: order.customerName,
                      subtitle: order.customerPhone.isNotEmpty ? order.customerPhone : (order.customerEmail.isNotEmpty ? order.customerEmail : null),
                      color: const Color(0xFF2563EB),
                      onContact: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Contacting customer ${order.customerName}...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStakeholderCard(
                      context,
                      icon: Icons.storefront_rounded,
                      role: order.vendorRole,
                      name: order.vendorName,
                      color: const Color(0xFF7C3AED),
                      onContact: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Contacting store ${order.vendorName}...'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),

              if (order.shippingAddressText.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildSectionTitle('Delivery Address'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.location_on_rounded, size: 20, color: Color(0xFF2563EB)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.shippingAddressText,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E293B),
                                height: 1.3,
                              ),
                            ),
                            if (order.customerPhone.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Phone: ${order.customerPhone}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // Payment & Financial Summary Card
              _buildSectionTitle('Financial Breakdown'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  children: [
                    _financialRow('Payment Method', order.paymentMethod),
                    const SizedBox(height: 8),
                    _financialRow('Payment Status', order.paymentStatus),
                    const SizedBox(height: 8),
                    _financialRow('Items Subtotal', 'Rs ${(order.revenue * 0.9).toStringAsFixed(0)}'),
                    const SizedBox(height: 8),
                    _financialRow('Estimated Shipping', 'Rs ${(order.revenue * 0.05).toStringAsFixed(0)}'),
                    const SizedBox(height: 8),
                    _financialRow('Admin Commission (5%)', 'Rs ${(order.revenue * 0.05).toStringAsFixed(0)}'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, color: Color(0xFFE2E8F0)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Paid / Settled',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        Text(
                          'Rs ${order.revenue.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Quick Status Updater Grid
              _buildSectionTitle('Update Order Status'),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OrderStatus.pending,
                  OrderStatus.accepted,
                  OrderStatus.processing,
                  OrderStatus.shipped,
                  OrderStatus.delivered,
                  OrderStatus.returned,
                  OrderStatus.exchanged,
                  OrderStatus.cancelled,
                ].map((s) {
                  final isCurrent = order.status == s;
                  final config = _getStatusAccent(s);

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onStatusChanged(s);
                      Navigator.pop(context);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isCurrent ? config.color : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCurrent ? config.color : const Color(0xFFCBD5E1),
                          width: isCurrent ? 1.5 : 1,
                        ),
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: config.color.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            config.icon,
                            size: 14,
                            color: isCurrent ? Colors.white : config.color,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isCurrent ? Colors.white : const Color(0xFF334155),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.download_done_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 8),
                                Text('Invoice downloaded for #${order.id}'),
                              ],
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Download Invoice'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2563EB),
                        side: const BorderSide(color: Color(0xFFBFDBFE)),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
                      label: const Text('Done', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressTracker() {
    if (order.status == OrderStatus.cancelled || order.status == OrderStatus.failed) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFECACA)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'This order was marked as ${order.status.label.toUpperCase()}. No further fulfillment actions required.',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF991B1B),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final steps = ['Placed', 'Accepted', 'Processing', 'Shipped', 'Delivered'];
    int activeStepIndex = 0;
    if (order.status == OrderStatus.accepted) activeStepIndex = 1;
    if (order.status == OrderStatus.processing) activeStepIndex = 2;
    if (order.status == OrderStatus.shipped) activeStepIndex = 3;
    if (order.status == OrderStatus.delivered || order.status == OrderStatus.completed) activeStepIndex = 4;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (index) {
          if (index.isOdd) {
            final stepBefore = index ~/ 2;
            final isDone = stepBefore < activeStepIndex;
            return Expanded(
              child: Container(
                height: 2.5,
                color: isDone ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
              ),
            );
          }

          final step = index ~/ 2;
          final isCompleted = step <= activeStepIndex;
          final isCurrent = step == activeStepIndex;

          return Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted ? const Color(0xFF2563EB) : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCompleted ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                      : Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF94A3B8),
                            shape: BoxShape.circle,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[step],
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                  color: isCurrent ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildStakeholderCard(
    BuildContext context, {
    required IconData icon,
    required String role,
    required String name,
    String? subtitle,
    required Color color,
    required VoidCallback onContact,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  role,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              InkWell(
                onTap: onContact,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(Icons.chat_bubble_outline_rounded, size: 15, color: color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  Widget _financialRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF334155),
        letterSpacing: 0.2,
      ),
    );
  }

  ({Color color, IconData icon}) _getStatusAccent(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
      case OrderStatus.completed:
        return (color: const Color(0xFF10B981), icon: Icons.check_circle_rounded);
      case OrderStatus.shipped:
        return (color: const Color(0xFF8B5CF6), icon: Icons.local_shipping_rounded);
      case OrderStatus.pending:
        return (color: const Color(0xFFF59E0B), icon: Icons.access_time_filled_rounded);
      case OrderStatus.processing:
        return (color: const Color(0xFF3B82F6), icon: Icons.cached_rounded);
      case OrderStatus.accepted:
        return (color: const Color(0xFF8B5CF6), icon: Icons.task_alt_rounded);
      case OrderStatus.cancelled:
        return (color: const Color(0xFFEF4444), icon: Icons.cancel_rounded);
      case OrderStatus.failed:
        return (color: const Color(0xFFDC2626), icon: Icons.error_rounded);
      case OrderStatus.returned:
        return (color: const Color(0xFF64748B), icon: Icons.u_turn_left_rounded);
      case OrderStatus.exchanged:
        return (color: const Color(0xFF0891B2), icon: Icons.sync_alt_rounded);
      case OrderStatus.all:
        return (color: const Color(0xFF2563EB), icon: Icons.layers_rounded);
    }
  }
}
