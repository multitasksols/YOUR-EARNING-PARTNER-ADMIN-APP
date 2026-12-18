import 'package:flutter/material.dart';

enum MessageSender {
  user,
  admin;

  String get label {
    switch (this) {
      case MessageSender.user:
        return 'USER';
      case MessageSender.admin:
        return 'ADMIN';
    }
  }
}

enum TicketPriority {
  low,
  medium,
  normal,
  high,
  urgent;

  String get label {
    switch (this) {
      case TicketPriority.low:
        return 'LOW';
      case TicketPriority.medium:
        return 'MEDIUM';
      case TicketPriority.normal:
        return 'NORMAL';
      case TicketPriority.high:
        return 'HIGH';
      case TicketPriority.urgent:
        return 'URGENT';
    }
  }

  Color get color {
    switch (this) {
      case TicketPriority.low:
        return const Color(0xFF10B981);
      case TicketPriority.medium:
        return const Color(0xFF2563EB);
      case TicketPriority.normal:
        return const Color(0xFF64748B);
      case TicketPriority.high:
        return const Color(0xFFF59E0B);
      case TicketPriority.urgent:
        return const Color(0xFFEF4444);
    }
  }
}

enum TicketStatus {
  open,
  pending,
  inProgress,
  resolved,
  closed;

  String get label {
    switch (this) {
      case TicketStatus.open:
        return 'OPEN';
      case TicketStatus.pending:
        return 'PENDING';
      case TicketStatus.inProgress:
        return 'IN PROGRESS';
      case TicketStatus.resolved:
        return 'RESOLVED';
      case TicketStatus.closed:
        return 'CLOSED';
    }
  }

  Color get color {
    switch (this) {
      case TicketStatus.open:
        return const Color(0xFF2563EB);
      case TicketStatus.pending:
        return const Color(0xFFF59E0B);
      case TicketStatus.inProgress:
        return const Color(0xFFF59E0B);
      case TicketStatus.resolved:
        return const Color(0xFF10B981);
      case TicketStatus.closed:
        return const Color(0xFF64748B);
    }
  }
}

class SupportMessage {
  final String id;
  final MessageSender sender;
  final String text;
  final DateTime timestamp;
  final String senderName;

  const SupportMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    required this.senderName,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    DateTime parsedTime = DateTime.now();
    for (final timeKey in ['createdAt', 'timestamp', 'date', 'sentAt', 'time']) {
      if (json[timeKey] != null) {
        try {
          parsedTime = DateTime.parse(json[timeKey].toString());
          break;
        } catch (_) {}
      }
    }

    final senderRaw = json['sender'];
    String senderStr = '';
    String senderName = '';
    bool isAdmin = false;

    if (json['isAdmin'] == true ||
        json['isFromAdmin'] == true ||
        json['fromAdmin'] == true ||
        (json['senderModel'] ?? '').toString().toLowerCase() == 'admin' ||
        (json['senderType'] ?? '').toString().toLowerCase() == 'admin' ||
        (json['role'] ?? '').toString().toLowerCase() == 'admin' ||
        (json['type'] ?? '').toString().toLowerCase() == 'admin') {
      isAdmin = true;
    }

    if (senderRaw is Map<String, dynamic>) {
      final role = (senderRaw['role'] ?? senderRaw['type'] ?? '').toString().toLowerCase();
      final model = (senderRaw['model'] ?? senderRaw['senderModel'] ?? '').toString().toLowerCase();
      if (role.contains('admin') || role.contains('support') || model.contains('admin')) {
        isAdmin = true;
      }
      senderName = (senderRaw['name'] ?? senderRaw['userName'] ?? senderRaw['fullName'] ?? '').toString();
    } else if (senderRaw != null) {
      senderStr = senderRaw.toString().toLowerCase();
      if (senderStr.contains('admin') || senderStr.contains('support') || senderStr.contains('agent')) {
        isAdmin = true;
      }
    }

    final text = (json['text'] ??
            json['message'] ??
            json['content'] ??
            json['body'] ??
            json['msg'] ??
            json['reply'] ??
            '')
        .toString();

    final name = senderName.isNotEmpty
        ? senderName
        : (json['senderName'] ?? (isAdmin ? 'Admin Desk' : 'User')).toString();

    return SupportMessage(
      id: (json['_id'] ?? json['id'] ?? DateTime.now().millisecondsSinceEpoch).toString(),
      sender: isAdmin ? MessageSender.admin : MessageSender.user,
      text: text,
      timestamp: parsedTime,
      senderName: name,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender': sender.name,
      'text': text,
      'timestamp': timestamp.toIso8601String(),
      'senderName': senderName,
    };
  }
}

class SupportTicketModel {
  final String id;
  final String userName;
  final String userEmail;
  final String userInitials;
  final bool isGuest;
  final bool isQuery;
  final int unreadCount;
  final String subtitlePreview;
  final String subject;
  final TicketPriority priority;
  final TicketStatus status;
  final String category;
  final DateTime createdAt;
  final DateTime lastMessageAt;
  final bool isUnread;
  final List<SupportMessage> messages;

  const SupportTicketModel({
    required this.id,
    required this.userName,
    required this.userEmail,
    required this.userInitials,
    this.isGuest = false,
    this.isQuery = false,
    this.unreadCount = 0,
    required this.subtitlePreview,
    required this.subject,
    required this.priority,
    required this.status,
    required this.category,
    required this.createdAt,
    required this.lastMessageAt,
    required this.isUnread,
    required this.messages,
  });

  String get lastMessagePreview =>
      subtitlePreview.isNotEmpty ? subtitlePreview : (messages.isNotEmpty ? messages.last.text : subject);

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'];
    final guestRaw = json['guest'];
    final guestInfoRaw = json['guestInfo'] ?? json['userInfo'] ?? json['participant'];

    final userMap = userRaw is Map<String, dynamic> ? userRaw : null;
    final guestMap = guestRaw is Map<String, dynamic> ? guestRaw : null;
    final guestInfoMap = guestInfoRaw is Map<String, dynamic> ? guestInfoRaw : null;

    final bool isGuest = json['isGuest'] == true ||
        guestRaw != null ||
        (json['senderType'] ?? '').toString().toLowerCase() == 'guest' ||
        (json['role'] ?? '').toString().toLowerCase() == 'guest';

    final bool isQuery = json['isQuery'] == true ||
        json['queryType'] != null ||
        json['storeConcept'] != null ||
        (json['type'] ?? '').toString().toLowerCase().contains('query');

    // Extract potential names from all possible backend structures
    String? guestNameFromRaw;
    if (guestRaw is String && guestRaw.trim().isNotEmpty) {
      guestNameFromRaw = guestRaw.trim();
    } else if (guestMap != null) {
      guestNameFromRaw = (guestMap['name'] ??
              guestMap['guestName'] ??
              guestMap['userName'] ??
              guestMap['fullName'] ??
              guestMap['email'])
          ?.toString();
    }

    String? userNameFromRaw;
    if (userRaw is String && userRaw.trim().isNotEmpty) {
      userNameFromRaw = userRaw.trim();
    } else if (userMap != null) {
      userNameFromRaw = (userMap['name'] ??
              userMap['userName'] ??
              userMap['fullName'] ??
              userMap['displayName'] ??
              userMap['email'])
          ?.toString();
    }

    String? infoNameFromRaw;
    if (guestInfoMap != null) {
      infoNameFromRaw = (guestInfoMap['name'] ??
              guestInfoMap['userName'] ??
              guestInfoMap['fullName'] ??
              guestInfoMap['email'])
          ?.toString();
    }

    final senderRaw = json['sender'];
    String? senderNameFromRaw;
    if (senderRaw is String &&
        senderRaw.trim().isNotEmpty &&
        !senderRaw.toLowerCase().contains('admin')) {
      senderNameFromRaw = senderRaw.trim();
    } else if (senderRaw is Map<String, dynamic>) {
      final sName = (senderRaw['name'] ?? senderRaw['userName'] ?? senderRaw['fullName'])?.toString();
      final sRole = (senderRaw['role'] ?? senderRaw['type'] ?? '').toString().toLowerCase();
      if (!sRole.contains('admin') && sName != null && sName.trim().isNotEmpty) {
        senderNameFromRaw = sName.trim();
      }
    }

    // Resolve name in order of specificity
    String? resolvedName = json['guestName']?.toString() ??
        guestNameFromRaw ??
        json['userName']?.toString() ??
        userNameFromRaw ??
        infoNameFromRaw ??
        json['name']?.toString() ??
        json['fullName']?.toString() ??
        json['contactName']?.toString() ??
        json['customerName']?.toString() ??
        json['displayName']?.toString() ??
        senderNameFromRaw ??
        json['email']?.toString() ??
        json['userEmail']?.toString() ??
        json['guestEmail']?.toString();

    // If resolved name is missing or generic 'User', check inside conversation messages
    if (resolvedName == null ||
        resolvedName.trim().isEmpty ||
        resolvedName.trim().toLowerCase() == 'user') {
      final rawMsgs = json['messages'] ?? json['conversation'] ?? json['chats'];
      if (rawMsgs is List) {
        for (final m in rawMsgs) {
          if (m is Map<String, dynamic>) {
            final sName = m['senderName'] ??
                (m['sender'] is Map ? m['sender']['name'] : null) ??
                (m['sender'] is String && !m['sender'].toString().toLowerCase().contains('admin')
                    ? m['sender']
                    : null);
            if (sName != null) {
              final sStr = sName.toString().trim();
              if (sStr.isNotEmpty &&
                  !sStr.toLowerCase().contains('admin') &&
                  sStr.toLowerCase() != 'user') {
                resolvedName = sStr;
                break;
              }
            }
          }
        }
      }
    }

    String name = (resolvedName != null && resolvedName.trim().isNotEmpty)
        ? resolvedName.trim()
        : (isGuest ? 'Guest' : 'User');

    // Filter out 24-character hexadecimal MongoDB ObjectIds if accidentally used as name
    if (name.length == 24 && RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(name)) {
      if (json['email'] != null && json['email'].toString().isNotEmpty) {
        name = json['email'].toString();
      } else if (isGuest) {
        name = 'Guest';
      } else {
        name = 'User';
      }
    }

    // Format guest suffix (matching website: "xn (Guest)", "Zeeshan (Guest)", "Sik (Guest)")
    if (isGuest) {
      if (!name.toLowerCase().contains('guest')) {
        name = '$name (Guest)';
      }
    }

    String initials = 'U';
    if (name.contains('@')) {
      initials = 'u@';
    } else {
      final cleanName = name.replaceAll(RegExp(r'\s*\([Gg]uest\)\s*'), '').trim();
      final parts = cleanName.split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (cleanName.isNotEmpty) {
        initials = cleanName.substring(0, cleanName.length >= 2 ? 2 : 1).toUpperCase();
      }
    }

    final email = (json['userEmail'] ??
            json['email'] ??
            json['guestEmail'] ??
            userMap?['email'] ??
            guestMap?['email'] ??
            'N/A')
        .toString();

    final subject = (json['subject'] ??
            json['title'] ??
            json['lastMessage'] ??
            json['message'] ??
            'Support Inquiry')
        .toString();

    // Determine subtitle preview (matches "New Query Added" on queries or lastMessage text)
    String subtitle = (json['lastMessage'] ?? json['message'] ?? json['text'] ?? '').toString().trim();
    if (subtitle.isEmpty || (isQuery && json['reply'] == null)) {
      subtitle = 'New Query Added';
    }

    final int unreadNum = json['unreadCount'] is num
        ? (json['unreadCount'] as num).toInt()
        : (json['isUnread'] == true || json['isRead'] == false || json['unread'] == true ? 1 : 0);

    TicketPriority priority = TicketPriority.normal;
    final prioStr = (json['priority'] ?? '').toString().toLowerCase();
    if (prioStr.contains('urg')) {
      priority = TicketPriority.urgent;
    } else if (prioStr.contains('high')) {
      priority = TicketPriority.high;
    } else if (prioStr.contains('med')) {
      priority = TicketPriority.medium;
    } else if (prioStr.contains('low')) {
      priority = TicketPriority.low;
    }

    TicketStatus status = TicketStatus.open;
    final statStr = (json['status'] ?? '').toString().toLowerCase();
    if (statStr.contains('pend') || statStr == 'new') {
      status = TicketStatus.pending;
    } else if (statStr.contains('prog') || statStr.contains('review')) {
      status = TicketStatus.inProgress;
    } else if (statStr.contains('resolv')) {
      status = TicketStatus.resolved;
    } else if (statStr.contains('close')) {
      status = TicketStatus.closed;
    } else if (statStr == 'open') {
      status = TicketStatus.open;
    }

    final category = (json['category'] ??
            json['queryType'] ??
            json['type'] ??
            (isQuery ? 'Contact Query' : 'General Support'))
        .toString();

    DateTime createdAt = DateTime.now();
    if (json['createdAt'] != null || json['timestamp'] != null) {
      try {
        createdAt = DateTime.parse(json['createdAt'] ?? json['timestamp']);
      } catch (_) {}
    }

    DateTime lastMessageAt = createdAt;
    if (json['updatedAt'] != null || json['lastMessageAt'] != null) {
      try {
        lastMessageAt = DateTime.parse(json['updatedAt'] ?? json['lastMessageAt']);
      } catch (_) {}
    }

    final isUnread = unreadNum > 0 || json['isUnread'] == true || json['isRead'] == false;

    List<SupportMessage> messagesList = [];
    final rawMsgs = json['messages'] ?? json['conversation'] ?? json['chats'] ?? json['replies'];
    if (rawMsgs is List) {
      for (final m in rawMsgs) {
        if (m is Map<String, dynamic>) {
          messagesList.add(SupportMessage.fromJson(m));
        }
      }
    }

    if (messagesList.isEmpty) {
      final initialText = json['message'] ?? json['lastMessage'] ?? json['text'] ?? subject;
      if (initialText != null && initialText.toString().trim().isNotEmpty) {
        messagesList.add(SupportMessage(
          id: 'MSG-001',
          sender: MessageSender.user,
          text: initialText.toString(),
          timestamp: createdAt,
          senderName: name,
        ));
      }
      if (json['reply'] != null && json['reply'].toString().trim().isNotEmpty) {
        DateTime repliedAt = lastMessageAt;
        if (json['repliedAt'] != null) {
          try {
            repliedAt = DateTime.parse(json['repliedAt'].toString());
          } catch (_) {}
        }
        messagesList.add(SupportMessage(
          id: 'MSG-002',
          sender: MessageSender.admin,
          text: json['reply'].toString(),
          timestamp: repliedAt,
          senderName: 'Admin Desk',
        ));
      }
    }

    return SupportTicketModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userName: name,
      userEmail: email,
      userInitials: initials,
      isGuest: isGuest,
      isQuery: isQuery,
      unreadCount: unreadNum,
      subtitlePreview: subtitle,
      subject: subject,
      priority: priority,
      status: status,
      category: category,
      createdAt: createdAt,
      lastMessageAt: lastMessageAt,
      isUnread: isUnread,
      messages: messagesList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'userEmail': userEmail,
      'userInitials': userInitials,
      'isGuest': isGuest,
      'isQuery': isQuery,
      'unreadCount': unreadCount,
      'subtitlePreview': subtitlePreview,
      'subject': subject,
      'priority': priority.name,
      'status': status.name,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'lastMessageAt': lastMessageAt.toIso8601String(),
      'isUnread': isUnread,
      'messages': messages.map((m) => m.toJson()).toList(),
    };
  }

  SupportTicketModel copyWith({
    String? id,
    String? userName,
    String? userEmail,
    String? userInitials,
    bool? isGuest,
    bool? isQuery,
    int? unreadCount,
    String? subtitlePreview,
    String? subject,
    TicketPriority? priority,
    TicketStatus? status,
    String? category,
    DateTime? createdAt,
    DateTime? lastMessageAt,
    bool? isUnread,
    List<SupportMessage>? messages,
  }) {
    return SupportTicketModel(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userInitials: userInitials ?? this.userInitials,
      isGuest: isGuest ?? this.isGuest,
      isQuery: isQuery ?? this.isQuery,
      unreadCount: unreadCount ?? this.unreadCount,
      subtitlePreview: subtitlePreview ?? this.subtitlePreview,
      subject: subject ?? this.subject,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      isUnread: isUnread ?? this.isUnread,
      messages: messages ?? this.messages,
    );
  }
}
