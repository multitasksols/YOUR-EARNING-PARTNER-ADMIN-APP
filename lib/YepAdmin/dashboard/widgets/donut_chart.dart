import 'dart:math';
import 'package:flutter/material.dart';
import '../../orders/models/order_model.dart';

class OrderStatusBreakdownCard extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  final List<OrderModel>? orders;
  final String timeframe;

  const OrderStatusBreakdownCard({
    super.key,
    required this.data,
    this.orders,
    this.timeframe = 'All Time',
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> effectiveData;
    if (data.isNotEmpty) {
      effectiveData = data;
    } else if (orders != null) {
      final Map<String, int> counts = {};
      for (final order in orders!) {
        String label = order.status.label;
        if (order.status == OrderStatus.delivered || order.status == OrderStatus.completed) {
          label = 'COMPLETED';
        }
        counts[label] = (counts[label] ?? 0) + 1;
      }
      effectiveData = counts.entries.map((e) => {
        '_id': e.key,
        'count': e.value,
      }).toList();
    } else {
      effectiveData = [];
    }

    int totalOrders = 0;
    for (var item in effectiveData) {
      totalOrders += (item['count'] as num? ?? 0).toInt();
    }

    final statuses = effectiveData.map((item) {
      final rawName = item['_id']?.toString() ?? 'Unknown';
      final count = (item['count'] as num? ?? 0).toInt();
      final pct = totalOrders > 0 ? '${(count / totalOrders * 100).toStringAsFixed(1)}%' : '0%';
      
      final nameLower = rawName.toLowerCase();
      Color color = Colors.grey;
      if (nameLower == 'delivered' || nameLower == 'completed') color = const Color(0xFF10B981);
      else if (nameLower == 'processing') color = const Color(0xFF3B82F6);
      else if (nameLower == 'pending') color = const Color(0xFFF59E0B);
      else if (nameLower == 'cancelled' || nameLower == 'canceled') color = const Color(0xFFEF4444);
      else if (nameLower == 'accepted' || nameLower == 'confirmed') color = const Color(0xFF2563EB);
      else if (nameLower == 'shipped' || nameLower == 'dispatched') color = const Color(0xFF8B5CF6);
      else if (nameLower == 'returned' || nameLower == 'failed') color = const Color(0xFF64748B);
      
      String displayTitle = rawName.toUpperCase();
      if (displayTitle == 'DELIVERED') displayTitle = 'COMPLETED';
      return _StatusItem(displayTitle, count, color, pct);
    }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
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
                      'Order Status Breakdown',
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
                      'Current distribution of $totalOrders orders',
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  timeframe,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (totalOrders == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.pie_chart_outline_rounded, size: 36, color: Colors.grey.shade300),
                    const SizedBox(height: 8),
                    Text(
                      'No order activity for $timeframe',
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
            Row(
            children: [
              // Donut Chart
              SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(120, 120),
                      painter: _DonutChartPainter(
                        segments: statuses.map((s) => s.count.toDouble()).toList(),
                        colors: statuses.map((s) => s.color).toList(),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$totalOrders',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              // Legend
              Expanded(
                child: Column(
                  children: statuses.map((status) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: status.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              status.title,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ),
                          Text(
                            '${status.count}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            status.percentage,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusItem {
  final String title;
  final int count;
  final Color color;
  final String percentage;

  _StatusItem(this.title, this.count, this.color, this.percentage);
}

class _DonutChartPainter extends CustomPainter {
  final List<double> segments;
  final List<Color> colors;

  _DonutChartPainter({required this.segments, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = segments.fold(0.0, (a, b) => a + b);
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 14.0;
    const gapAngle = 0.05; // radians gap between segments

    var startAngle = -pi / 2;

    for (int i = 0; i < segments.length; i++) {
      final sweepAngle = (segments[i] / total) * 2 * pi;
      final effectiveSweep = sweepAngle > gapAngle ? sweepAngle - gapAngle : sweepAngle;

      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle + (gapAngle / 2),
        effectiveSweep,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
