import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../orders/models/order_model.dart';
import '../../orders/widgets/order_details_sheet.dart';
import '../../orders/widgets/order_status_chip.dart';

class LatestOrdersCard extends StatelessWidget {
  final List<OrderModel> orders;
  final VoidCallback? onViewAll;
  final void Function(String orderId, OrderStatus newStatus)? onStatusChanged;

  const LatestOrdersCard({
    super.key,
    required this.orders,
    this.onViewAll,
    this.onStatusChanged,
  });

  String _formatOrderId(String id) {
    if (id.isEmpty) return '#ORD01';
    final trimmed = id.trim();
    return trimmed.startsWith('#') ? trimmed : '#$trimmed';
  }

  String _formatOrderDate(OrderModel order) {
    if (order.createdAt != null) {
      final dt = order.createdAt!.toLocal();
      return '${dt.month}/${dt.day}/${dt.year}';
    }
    if (order.timeline.isNotEmpty) {
      try {
        if (order.timeline.contains('/')) {
          return order.timeline.split(' ')[0].trim();
        }
        final cleanTimeline = order.timeline.contains('•')
            ? order.timeline.split('•')[0].trim()
            : order.timeline.trim();
        final parts = cleanTimeline.split(' ');
        if (parts.length >= 3) {
          final monthStr = parts[0].toLowerCase();
          final dayStr = parts[1].replaceAll(',', '').trim();
          final yearStr = parts[2].trim();
          const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
          final mIdx = months.indexOf(monthStr);
          if (mIdx != -1) {
            final m = mIdx + 1;
            final d = int.tryParse(dayStr) ?? 1;
            final y = int.tryParse(yearStr) ?? 2026;
            return '$m/$d/$y';
          }
        }
        final parsed = DateTime.tryParse(order.timeline);
        if (parsed != null) {
          final dt = parsed.toLocal();
          return '${dt.month}/${dt.day}/${dt.year}';
        }
      } catch (_) {}
    }
    final now = DateTime.now();
    return '${now.month}/${now.day}/${now.year}';
  }

  void _openOrderDetails(BuildContext context, OrderModel order) {
    HapticFeedback.lightImpact();
    OrderDetailsSheet.show(
      context,
      order: order,
      onStatusChanged: (newStatus) {
        if (onStatusChanged != null) {
          onStatusChanged!(
            order.rawId.isNotEmpty ? order.rawId : order.id,
            newStatus,
          );
        }
      },
    );
  }

  Widget _buildDetailsButton(BuildContext context, OrderModel order) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _openOrderDetails(context, order),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: const Text(
            'DETAILS',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show only the latest 5 orders in this card
    final displayOrders = orders.take(5).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Latest Orders',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Recent customer transactions',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(50, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'View All',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2563EB)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (displayOrders.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.inbox_outlined, size: 34, color: Colors.grey.shade400),
                    const SizedBox(height: 8),
                    Text(
                      'No orders found for this period',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayOrders.length,
              separatorBuilder: (context, index) => Divider(height: 16, color: Colors.grey.shade100),
              itemBuilder: (context, index) {
                final order = displayOrders[index];
                final formattedId = _formatOrderId(order.id);
                final formattedDate = _formatOrderDate(order);
                final customerName = order.customerName.isNotEmpty ? order.customerName : 'Customer';
                final amountText = 'RS ${order.revenue.round()}';

                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _openOrderDetails(context, order),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final isWide = constraints.maxWidth >= 540;

                        if (isWide) {
                          // Wide single-row layout matching desktop / web table
                          return Row(
                            children: [
                              // Order ID (#FBFBEE)
                              Text(
                                formattedId,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Customer Name
                              Expanded(
                                flex: 3,
                                child: Text(
                                  customerName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF334155),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Date (9/4/2026)
                              Text(
                                formattedDate,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Amount (RS 110)
                              Text(
                                amountText,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(width: 14),
                              // Status Chip (ACCEPTED)
                              OrderStatusChip(
                                status: order.status,
                                isCompact: true,
                                showDropdownArrow: false,
                              ),
                              const SizedBox(width: 10),
                              // Details Button (DETAILS)
                              _buildDetailsButton(context, order),
                            ],
                          );
                        }

                        // Compact mobile layout preserving app UI
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  formattedId,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    customerName,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF334155),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  amountText,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  formattedDate,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade500,
                                  ),
                                ),
                                if (order.productName.isNotEmpty && order.productName != 'Product') ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '• ${order.productName}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade400,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                OrderStatusChip(
                                  status: order.status,
                                  isCompact: true,
                                  showDropdownArrow: false,
                                ),
                                const SizedBox(width: 8),
                                _buildDetailsButton(context, order),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
