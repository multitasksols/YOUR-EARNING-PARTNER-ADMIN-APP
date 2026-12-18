import 'package:flutter/material.dart';

enum CategoryApprovalStatus {
  pending,
  approved,
  rejected;

  String get label {
    switch (this) {
      case CategoryApprovalStatus.pending:
        return 'PENDING';
      case CategoryApprovalStatus.approved:
        return 'APPROVED';
      case CategoryApprovalStatus.rejected:
        return 'REJECTED';
    }
  }

  Color get color {
    switch (this) {
      case CategoryApprovalStatus.pending:
        return const Color(0xFFF59E0B);
      case CategoryApprovalStatus.approved:
        return const Color(0xFF10B981);
      case CategoryApprovalStatus.rejected:
        return const Color(0xFFEF4444);
    }
  }
}

class CategoryApprovalModel {
  final String id;
  final String vendorName;
  final String vendorRole;
  final String requestedCategoryName;
  final String proposedParentName;
  final String proposedDomain;
  final String reason;
  final DateTime submittedDate;
  final CategoryApprovalStatus status;
  final IconData icon;
  final Color iconColor;

  const CategoryApprovalModel({
    required this.id,
    required this.vendorName,
    required this.vendorRole,
    required this.requestedCategoryName,
    required this.proposedParentName,
    required this.proposedDomain,
    required this.reason,
    required this.submittedDate,
    required this.status,
    required this.icon,
    required this.iconColor,
  });

  CategoryApprovalModel copyWith({
    String? id,
    String? vendorName,
    String? vendorRole,
    String? requestedCategoryName,
    String? proposedParentName,
    String? proposedDomain,
    String? reason,
    DateTime? submittedDate,
    CategoryApprovalStatus? status,
    IconData? icon,
    Color? iconColor,
  }) {
    return CategoryApprovalModel(
      id: id ?? this.id,
      vendorName: vendorName ?? this.vendorName,
      vendorRole: vendorRole ?? this.vendorRole,
      requestedCategoryName: requestedCategoryName ?? this.requestedCategoryName,
      proposedParentName: proposedParentName ?? this.proposedParentName,
      proposedDomain: proposedDomain ?? this.proposedDomain,
      reason: reason ?? this.reason,
      submittedDate: submittedDate ?? this.submittedDate,
      status: status ?? this.status,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
    );
  }
}
