import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../orders/models/order_model.dart';

class TrendChartCard extends StatefulWidget {
  final List<OrderModel> orders;
  final String? timeframe;
  const TrendChartCard({super.key, required this.orders, this.timeframe});

  @override
  State<TrendChartCard> createState() => _TrendChartCardState();
}

class _TrendChartCardState extends State<TrendChartCard> {
  String _selectedRange = 'Week';
  int? _selectedIndex;

  List<double> _revenueData = [];
  List<double> _ordersData = [];
  List<String> _labels = [];
  List<String> _fullLabels = [];

  @override
  void initState() {
    super.initState();
    _applyTimeframe(widget.timeframe);
    _computeChartData();
  }

  void _applyTimeframe(String? tf) {
    if (tf == null) return;
    final lower = tf.toLowerCase().trim();
    if (lower == 'today' || lower == 'day' || lower.contains('week')) {
      _selectedRange = 'Week';
    } else if (lower.contains('month')) {
      _selectedRange = 'Month';
    } else if (lower.contains('year')) {
      _selectedRange = 'Year';
    }
  }

  @override
  void didUpdateWidget(TrendChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    bool shouldRecompute = false;
    if (oldWidget.orders != widget.orders || oldWidget.orders.length != widget.orders.length) {
      shouldRecompute = true;
    }
    if (widget.timeframe != null && oldWidget.timeframe != widget.timeframe) {
      _applyTimeframe(widget.timeframe);
      _selectedIndex = null;
      shouldRecompute = true;
    }
    if (shouldRecompute) {
      _computeChartData();
    }
  }

  DateTime? _parseDate(String timeline) {
    if (timeline.isEmpty) return null;
    try {
      if (timeline.contains('•')) {
        final dateStr = timeline.split('•')[0].trim();
        final parts = dateStr.split(' ');
        if (parts.length >= 3) {
          final monthStr = parts[0];
          final dayStr = parts[1].replaceAll(',', '');
          final yearStr = parts[2];
          const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
          final mIdx = months.indexOf(monthStr.toLowerCase());
          if (mIdx != -1) {
            return DateTime(int.parse(yearStr), mIdx + 1, int.parse(dayStr));
          }
        }
      }
      return DateTime.tryParse(timeline);
    } catch (_) {
      return null;
    }
  }

  void _computeChartData() {
    final validOrders = widget.orders.where((o) =>
      o.status != OrderStatus.cancelled &&
      o.status != OrderStatus.failed &&
      o.status != OrderStatus.returned
    ).toList();

    final now = DateTime.now();

    if (_selectedRange == 'Week') {
      final List<DateTime> days = [];
      for (int i = 6; i >= 0; i--) {
        days.add(DateTime(now.year, now.month, now.day - i));
      }
      _labels = days.map((d) => DateFormat('E').format(d)).toList();
      _fullLabels = days.map((d) => DateFormat('EEE, MMM d').format(d)).toList();

      final List<double> rev = List.filled(7, 0.0);
      final List<double> ord = List.filled(7, 0.0);

      for (final order in validOrders) {
        final dt = _parseDate(order.timeline);
        if (dt == null) continue;
        final local = dt.isUtc ? dt.toLocal() : dt;
        for (int i = 0; i < 7; i++) {
          if (local.year == days[i].year && local.month == days[i].month && local.day == days[i].day) {
            rev[i] += order.revenue;
            ord[i] += 1;
            break;
          }
        }
      }
      _revenueData = rev;
      _ordersData = ord;
    } else if (_selectedRange == 'Month') {
      _labels = ['Week 1', 'Week 2', 'Week 3', 'Week 4', 'Week 5'];
      _fullLabels = [
        'Week 1 (Days 1–7)',
        'Week 2 (Days 8–14)',
        'Week 3 (Days 15–21)',
        'Week 4 (Days 22–28)',
        'Week 5 (Days 29–31)',
      ];
      final List<double> rev = List.filled(5, 0.0);
      final List<double> ord = List.filled(5, 0.0);

      for (final order in validOrders) {
        final dt = _parseDate(order.timeline);
        if (dt == null) continue;
        final local = dt.isUtc ? dt.toLocal() : dt;
        if (local.year == now.year && local.month == now.month) {
          int weekIndex = ((local.day - 1) / 7).floor().clamp(0, 4);
          rev[weekIndex] += order.revenue;
          ord[weekIndex] += 1;
        }
      }
      _revenueData = rev;
      _ordersData = ord;
    } else {
      // Year: 6-month overview
      final List<DateTime> months = [];
      for (int i = 5; i >= 0; i--) {
        final mDate = DateTime(now.year, now.month - i, 1);
        months.add(mDate);
      }
      _labels = months.map((m) => DateFormat('MMM').format(m)).toList();
      _fullLabels = months.map((m) => DateFormat('MMMM yyyy').format(m)).toList();

      final List<double> rev = List.filled(6, 0.0);
      final List<double> ord = List.filled(6, 0.0);

      for (final order in validOrders) {
        final dt = _parseDate(order.timeline);
        if (dt == null) continue;
        final local = dt.isUtc ? dt.toLocal() : dt;
        for (int i = 0; i < 6; i++) {
          if (local.year == months[i].year && local.month == months[i].month) {
            rev[i] += order.revenue;
            ord[i] += 1;
            break;
          }
        }
      }
      _revenueData = rev;
      _ordersData = ord;
    }
  }

  void _handleTouch(Offset localPosition, double width) {
    if (_revenueData.isEmpty) return;
    final count = _revenueData.length;
    if (count <= 1) {
      setState(() => _selectedIndex = 0);
      return;
    }
    // X mapping: width * (0.05 + 0.9 * (i / (count - 1)))
    final fraction = ((localPosition.dx / width) - 0.05) / 0.9;
    final rawIndex = (fraction * (count - 1)).round();
    final index = rawIndex.clamp(0, count - 1);
    if (_selectedIndex != index) {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                      'Revenue & Order Trends',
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
                      _selectedRange == 'Week'
                          ? 'Last 7 days daily trends'
                          : _selectedRange == 'Month'
                              ? 'Weekly performance overview'
                              : '6-month performance overview',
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
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(2),
                child: Row(
                  children: ['Week', 'Month', 'Year'].map((range) {
                    final isSelected = _selectedRange == range;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedRange = range;
                          _selectedIndex = null;
                          _computeChartData();
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  )
                                ]
                              : null,
                        ),
                        child: Text(
                          range,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildLegend(
                color: const Color(0xFF3B82F6),
                label: 'Revenue (Rs)',
                isLine: true,
              ),
              const SizedBox(width: 16),
              _buildLegend(
                color: const Color(0xFF8B5CF6),
                label: 'Orders',
                isLine: false,
              ),
              const Spacer(),
              if (_selectedIndex != null)
                GestureDetector(
                  onTap: () => setState(() => _selectedIndex = null),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Clear',
                          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.close, size: 12, color: Colors.grey.shade600),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Interactive value callout banner when tapped
          if (_selectedIndex != null && _selectedIndex! < _revenueData.length)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.touch_app, size: 14, color: Color(0xFF2563EB)),
                  const SizedBox(width: 6),
                  Text(
                    _fullLabels.length > _selectedIndex! ? _fullLabels[_selectedIndex!] : _labels[_selectedIndex!],
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Rs ${NumberFormat('#,##0').format(_revenueData[_selectedIndex!])}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '• ${_ordersData[_selectedIndex!].toInt()} orders',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Icon(Icons.touch_app_outlined, size: 12, color: Colors.grey.shade400),
                  const SizedBox(width: 4),
                  Text(
                    'Tap on the graph to inspect exact values',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),

          SizedBox(
            height: 170,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (details) => _handleTouch(details.localPosition, constraints.maxWidth),
                  onPanUpdate: (details) => _handleTouch(details.localPosition, constraints.maxWidth),
                  child: CustomPaint(
                    size: Size(constraints.maxWidth, 170),
                    painter: _TrendsPainter(
                      revenueData: _revenueData,
                      ordersData: _ordersData,
                      labels: _fullLabels.isNotEmpty ? _fullLabels : _labels,
                      selectedIndex: _selectedIndex,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _labels.asMap().entries.map((entry) {
              final idx = entry.key;
              final label = entry.value;
              final isSel = _selectedIndex == idx;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIndex = isSel ? null : idx;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSel ? const Color(0xFFDBEAFE) : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                      color: isSel ? const Color(0xFF1D4ED8) : Colors.grey.shade600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLegend({required Color color, required String label, required bool isLine}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: isLine ? 16 : 8,
          height: isLine ? 3 : 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _TrendsPainter extends CustomPainter {
  final List<double> revenueData;
  final List<double> ordersData;
  final List<String> labels;
  final int? selectedIndex;

  _TrendsPainter({
    required this.revenueData,
    required this.ordersData,
    required this.labels,
    this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Grid horizontal lines
    final gridPaint = Paint()
      ..color = Colors.grey.shade200
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (int i = 1; i <= 3; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (revenueData.isEmpty || ordersData.isEmpty) return;

    double maxRevenue = revenueData.fold(0.0, (a, b) => a > b ? a : b);
    if (maxRevenue == 0) maxRevenue = 1; // avoid division by zero
    
    double maxOrders = ordersData.fold(0.0, (a, b) => a > b ? a : b);
    if (maxOrders == 0) maxOrders = 1;

    int count = revenueData.length;
    
    List<Offset> points = [];
    for (int i = 0; i < count; i++) {
      double x = size.width * (0.05 + (0.9 * (i / (count - 1))));
      // Normalize revenue from 0.15 (highest) to 0.85 (lowest)
      double normalizedY = 1.0 - (revenueData[i] / maxRevenue);
      double y = size.height * (0.15 + (normalizedY * 0.7)); 
      points.add(Offset(x, y));
    }

    // Vertical dashed indicator line for selected index
    if (selectedIndex != null && selectedIndex! >= 0 && selectedIndex! < points.length) {
      final selX = points[selectedIndex!].dx;
      final guidePaint = Paint()
        ..color = const Color(0xFF2563EB).withOpacity(0.35)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;

      double dashY = 0;
      const dashHeight = 4.0;
      const dashSpace = 3.0;
      while (dashY < size.height) {
        canvas.drawLine(
          Offset(selX, dashY),
          Offset(selX, (dashY + dashHeight).clamp(0.0, size.height)),
          guidePaint,
        );
        dashY += dashHeight + dashSpace;
      }
    }

    // Order Volume Bars (purple)
    final barWidth = 10.0;
    for (int i = 0; i < count; i++) {
      final isSel = selectedIndex == i;
      final barPaint = Paint()
        ..color = isSel
            ? const Color(0xFF8B5CF6)
            : const Color(0xFF8B5CF6).withOpacity(0.5)
        ..style = PaintingStyle.fill;

      final x = points[i].dx;
      double normalizedH = ordersData[i] / maxOrders;
      final h = size.height * normalizedH * 0.8;
      if (h > 0) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x - barWidth / 2, size.height - h, barWidth, h),
          const Radius.circular(3),
        );
        canvas.drawRRect(rect, barPaint);
      }
    }

    // Build smooth cubic bezier path for revenue
    final path = Path();
    path.moveTo(points[0].dx, points[0].dy);

    for (int i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final controlX = (p0.dx + p1.dx) / 2;
      path.cubicTo(controlX, p0.dy, controlX, p1.dy, p1.dx, p1.dy);
    }

    // Gradient fill under the line
    final fillPath = Path.from(path)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF3B82F6).withOpacity(0.25),
          const Color(0xFF3B82F6).withOpacity(0.01),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);

    // Line stroke
    final linePaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    // Points
    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final dotBorderPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      final isSel = selectedIndex == i;
      if (isSel) {
        // Glowing halo
        final haloPaint = Paint()
          ..color = const Color(0xFF2563EB).withOpacity(0.2)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(p, 9, haloPaint);

        // White base
        canvas.drawCircle(p, 5.5, dotPaint);

        // Outer border
        final selBorderPaint = Paint()
          ..color = const Color(0xFF2563EB)
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(p, 5.5, selBorderPaint);

        // Inner solid dot
        final innerDotPaint = Paint()
          ..color = const Color(0xFF2563EB)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(p, 2.5, innerDotPaint);
      } else {
        canvas.drawCircle(p, 4, dotPaint);
        canvas.drawCircle(p, 4, dotBorderPaint);
      }
    }

    // On-canvas interactive tooltip callout
    if (selectedIndex != null && selectedIndex! >= 0 && selectedIndex! < points.length) {
      final selIdx = selectedIndex!;
      final p = points[selIdx];
      final labelText = labels.length > selIdx ? labels[selIdx] : '';
      final revVal = revenueData[selIdx];
      final ordVal = ordersData[selIdx].toInt();
      final revText = 'Rs ${NumberFormat('#,##0').format(revVal)}';
      final ordText = '$ordVal ${ordVal == 1 ? "order" : "orders"}';

      final headerTp = TextPainter(
        text: TextSpan(
          text: labelText,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final valTp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: revText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const TextSpan(
              text: ' • ',
              style: TextStyle(color: Color(0xFF64748B), fontSize: 10),
            ),
            TextSpan(
              text: ordText,
              style: const TextStyle(
                color: Color(0xFFA78BFA),
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final boxWidth = (headerTp.width > valTp.width ? headerTp.width : valTp.width) + 16.0;
      final boxHeight = headerTp.height + valTp.height + 10.0;

      double boxLeft = p.dx - (boxWidth / 2);
      if (boxLeft < 6) boxLeft = 6;
      if (boxLeft + boxWidth > size.width - 6) boxLeft = size.width - boxWidth - 6;

      double boxTop = p.dy - boxHeight - 10;
      if (boxTop < 2) {
        boxTop = p.dy + 12;
      }

      final tooltipRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(boxLeft, boxTop, boxWidth, boxHeight),
        const Radius.circular(8),
      );

      // Shadow
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawRRect(tooltipRect.shift(const Offset(0, 2)), shadowPaint);

      // Tooltip Card Background
      final bgPaint = Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.fill;
      canvas.drawRRect(tooltipRect, bgPaint);

      // Border
      final borderPaint = Paint()
        ..color = const Color(0xFF334155)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;
      canvas.drawRRect(tooltipRect, borderPaint);

      // Paint texts
      headerTp.paint(canvas, Offset(boxLeft + 8, boxTop + 5));
      valTp.paint(canvas, Offset(boxLeft + 8, boxTop + 5 + headerTp.height + 2));
    }
  }

  @override
  bool shouldRepaint(covariant _TrendsPainter oldDelegate) {
    return oldDelegate.revenueData != revenueData ||
        oldDelegate.ordersData != ordersData ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.labels != labels;
  }
}
