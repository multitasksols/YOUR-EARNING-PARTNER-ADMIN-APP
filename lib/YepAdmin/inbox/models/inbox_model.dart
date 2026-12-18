import 'package:flutter/material.dart';

enum UserApplicationStatus {
  pending,
  approved,
  rejected;

  String get label {
    switch (this) {
      case UserApplicationStatus.pending:
        return 'PENDING';
      case UserApplicationStatus.approved:
        return 'APPROVED';
      case UserApplicationStatus.rejected:
        return 'REJECTED';
    }
  }

  Color get color {
    switch (this) {
      case UserApplicationStatus.pending:
        return const Color(0xFFF59E0B);
      case UserApplicationStatus.approved:
        return const Color(0xFF10B981);
      case UserApplicationStatus.rejected:
        return const Color(0xFFEF4444);
    }
  }

  Color get bgColor {
    switch (this) {
      case UserApplicationStatus.pending:
        return const Color(0xFFFFFBEB);
      case UserApplicationStatus.approved:
        return const Color(0xFFECFDF5);
      case UserApplicationStatus.rejected:
        return const Color(0xFFFEF2F2);
    }
  }
}

class UserApprovalModel {
  final String id;
  final String applicantName;
  final String applicantEmail;
  final String phone;
  final String requestedRole;
  final String businessName;
  final String city;
  final String cnic;
  final UserApplicationStatus status;
  final String? rejectionReason;
  final DateTime submittedAt;
  final List<String> documents;

  const UserApprovalModel({
    required this.id,
    required this.applicantName,
    required this.applicantEmail,
    required this.phone,
    required this.requestedRole,
    required this.businessName,
    required this.city,
    required this.cnic,
    required this.status,
    this.rejectionReason,
    required this.submittedAt,
    this.documents = const [],
  });

  String get submittedDate =>
      '${submittedAt.day}/${submittedAt.month}/${submittedAt.year}';

  factory UserApprovalModel.fromJson(Map<String, dynamic> json) {
    UserApplicationStatus parsedStatus = UserApplicationStatus.pending;
    final statusRaw = (json['accountStatus'] ?? json['status'] ?? '')
        .toString()
        .toLowerCase();
    if (statusRaw == 'active' || statusRaw == 'approved') {
      parsedStatus = UserApplicationStatus.approved;
    } else if (statusRaw == 'rejected' ||
        statusRaw == 'deactivated' ||
        statusRaw == 'suspended') {
      parsedStatus = UserApplicationStatus.rejected;
    }

    DateTime parsedDate = DateTime.now();
    if (json['submittedAt'] != null ||
        json['createdAt'] != null ||
        json['registeredAt'] != null) {
      try {
        parsedDate = DateTime.parse(
            json['submittedAt'] ?? json['createdAt'] ?? json['registeredAt']);
      } catch (_) {}
    }

    final name = (json['applicantName'] ??
        json['name'] ??
        '${json['firstname'] ?? ''} ${json['lastname'] ?? ''}'.trim());

    return UserApprovalModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      applicantName: name.isNotEmpty ? name : 'Unnamed Applicant',
      applicantEmail:
          (json['applicantEmail'] ?? json['email'] ?? '').toString(),
      phone: (json['phone'] ?? json['whatsappNumber'] ?? 'N/A').toString(),
      requestedRole:
          (json['requestedRole'] ?? json['role'] ?? 'Store Owner').toString(),
      businessName: (json['businessName'] ??
              json['profession'] ??
              json['storeName'] ??
              'Independent Business')
          .toString(),
      city: (json['city'] ??
              json['areaOfLiving'] ??
              json['location'] ??
              'Pakistan')
          .toString(),
      cnic: (json['cnic'] ?? 'Verified Profile').toString(),
      status: parsedStatus,
      rejectionReason: json['rejectionReason']?.toString(),
      submittedAt: parsedDate,
      documents: json['documents'] is List
          ? (json['documents'] as List).map((e) => e.toString()).toList()
          : const ['CNIC Front & Back', 'Profile Verification'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'applicantName': applicantName,
      'applicantEmail': applicantEmail,
      'phone': phone,
      'requestedRole': requestedRole,
      'businessName': businessName,
      'city': city,
      'cnic': cnic,
      'status': status.name,
      'rejectionReason': rejectionReason,
      'submittedAt': submittedAt.toIso8601String(),
      'documents': documents,
    };
  }

  UserApprovalModel copyWith({
    String? id,
    String? applicantName,
    String? applicantEmail,
    String? phone,
    String? requestedRole,
    String? businessName,
    String? city,
    String? cnic,
    UserApplicationStatus? status,
    String? rejectionReason,
    DateTime? submittedAt,
    List<String>? documents,
  }) {
    return UserApprovalModel(
      id: id ?? this.id,
      applicantName: applicantName ?? this.applicantName,
      applicantEmail: applicantEmail ?? this.applicantEmail,
      phone: phone ?? this.phone,
      requestedRole: requestedRole ?? this.requestedRole,
      businessName: businessName ?? this.businessName,
      city: city ?? this.city,
      cnic: cnic ?? this.cnic,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      submittedAt: submittedAt ?? this.submittedAt,
      documents: documents ?? this.documents,
    );
  }
}

enum NotificationType {
  message,
  payment,
  system,
  approval;

  String get label {
    switch (this) {
      case NotificationType.message:
        return 'MESSAGE';
      case NotificationType.payment:
        return 'PAYMENT';
      case NotificationType.system:
        return 'SYSTEM';
      case NotificationType.approval:
        return 'APPROVAL';
    }
  }
}

class InboxNotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;

  const InboxNotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.isRead,
  });

  factory InboxNotificationModel.fromJson(Map<String, dynamic> json) {
    NotificationType parsedType = NotificationType.system;
    final typeStr = (json['type'] ?? '').toString().toLowerCase();
    if (typeStr.contains('msg') ||
        typeStr.contains('message') ||
        typeStr.contains('chat')) {
      parsedType = NotificationType.message;
    } else if (typeStr.contains('pay') ||
        typeStr.contains('withdraw') ||
        typeStr.contains('earn')) {
      parsedType = NotificationType.payment;
    } else if (typeStr.contains('approv') ||
        typeStr.contains('user') ||
        typeStr.contains('role')) {
      parsedType = NotificationType.approval;
    }

    DateTime parsedDate = DateTime.now();
    if (json['timestamp'] != null || json['createdAt'] != null) {
      try {
        parsedDate = DateTime.parse(json['timestamp'] ?? json['createdAt']);
      } catch (_) {}
    }

    return InboxNotificationModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? 'System Notification').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      type: parsedType,
      timestamp: parsedDate,
      isRead: json['isRead'] == true || json['read'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
    };
  }

  InboxNotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return InboxNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
