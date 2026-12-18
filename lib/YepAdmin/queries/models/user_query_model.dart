import 'package:flutter/material.dart';

enum QueryType {
  general,
  storeRelated;

  String get label {
    switch (this) {
      case QueryType.general:
        return 'General';
      case QueryType.storeRelated:
        return 'Store';
    }
  }

  Color get color {
    switch (this) {
      case QueryType.general:
        return const Color(0xFF2563EB); // Blue
      case QueryType.storeRelated:
        return const Color(0xFF9333EA); // Purple / Pink
    }
  }

  Color get backgroundColor {
    switch (this) {
      case QueryType.general:
        return const Color(0xFFEFF6FF); // Light blue
      case QueryType.storeRelated:
        return const Color(0xFFFAF5FF); // Light purple
    }
  }
}

enum QueryStatus {
  pending,
  inProgress,
  resolved,
  closed;

  String get label {
    switch (this) {
      case QueryStatus.pending:
        return 'Pending';
      case QueryStatus.inProgress:
        return 'In Progress';
      case QueryStatus.resolved:
        return 'Resolved';
      case QueryStatus.closed:
        return 'Closed';
    }
  }

  Color get color {
    switch (this) {
      case QueryStatus.pending:
        return const Color(0xFFD97706); // Amber / Yellow
      case QueryStatus.inProgress:
        return const Color(0xFF2563EB); // Blue
      case QueryStatus.resolved:
        return const Color(0xFF059669); // Green
      case QueryStatus.closed:
        return const Color(0xFF64748B); // Slate
    }
  }

  Color get backgroundColor {
    switch (this) {
      case QueryStatus.pending:
        return const Color(0xFFFEF3C7);
      case QueryStatus.inProgress:
        return const Color(0xFFEFF6FF);
      case QueryStatus.resolved:
        return const Color(0xFFECFDF5);
      case QueryStatus.closed:
        return const Color(0xFFF1F5F9);
    }
  }
}

class UserQueryModel {
  final String id;
  final String userName;
  final String userEmail;
  final String? phone;
  final String userInitials;
  final QueryType type;
  final String? storeConcept;
  final String? storeName;
  final String subject;
  final String message;
  final QueryStatus status;
  final DateTime createdAt;
  final String? reply;
  final DateTime? repliedAt;

  const UserQueryModel({
    required this.id,
    required this.userName,
    required this.userEmail,
    this.phone,
    required this.userInitials,
    required this.type,
    this.storeConcept,
    this.storeName,
    required this.subject,
    required this.message,
    required this.status,
    required this.createdAt,
    this.reply,
    this.repliedAt,
  });

  factory UserQueryModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ??
            json['userName'] ??
            json['fullName'] ??
            json['contactName'] ??
            'User')
        .toString();

    String initials = 'U';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (name.isNotEmpty) {
      initials = name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
    }

    final typeStr = (json['queryType'] ?? json['type'] ?? '').toString().toLowerCase();
    final type = typeStr.contains('store')
        ? QueryType.storeRelated
        : QueryType.general;

    final statStr = (json['status'] ?? '').toString().toLowerCase();
    QueryStatus status = QueryStatus.pending;
    if (statStr.contains('resolv')) {
      status = QueryStatus.resolved;
    } else if (statStr.contains('prog') || statStr.contains('review') || statStr.contains('repli')) {
      status = QueryStatus.inProgress;
    } else if (statStr.contains('close')) {
      status = QueryStatus.closed;
    } else {
      status = QueryStatus.pending;
    }

    DateTime created = DateTime.now();
    if (json['createdAt'] != null || json['timestamp'] != null) {
      try {
        final val = json['createdAt'] ?? json['timestamp'];
        if (val is int) {
          created = DateTime.fromMillisecondsSinceEpoch(val);
        } else {
          created = DateTime.parse(val.toString());
        }
      } catch (_) {}
    }

    DateTime? repliedTime;
    if (json['repliedAt'] != null) {
      try {
        final val = json['repliedAt'];
        if (val is int) {
          repliedTime = DateTime.fromMillisecondsSinceEpoch(val);
        } else {
          repliedTime = DateTime.parse(val.toString());
        }
      } catch (_) {}
    }

    return UserQueryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userName: name,
      userEmail: (json['email'] ?? json['userEmail'] ?? '').toString(),
      phone: json['phone']?.toString(),
      userInitials: initials,
      type: type,
      storeConcept: json['storeConcept']?.toString() ?? json['concept']?.toString(),
      storeName: json['storeName']?.toString(),
      subject: (json['subject'] ?? json['title'] ?? 'General Inquiry').toString(),
      message: (json['message'] ?? json['text'] ?? '').toString(),
      status: status,
      createdAt: created,
      reply: json['reply']?.toString(),
      repliedAt: repliedTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': userName,
      'email': userEmail,
      'phone': phone,
      'queryType': type == QueryType.storeRelated ? 'StoreRelated' : 'General',
      'storeConcept': storeConcept,
      'storeName': storeName,
      'subject': subject,
      'message': message,
      'status': status.label,
      'createdAt': createdAt.toIso8601String(),
      'reply': reply,
      'repliedAt': repliedAt?.toIso8601String(),
    };
  }

  UserQueryModel copyWith({
    String? id,
    String? userName,
    String? userEmail,
    String? phone,
    String? userInitials,
    QueryType? type,
    String? storeConcept,
    String? storeName,
    String? subject,
    String? message,
    QueryStatus? status,
    DateTime? createdAt,
    String? reply,
    DateTime? repliedAt,
  }) {
    return UserQueryModel(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      phone: phone ?? this.phone,
      userInitials: userInitials ?? this.userInitials,
      type: type ?? this.type,
      storeConcept: storeConcept ?? this.storeConcept,
      storeName: storeName ?? this.storeName,
      subject: subject ?? this.subject,
      message: message ?? this.message,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      reply: reply ?? this.reply,
      repliedAt: repliedAt ?? this.repliedAt,
    );
  }
}
