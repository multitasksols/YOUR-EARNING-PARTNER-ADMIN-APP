import 'package:flutter/material.dart';

enum BankingStatus {
  linked,
  notLinked,
  pending;

  String get label {
    switch (this) {
      case BankingStatus.linked:
        return 'LINKED';
      case BankingStatus.notLinked:
        return 'NOT LINKED';
      case BankingStatus.pending:
        return 'PENDING';
    }
  }

  Color get color {
    switch (this) {
      case BankingStatus.linked:
        return const Color(0xFF10B981);
      case BankingStatus.notLinked:
        return const Color(0xFFEF4444);
      case BankingStatus.pending:
        return const Color(0xFFF59E0B);
    }
  }

  static BankingStatus fromString(String? status) {
    if (status == null) return BankingStatus.notLinked;
    final lower = status.toLowerCase().trim();
    if (lower == 'linked' || lower == 'verified' || lower == 'active') {
      return BankingStatus.linked;
    }
    if (lower == 'pending' || lower == 'in_review') {
      return BankingStatus.pending;
    }
    return BankingStatus.notLinked;
  }
}

class PayeeAccountModel {
  final String id;
  final String name;
  final String email;
  final String initials;
  final double totalEarned;
  final double withdrawn;
  final double available;
  final BankingStatus bankingStatus;
  final String? bankName;
  final String? accountNumber;
  final String? accountTitle;
  final DateTime joinedDate;

  const PayeeAccountModel({
    required this.id,
    required this.name,
    required this.email,
    required this.initials,
    required this.totalEarned,
    required this.withdrawn,
    required this.available,
    required this.bankingStatus,
    this.bankName,
    this.accountNumber,
    this.accountTitle,
    required this.joinedDate,
  });

  bool get isBankLinked => bankingStatus == BankingStatus.linked;

  static String computeInitials(String displayName, [String? emailAddress]) {
    final clean = displayName.trim();
    if (clean.contains('@')) {
      return '${clean[0].toLowerCase()}.@';
    }
    if (emailAddress != null && emailAddress.trim().contains('@') && (clean.isEmpty || clean.toLowerCase() == emailAddress.trim().toLowerCase())) {
      return '${emailAddress.trim()[0].toLowerCase()}.@';
    }
    if (clean.isNotEmpty) {
      final parts = clean.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        return '${parts[0][0].toUpperCase()}.${parts[1][0].toUpperCase()}';
      }
      if (clean.length >= 2) {
        return clean.substring(0, 2).toUpperCase();
      }
      return clean.toUpperCase();
    }
    return 'U';
  }

  factory PayeeAccountModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map ? Map<String, dynamic>.from(json['user']) : null;

    // 1. Resolve ID
    final id = json['_id']?.toString() ??
        json['id']?.toString() ??
        userMap?['_id']?.toString() ??
        userMap?['id']?.toString() ??
        '';

    // 2. Resolve Name
    String resolvedName = '';
    if (json['name'] != null && json['name'].toString().trim().isNotEmpty) {
      resolvedName = json['name'].toString().trim();
    } else if (userMap != null && userMap['name'] != null && userMap['name'].toString().trim().isNotEmpty) {
      resolvedName = userMap['name'].toString().trim();
    } else if (userMap != null && (userMap['firstname'] != null || userMap['lastname'] != null)) {
      final fn = userMap['firstname']?.toString().trim() ?? '';
      final ln = userMap['lastname']?.toString().trim() ?? '';
      resolvedName = '$fn $ln'.trim();
    } else if (json['firstname'] != null || json['lastname'] != null) {
      final fn = json['firstname']?.toString().trim() ?? '';
      final ln = json['lastname']?.toString().trim() ?? '';
      resolvedName = '$fn $ln'.trim();
    } else if (json['username'] != null && json['username'].toString().trim().isNotEmpty) {
      resolvedName = json['username'].toString().trim();
    } else if (userMap != null && userMap['username'] != null && userMap['username'].toString().trim().isNotEmpty) {
      resolvedName = userMap['username'].toString().trim();
    } else if (json['email'] != null) {
      resolvedName = json['email'].toString().trim();
    } else if (userMap != null && userMap['email'] != null) {
      resolvedName = userMap['email'].toString().trim();
    }

    // 3. Resolve Email
    final email = json['email']?.toString().trim() ??
        userMap?['email']?.toString().trim() ??
        json['payeeEmail']?.toString().trim() ??
        '';

    // 4. Resolve Initials
    final initials = json['initials']?.toString() ?? computeInitials(resolvedName, email);

    // 5. Wallet & Balance breakdown
    final wallet = json['wallet'] is Map
        ? Map<String, dynamic>.from(json['wallet'])
        : (userMap?['wallet'] is Map
            ? Map<String, dynamic>.from(userMap!['wallet'])
            : null);

    final totalEarned = (num.tryParse(json['totalEarned']?.toString() ??
            json['totalEarnings']?.toString() ??
            wallet?['totalEarnings']?.toString() ??
            wallet?['totalEarned']?.toString() ??
            json['earnings']?.toString() ??
            '0') ??
        0.0).toDouble();

    final withdrawn = (num.tryParse(json['withdrawn']?.toString() ??
            json['totalWithdrawals']?.toString() ??
            wallet?['totalWithdrawals']?.toString() ??
            wallet?['withdrawn']?.toString() ??
            '0') ??
        0.0).toDouble();

    final available = (num.tryParse(json['available']?.toString() ??
            json['availableBalance']?.toString() ??
            wallet?['availableBalance']?.toString() ??
            wallet?['balance']?.toString() ??
            json['balance']?.toString() ??
            '${(totalEarned - withdrawn).clamp(0.0, double.infinity)}') ??
        0.0).toDouble();

    // 6. Bank Details
    final bankObj = json['bankDetails'] is Map
        ? Map<String, dynamic>.from(json['bankDetails'])
        : (userMap?['bankDetails'] is Map
            ? Map<String, dynamic>.from(userMap!['bankDetails'])
            : (json['bankInfo'] is Map
                ? Map<String, dynamic>.from(json['bankInfo'])
                : (userMap?['bankInfo'] is Map
                    ? Map<String, dynamic>.from(userMap!['bankInfo'])
                    : null)));

    String? bankName = bankObj?['bankName']?.toString() ??
        json['bankName']?.toString() ??
        userMap?['bankName']?.toString();
    if (bankName != null && (bankName.trim().isEmpty || bankName.trim().toUpperCase() == 'N/A')) {
      bankName = null;
    }

    String? accountNumber = bankObj?['accountNumber']?.toString() ??
        json['accountNumber']?.toString() ??
        userMap?['accountNumber']?.toString();
    if (accountNumber != null && (accountNumber.trim().isEmpty || accountNumber.trim().toUpperCase() == 'N/A')) {
      accountNumber = null;
    } else if (accountNumber != null) {
      final clean = accountNumber.trim();
      if (!clean.startsWith('...') && clean.length > 4) {
        accountNumber = '...${clean.substring(clean.length - 4)}';
      }
    }

    final accountTitle = bankObj?['accountHolder']?.toString() ??
        bankObj?['accountTitle']?.toString() ??
        json['accountHolder']?.toString() ??
        json['accountTitle']?.toString() ??
        userMap?['accountHolder']?.toString() ??
        userMap?['accountTitle']?.toString();

    // 7. Banking Status
    BankingStatus status;
    if (json['bankingStatus'] != null) {
      status = BankingStatus.fromString(json['bankingStatus'].toString());
    } else if (bankName != null && bankName.trim().isNotEmpty &&
        accountNumber != null && accountNumber.trim().isNotEmpty) {
      status = BankingStatus.linked;
    } else {
      status = BankingStatus.notLinked;
    }

    // 8. Joined Date
    DateTime joined = DateTime.now();
    final rawDate = json['createdAt'] ?? userMap?['createdAt'] ?? json['joinedDate'] ?? json['joinedAt'];
    if (rawDate != null) {
      joined = DateTime.tryParse(rawDate.toString()) ?? DateTime.now();
    }

    return PayeeAccountModel(
      id: id,
      name: resolvedName.isEmpty ? 'User' : resolvedName,
      email: email,
      initials: initials,
      totalEarned: totalEarned,
      withdrawn: withdrawn,
      available: available,
      bankingStatus: status,
      bankName: bankName,
      accountNumber: accountNumber,
      accountTitle: accountTitle,
      joinedDate: joined,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'initials': initials,
      'totalEarned': totalEarned,
      'withdrawn': withdrawn,
      'available': available,
      'bankingStatus': bankingStatus.name,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'accountTitle': accountTitle,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }

  PayeeAccountModel copyWith({
    String? id,
    String? name,
    String? email,
    String? initials,
    double? totalEarned,
    double? withdrawn,
    double? available,
    BankingStatus? bankingStatus,
    String? bankName,
    String? accountNumber,
    String? accountTitle,
    DateTime? joinedDate,
  }) {
    return PayeeAccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      initials: initials ?? this.initials,
      totalEarned: totalEarned ?? this.totalEarned,
      withdrawn: withdrawn ?? this.withdrawn,
      available: available ?? this.available,
      bankingStatus: bankingStatus ?? this.bankingStatus,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      accountTitle: accountTitle ?? this.accountTitle,
      joinedDate: joinedDate ?? this.joinedDate,
    );
  }
}

class PaymentModel {
  final String id;
  final String payeeName;
  final String payeeEmail;
  final double amount;
  final String status;
  final DateTime requestedAt;
  final DateTime? processedAt;
  final String? transactionId;

  const PaymentModel({
    required this.id,
    required this.payeeName,
    required this.payeeEmail,
    required this.amount,
    required this.status,
    required this.requestedAt,
    this.processedAt,
    this.transactionId,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map ? Map<String, dynamic>.from(json['user']) : null;
    final payeeName = user?['name'] ??
        json['payeeName'] ??
        '${user?['firstname'] ?? ''} ${user?['lastname'] ?? ''}'.trim();
    final payeeEmail = user?['email'] ?? json['payeeEmail'] ?? '';

    return PaymentModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      payeeName: payeeName.isEmpty ? 'User' : payeeName,
      payeeEmail: payeeEmail.toString(),
      amount: (num.tryParse(json['amount']?.toString() ?? '0') ?? 0.0).toDouble(),
      status: json['status']?.toString() ?? 'pending',
      requestedAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      processedAt: json['processedAt'] != null ? DateTime.tryParse(json['processedAt'].toString()) : null,
      transactionId: json['transactionId']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'payeeName': payeeName,
      'payeeEmail': payeeEmail,
      'amount': amount,
      'status': status,
      'requestedAt': requestedAt.toIso8601String(),
      'processedAt': processedAt?.toIso8601String(),
      'transactionId': transactionId,
    };
  }
}

enum PayoutStatus {
  pending,
  processing,
  completed,
  failed,
  reversed;

  String get label {
    switch (this) {
      case PayoutStatus.pending:
        return 'PENDING';
      case PayoutStatus.processing:
        return 'PROCESSING';
      case PayoutStatus.completed:
        return 'COMPLETED';
      case PayoutStatus.failed:
        return 'FAILED';
      case PayoutStatus.reversed:
        return 'REVERSED';
    }
  }

  static PayoutStatus fromString(String? status) {
    if (status == null) return PayoutStatus.pending;
    final lower = status.toLowerCase().trim();
    if (lower == 'completed' || lower == 'approved' || lower == 'paid' || lower == 'success') {
      return PayoutStatus.completed;
    }
    if (lower == 'processing' || lower == 'in_progress') {
      return PayoutStatus.processing;
    }
    if (lower == 'failed' || lower == 'rejected') {
      return PayoutStatus.failed;
    }
    if (lower == 'reversed' || lower == 'cancelled' || lower == 'refunded') {
      return PayoutStatus.reversed;
    }
    return PayoutStatus.pending;
  }
}

class TransactionLogModel {
  final String id;
  final String payeeId;
  final String payeeName;
  final String payeeEmail;
  final double amount;
  final String bankName;
  final String accountNumber;
  final DateTime date;
  final PayoutStatus status;
  final String referenceNote;

  const TransactionLogModel({
    required this.id,
    required this.payeeId,
    required this.payeeName,
    required this.payeeEmail,
    required this.amount,
    required this.bankName,
    required this.accountNumber,
    required this.date,
    required this.status,
    required this.referenceNote,
  });

  factory TransactionLogModel.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map ? Map<String, dynamic>.from(json['user']) : null;
    final payeeId = user?['_id']?.toString() ??
        user?['id']?.toString() ??
        json['userId']?.toString() ??
        json['payeeId']?.toString() ??
        '';

    String payeeName = '';
    if (user != null) {
      if (user['name'] != null && user['name'].toString().trim().isNotEmpty) {
        payeeName = user['name'].toString().trim();
      } else {
        final fn = user['firstname']?.toString().trim() ?? '';
        final ln = user['lastname']?.toString().trim() ?? '';
        payeeName = '$fn $ln'.trim();
      }
    }
    if (payeeName.isEmpty) {
      payeeName = json['payeeName']?.toString() ?? json['userName']?.toString() ?? 'User';
    }

    final payeeEmail = user?['email']?.toString() ?? json['payeeEmail']?.toString() ?? json['email']?.toString() ?? '';

    final bankObj = json['bankDetails'] is Map ? Map<String, dynamic>.from(json['bankDetails']) : null;
    final bankName = bankObj?['bankName']?.toString() ?? json['bankName']?.toString() ?? 'Bank Transfer';
    final accountNumber = bankObj?['accountNumber']?.toString() ?? json['accountNumber']?.toString() ?? 'N/A';

    final rawDate = json['createdAt'] ?? json['date'] ?? json['updatedAt'];
    final date = rawDate != null ? (DateTime.tryParse(rawDate.toString()) ?? DateTime.now()) : DateTime.now();

    final statusStr = json['status']?.toString() ?? 'completed';
    final status = PayoutStatus.fromString(statusStr);

    final refNote = json['referenceNote']?.toString() ??
        json['reference']?.toString() ??
        json['description']?.toString() ??
        json['note']?.toString() ??
        'Payout disbursement';

    final id = json['transactionId']?.toString() ??
        json['id']?.toString() ??
        json['_id']?.toString() ??
        'TRX-${DateTime.now().millisecondsSinceEpoch}';

    return TransactionLogModel(
      id: id,
      payeeId: payeeId,
      payeeName: payeeName,
      payeeEmail: payeeEmail,
      amount: (num.tryParse(json['amount']?.toString() ?? '0') ?? 0.0).toDouble(),
      bankName: bankName,
      accountNumber: accountNumber,
      date: date,
      status: status,
      referenceNote: refNote,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'payeeId': payeeId,
      'payeeName': payeeName,
      'payeeEmail': payeeEmail,
      'amount': amount,
      'bankName': bankName,
      'accountNumber': accountNumber,
      'date': date.toIso8601String(),
      'status': status.name,
      'referenceNote': referenceNote,
    };
  }
}
