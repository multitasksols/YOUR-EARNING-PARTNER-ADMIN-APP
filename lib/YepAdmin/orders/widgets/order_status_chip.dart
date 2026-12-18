import 'package:flutter/material.dart';
import '../models/order_model.dart';

class OrderStatusChip extends StatelessWidget {
  final OrderStatus status;
  final bool isCompact;
  final bool showDropdownArrow;

  const OrderStatusChip({
    super.key,
    required this.status,
    this.isCompact = false,
    this.showDropdownArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = _getStatusStyle(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 10,
        vertical: isCompact ? 3.5 : 5,
      ),
      decoration: BoxDecoration(
        color: style.bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: style.borderColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isCompact ? 5 : 6,
            height: isCompact ? 5 : 6,
            decoration: BoxDecoration(
              color: style.dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status.label.toUpperCase(),
            style: TextStyle(
              fontSize: isCompact ? 9.5 : 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: style.textColor,
            ),
          ),
          if (showDropdownArrow) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: isCompact ? 13 : 15,
              color: style.textColor,
            ),
          ],
        ],
      ),
    );
  }

  _ChipStyle _getStatusStyle(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
      case OrderStatus.completed:
        return const _ChipStyle(
          bgColor: Color(0xFFF0FDF4),
          textColor: Color(0xFF15803D),
          borderColor: Color(0xFFBBF7D0),
          dotColor: Color(0xFF22C55E),
        );
      case OrderStatus.pending:
        return const _ChipStyle(
          bgColor: Color(0xFFFEF3C7),
          textColor: Color(0xFFB45309),
          borderColor: Color(0xFFFDE68A),
          dotColor: Color(0xFFF59E0B),
        );
      case OrderStatus.accepted:
        return const _ChipStyle(
          bgColor: Color(0xFFEFF6FF),
          textColor: Color(0xFF1D4ED8),
          borderColor: Color(0xFFBFDBFE),
          dotColor: Color(0xFF3B82F6),
        );
      case OrderStatus.processing:
        return const _ChipStyle(
          bgColor: Color(0xFFEEF2FF),
          textColor: Color(0xFF4338CA),
          borderColor: Color(0xFFC7D2FE),
          dotColor: Color(0xFF6366F1),
        );
      case OrderStatus.shipped:
        return const _ChipStyle(
          bgColor: Color(0xFFFAF5FF),
          textColor: Color(0xFF7E22CE),
          borderColor: Color(0xFFE9D5FF),
          dotColor: Color(0xFFA855F7),
        );
      case OrderStatus.cancelled:
      case OrderStatus.failed:
        return const _ChipStyle(
          bgColor: Color(0xFFFEF2F2),
          textColor: Color(0xFFDC2626),
          borderColor: Color(0xFFFECACA),
          dotColor: Color(0xFFEF4444),
        );
      case OrderStatus.returned:
        return const _ChipStyle(
          bgColor: Color(0xFFF8FAFC),
          textColor: Color(0xFF475569),
          borderColor: Color(0xFFE2E8F0),
          dotColor: Color(0xFF94A3B8),
        );
      case OrderStatus.exchanged:
        return const _ChipStyle(
          bgColor: Color(0xFFECFEFF),
          textColor: Color(0xFF0E7490),
          borderColor: Color(0xFFA5F3FC),
          dotColor: Color(0xFF06B6D4),
        );
      case OrderStatus.all:
        return const _ChipStyle(
          bgColor: Color(0xFFEFF6FF),
          textColor: Color(0xFF2563EB),
          borderColor: Color(0xFFBFDBFE),
          dotColor: Color(0xFF2563EB),
        );
    }
  }
}

class _ChipStyle {
  final Color bgColor;
  final Color textColor;
  final Color borderColor;
  final Color dotColor;

  const _ChipStyle({
    required this.bgColor,
    required this.textColor,
    required this.borderColor,
    required this.dotColor,
  });
}

