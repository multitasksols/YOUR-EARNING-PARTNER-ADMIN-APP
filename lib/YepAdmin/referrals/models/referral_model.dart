import 'package:flutter/material.dart';

class ReferredUser {
  final String id;
  final String name;
  final String email;
  final DateTime joinedAt;
  final String? reward;
  final String? status;
  final String? avatar;

  const ReferredUser({
    required this.id,
    required this.name,
    required this.email,
    required this.joinedAt,
    this.reward,
    this.status,
    this.avatar,
  });

  String get formattedDate => '${joinedAt.day}/${joinedAt.month}/${joinedAt.year}';

  factory ReferredUser.fromJson(Map<String, dynamic> json) {
    String parseName(Map<String, dynamic> m) {
      final f = m['firstName']?.toString() ?? m['firstname']?.toString() ?? '';
      final l = m['lastName']?.toString() ?? m['lastname']?.toString() ?? '';
      final full = '$f $l'.trim();
      if (full.isNotEmpty) return full;
      return m['name']?.toString() ?? m['username']?.toString() ?? 'User';
    }

    DateTime parseDate(dynamic d) {
      if (d == null) return DateTime.now();
      if (d is DateTime) return d;
      return DateTime.tryParse(d.toString()) ?? DateTime.now();
    }

    String? parseImg(dynamic raw) {
      if (raw == null) return null;
      String? str;
      if (raw is String) str = raw.trim();
      if (raw is Map) str = (raw['url'] ?? raw['secure_url'])?.toString().trim();
      if (str == null || str.isEmpty || str.startsWith('data:')) return null;
      if (!str.startsWith('http')) {
        return 'https://api.yourearningpartner.com/${str.replaceFirst(RegExp(r"^/+"), "")}';
      }
      return str;
    }

    final userObj = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'])
        : (json['referredUser'] is Map
            ? Map<String, dynamic>.from(json['referredUser'])
            : json);

    final rewardVal = json['reward'] ?? json['commission'] ?? json['amount'] ?? userObj['reward'];
    String? rewardStr;
    if (rewardVal != null) {
      final numVal = num.tryParse(rewardVal.toString());
      rewardStr = numVal != null ? 'Rs. ${numVal.toStringAsFixed(0)}' : rewardVal.toString();
    }

    return ReferredUser(
      id: userObj['_id']?.toString() ?? userObj['id']?.toString() ?? json['_id']?.toString() ?? '',
      name: parseName(userObj),
      email: userObj['email']?.toString() ?? '',
      joinedAt: parseDate(json['createdAt'] ?? userObj['createdAt'] ?? json['joinedAt']),
      reward: rewardStr,
      status: json['status']?.toString() ?? userObj['status']?.toString(),
      avatar: parseImg(userObj['avatar'] ?? userObj['profilePicture'] ?? userObj['image']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'joinedAt': joinedAt.toIso8601String(),
    'reward': reward,
    'status': status,
    'avatar': avatar,
  };
}

class ReferralItemModel {
  String get initials {
    final parts = userName.trim().split(' ');
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return userName.isNotEmpty ? userName.substring(0, 1).toUpperCase() : '?';
  }

  String get referralLink => referralCode != null && referralCode!.isNotEmpty
      ? 'https://yep.app/ref/$referralCode'
      : 'https://yep.app/ref/$id';

  final String id;
  final String userName;
  final String userEmail;
  final String? referralCode;
  final int referredCount;
  final String? referredBy;
  final String? referredByEmail;
  final String? referredByAvatar;
  final double totalRewardEarned;
  final String status;
  final Color avatarColor;
  final List<ReferredUser>? referredUsers;
  final String? avatar;
  final String? phone;
  final DateTime? createdAt;

  const ReferralItemModel({
    required this.id,
    required this.userName,
    required this.userEmail,
    this.referralCode,
    required this.referredCount,
    this.referredBy,
    this.referredByEmail,
    this.referredByAvatar,
    required this.totalRewardEarned,
    required this.status,
    required this.avatarColor,
    this.referredUsers,
    this.avatar,
    this.phone,
    this.createdAt,
  });

  ReferralItemModel copyWith({
    String? id,
    String? userName,
    String? userEmail,
    String? referralCode,
    int? referredCount,
    String? referredBy,
    String? referredByEmail,
    String? referredByAvatar,
    double? totalRewardEarned,
    String? status,
    Color? avatarColor,
    List<ReferredUser>? referredUsers,
    String? avatar,
    String? phone,
    DateTime? createdAt,
  }) {
    return ReferralItemModel(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      referralCode: referralCode ?? this.referralCode,
      referredCount: referredCount ?? this.referredCount,
      referredBy: referredBy ?? this.referredBy,
      referredByEmail: referredByEmail ?? this.referredByEmail,
      referredByAvatar: referredByAvatar ?? this.referredByAvatar,
      totalRewardEarned: totalRewardEarned ?? this.totalRewardEarned,
      status: status ?? this.status,
      avatarColor: avatarColor ?? this.avatarColor,
      referredUsers: referredUsers ?? this.referredUsers,
      avatar: avatar ?? this.avatar,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory ReferralItemModel.fromJson(Map<String, dynamic> json) {
    String extractName(Map<String, dynamic>? obj) {
      if (obj == null) return '';
      final first = obj['firstName']?.toString() ?? obj['firstname']?.toString() ?? '';
      final last = obj['lastName']?.toString() ?? obj['lastname']?.toString() ?? '';
      final full = '$first $last'.trim();
      if (full.isNotEmpty) return full;
      return obj['username']?.toString() ?? obj['name']?.toString() ?? '';
    }

    String? parseImg(dynamic raw) {
      if (raw == null) return null;
      String? str;
      if (raw is String) str = raw.trim();
      if (raw is Map) str = (raw['url'] ?? raw['secure_url'])?.toString().trim();
      if (str == null || str.isEmpty || str.startsWith('data:')) return null;
      if (!str.startsWith('http')) {
        return 'https://api.yourearningpartner.com/${str.replaceFirst(RegExp(r"^/+"), "")}';
      }
      return str;
    }

    // Determine user object
    Map<String, dynamic>? userMap;
    if (json['user'] is Map) {
      userMap = Map<String, dynamic>.from(json['user']);
    } else if (json['referrer'] is Map && (json['referredUser'] != null || json['referred'] != null)) {
      userMap = Map<String, dynamic>.from(json['referrer']);
    }

    String userName = extractName(userMap);
    if (userName.isEmpty) userName = extractName(json);
    if (userName.isEmpty) userName = json['userName']?.toString() ?? json['name']?.toString() ?? 'User';

    String userEmail = userMap?['email']?.toString() ??
        json['userEmail']?.toString() ??
        json['email']?.toString() ??
        '';

    String? phone = userMap?['phone']?.toString() ?? json['phone']?.toString();

    // Determine referredBy (who referred this user)
    String? referredBy;
    String? referredByEmail;
    String? referredByAvatar;

    final rawReferredBy = json['referredBy'] ?? json['referrer'];
    if (rawReferredBy is Map) {
      final refMap = Map<String, dynamic>.from(rawReferredBy);
      final name = extractName(refMap);
      if (name.isNotEmpty) referredBy = name;
      referredByEmail = refMap['email']?.toString();
      referredByAvatar = parseImg(refMap['avatar'] ?? refMap['photo'] ?? refMap['image']);
    } else if (rawReferredBy != null) {
      final s = rawReferredBy.toString().trim();
      if (s.isNotEmpty && s.toLowerCase() != 'null' && s.toLowerCase() != 'undefined' && s.toLowerCase() != 'none') {
        referredBy = s;
      }
    }
    if (referredBy == null && json['referrerName'] != null) {
      referredBy = json['referrerName'].toString();
    }
    if (referredByEmail == null && json['referrerEmail'] != null) {
      referredByEmail = json['referrerEmail'].toString();
    }

    // Referral code
    String? referralCode = json['referralCode']?.toString() ??
        userMap?['referralCode']?.toString() ??
        json['code']?.toString();

    // Total reward earned
    final double reward = num.tryParse(json['totalRewardEarned']?.toString() ??
            json['reward']?.toString() ??
            json['commission']?.toString() ??
            json['amount']?.toString() ??
            json['earnings']?.toString() ??
            userMap?['totalRewardEarned']?.toString() ??
            '0')
        ?.toDouble() ??
        0.0;

    // Status normalization
    String rawStatus = (json['status'] ?? json['accountStatus'] ?? userMap?['status'] ?? 'Active').toString().trim();
    String normalizedStatus;
    final lowerStatus = rawStatus.toLowerCase();
    if (lowerStatus == 'completed' || lowerStatus == 'success' || lowerStatus == 'verified') {
      normalizedStatus = 'Completed';
    } else if (lowerStatus == 'active') {
      normalizedStatus = 'Active';
    } else if (lowerStatus.contains('pending') || lowerStatus == 'unverified') {
      normalizedStatus = 'Pending';
    } else {
      normalizedStatus = rawStatus.isNotEmpty ? '${rawStatus[0].toUpperCase()}${rawStatus.substring(1)}' : 'Active';
    }

    // Referred count
    int count = 0;
    if (json['referredCount'] != null) {
      count = num.tryParse(json['referredCount'].toString())?.toInt() ?? 0;
    } else if (json['totalReferrals'] != null) {
      count = num.tryParse(json['totalReferrals'].toString())?.toInt() ?? 0;
    } else if (json['referrals'] is List) {
      count = (json['referrals'] as List).length;
    } else if (json['referredUsers'] is List) {
      count = (json['referredUsers'] as List).length;
    }

    // Referred users list (if any)
    List<ReferredUser>? referredUsersList;
    final rawReferredList = json['referredUsers'] ?? json['referrals'] ?? json['invitedUsers'];
    if (rawReferredList is List && rawReferredList.isNotEmpty) {
      referredUsersList = rawReferredList
          .whereType<Map>()
          .map((e) => ReferredUser.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      if (count == 0) {
        count = referredUsersList.length;
      }
    }

    // Avatar
    final avatarUrl = parseImg(userMap?['avatar'] ??
        json['avatar'] ??
        json['photo'] ??
        json['profilePicture'] ??
        json['image'] ??
        userMap?['image']);

    // Generate consistent avatar color based on name/id
    final colors = [
      const Color(0xFF10B981), // Emerald
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFFF59E0B), // Amber
      const Color(0xFF06B6D4), // Cyan
      const Color(0xFF6366F1), // Indigo
    ];
    final colorIndex = (userName.hashCode.abs()) % colors.length;
    final avatarColor = colors[colorIndex];

    DateTime? createdAt;
    final dateRaw = json['createdAt'] ?? userMap?['createdAt'];
    if (dateRaw != null) {
      createdAt = DateTime.tryParse(dateRaw.toString());
    }

    return ReferralItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? userMap?['_id']?.toString() ?? '',
      userName: userName,
      userEmail: userEmail,
      referralCode: referralCode,
      referredCount: count,
      referredBy: referredBy,
      referredByEmail: referredByEmail,
      referredByAvatar: referredByAvatar,
      totalRewardEarned: reward,
      status: normalizedStatus,
      avatarColor: avatarColor,
      referredUsers: referredUsersList,
      avatar: avatarUrl,
      phone: phone,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userName': userName,
    'userEmail': userEmail,
    'referralCode': referralCode,
    'referredCount': referredCount,
    'referredBy': referredBy,
    'referredByEmail': referredByEmail,
    'referredByAvatar': referredByAvatar,
    'totalRewardEarned': totalRewardEarned,
    'status': status,
    'referredUsers': referredUsers?.map((e) => e.toJson()).toList(),
    'avatar': avatar,
    'phone': phone,
    'createdAt': createdAt?.toIso8601String(),
  };
}
