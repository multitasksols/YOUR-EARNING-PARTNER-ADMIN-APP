import 'package:flutter/material.dart';

enum UserRole {
  user,
  storeOwner,
  admin;

  String get label {
    switch (this) {
      case UserRole.user:
        return 'USER';
      case UserRole.storeOwner:
        return 'STORE OWNER';
      case UserRole.admin:
        return 'ADMIN';
    }
  }

  Color get color {
    switch (this) {
      case UserRole.user:
        return const Color(0xFF2563EB);
      case UserRole.storeOwner:
        return const Color(0xFF8B5CF6);
      case UserRole.admin:
        return const Color(0xFFEF4444);
    }
  }

  Color get bgColor {
    switch (this) {
      case UserRole.user:
        return const Color(0xFFEFF6FF);
      case UserRole.storeOwner:
        return const Color(0xFFF5F3FF);
      case UserRole.admin:
        return const Color(0xFFFEF2F2);
    }
  }
}

enum UserStatus {
  active,
  unverified,
  pending,
  suspended;

  String get label {
    switch (this) {
      case UserStatus.active:
        return 'ACTIVE';
      case UserStatus.unverified:
        return 'INACTIVE';
      case UserStatus.pending:
        return 'PENDING';
      case UserStatus.suspended:
        return 'SUSPENDED';
    }
  }

  String get displayName {
    switch (this) {
      case UserStatus.active:
        return 'Active';
      case UserStatus.unverified:
        return 'Inactive';
      case UserStatus.pending:
        return 'Pending';
      case UserStatus.suspended:
        return 'Suspended';
    }
  }

  Color get color {
    switch (this) {
      case UserStatus.active:
        return const Color(0xFF10B981);
      case UserStatus.unverified:
        return const Color(0xFF94A3B8);
      case UserStatus.pending:
        return const Color(0xFFF59E0B);
      case UserStatus.suspended:
        return const Color(0xFFEF4444);
    }
  }

  Color get bgColor {
    switch (this) {
      case UserStatus.active:
        return const Color(0xFFECFDF5);
      case UserStatus.unverified:
        return const Color(0xFFF1F5F9);
      case UserStatus.pending:
        return const Color(0xFFFFFBEB);
      case UserStatus.suspended:
        return const Color(0xFFFEF2F2);
    }
  }

  String get backendString {
    switch (this) {
      case UserStatus.active:
        return 'active';
      case UserStatus.unverified:
        return 'unverified';
      case UserStatus.pending:
        return 'pending';
      case UserStatus.suspended:
        return 'deactivated';
    }
  }
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final UserStatus status;
  final DateTime registeredAt;
  final String location;
  final String referralCode;
  final String gender;
  final bool isOnline;
  final Color avatarColor;
  final String? imageUrl;
  
  // New Fields for User Detail Sheet
  final String whatsapp;
  final String profession;
  final String dateOfBirth;
  final String bankName;
  final String accountHolder;
  final String accountNumber;
  final String lastActive;
  final bool isVerified;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.registeredAt,
    required this.location,
    required this.referralCode,
    this.gender = 'U',
    this.isOnline = false,
    this.avatarColor = const Color(0xFF6366F1),
    this.imageUrl,
    this.whatsapp = 'N/A',
    this.profession = 'N/A',
    this.dateOfBirth = 'N/A',
    this.bankName = 'N/A',
    this.accountHolder = 'N/A',
    this.accountNumber = 'N/A',
    this.lastActive = 'N/A',
    this.isVerified = false,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  String get formattedDate {
    return '${registeredAt.month}/${registeredAt.day}/${registeredAt.year}';
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    UserStatus? status,
    DateTime? registeredAt,
    String? location,
    String? referralCode,
    String? gender,
    bool? isOnline,
    Color? avatarColor,
    String? imageUrl,
    String? whatsapp,
    String? profession,
    String? dateOfBirth,
    String? bankName,
    String? accountHolder,
    String? accountNumber,
    String? lastActive,
    bool? isVerified,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      status: status ?? this.status,
      registeredAt: registeredAt ?? this.registeredAt,
      location: location ?? this.location,
      referralCode: referralCode ?? this.referralCode,
      gender: gender ?? this.gender,
      isOnline: isOnline ?? this.isOnline,
      avatarColor: avatarColor ?? this.avatarColor,
      imageUrl: imageUrl ?? this.imageUrl,
      whatsapp: whatsapp ?? this.whatsapp,
      profession: profession ?? this.profession,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bankName: bankName ?? this.bankName,
      accountHolder: accountHolder ?? this.accountHolder,
      accountNumber: accountNumber ?? this.accountNumber,
      lastActive: lastActive ?? this.lastActive,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    UserRole parseRole(dynamic r) {
      if (r is List && r.isNotEmpty) r = r.first;
      final s = r?.toString().toLowerCase() ?? '';
      if (s.contains('admin')) return UserRole.admin;
      if (s.contains('store_owner') || s.contains('vendor')) return UserRole.storeOwner;
      return UserRole.user;
    }

    UserStatus parseStatus(String? s) {
      switch (s?.toLowerCase()) {
        case 'active':
          return UserStatus.active;
        case 'suspended':
        case 'blocked':
        case 'deactivated':
        case 'inactive':
          return UserStatus.suspended;
        case 'pending':
        case 'pending_approval':
        case 'unverified':
          return UserStatus.unverified;
        default:
          return UserStatus.active;
      }
    }

    String parseGender(String? g) {
      final s = g?.toLowerCase() ?? '';
      if (s.startsWith('m')) return 'M';
      if (s.startsWith('f')) return 'F';
      return 'U';
    }

    final String firstName = json['firstName']?.toString() ?? json['firstname']?.toString() ?? '';
    final String lastName = json['lastName']?.toString() ?? json['lastname']?.toString() ?? '';
    final String fullName = '$firstName $lastName'.trim();

    final dateStr = json['createdAt']?.toString() ?? json['registeredAt']?.toString() ?? json['date'] ?? json['lastLogin']?.toString() ?? '';

    // Extract image with extensive fallbacks, especially for store owners
    dynamic rawImg = json['avatar'] ??
        json['image'] ??
        json['profilePicture'] ??
        json['photo'] ??
        json['logo'] ??
        json['storeLogo'] ??
        json['avatarUrl'] ??
        json['imageUrl'];

    if (rawImg == null && json['store'] is Map) {
      final store = json['store'] as Map;
      rawImg = store['logo'] ?? store['storeLogo'] ?? store['image'] ?? store['avatar'];
    }
    if (rawImg == null && json['storeProfile'] is Map) {
      final store = json['storeProfile'] as Map;
      rawImg = store['logo'] ?? store['storeLogo'] ?? store['image'] ?? store['avatar'];
    }

    String? imageStr;
    if (rawImg is String) {
      imageStr = rawImg.trim();
    } else if (rawImg is Map) {
      imageStr = (rawImg['url'] ?? rawImg['secure_url'])?.toString().trim();
    }
    
    // Normalize relative URLs like the store model does
    if (imageStr != null && imageStr.isNotEmpty) {
      if (imageStr.startsWith('data:')) {
        // Image.network throws a severe Java exception on Base64 data URIs. 
        // We set it to null so the UI falls back to the colored initial gracefully.
        imageStr = null;
      } else if (!imageStr.startsWith('http')) {
        final cleanPath = imageStr.replaceFirst(RegExp(r'^/+'), '');
        imageStr = 'https://api.yourearningpartner.com/$cleanPath';
      }
    }

    // Extract nested bank info
    final bankInfo = json['bankInfo'] is Map ? json['bankInfo'] as Map : {};
    
    // Extract verification
    final verified = json['isVerified'] ?? false;
    final isVerifiedBool = verified is bool ? verified : verified.toString().toLowerCase() == 'true';

    // Extract online status robustly
    final onlineRaw = json['isOnline'] ?? json['is_online'] ?? json['online'] ?? false;
    bool isOnlineBool = onlineRaw is bool ? onlineRaw : (onlineRaw.toString().toLowerCase() == 'true' || onlineRaw.toString() == '1');

    // Fallback: If the backend doesn't explicitly send an online flag, calculate it based on lastActive
    final String lastActiveStr = json['lastActive']?.toString() ?? 'N/A';
    if (!isOnlineBool && lastActiveStr != 'N/A') {
      final lastActiveDate = DateTime.tryParse(lastActiveStr);
      if (lastActiveDate != null) {
        final diff = DateTime.now().toUtc().difference(lastActiveDate.toUtc());
        if (diff.inMinutes <= 15 && diff.inMinutes >= -5) { // Within 15 minutes
          isOnlineBool = true;
        }
      }
    }

    return UserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: fullName.isEmpty ? (json['username']?.toString() ?? json['name']?.toString() ?? 'Unknown') : fullName,
      email: json['email']?.toString() ?? 'No Email',
      phone: json['phone']?.toString() ?? json['whatsappNumber']?.toString() ?? 'N/A',
      role: parseRole(json['role']),
      status: parseStatus(json['accountStatus']?.toString() ?? json['status']?.toString()),
      registeredAt: DateTime.tryParse(dateStr) ?? DateTime.now(),
      location: json['city']?.toString() ?? json['location']?.toString() ?? 'Unknown',
      referralCode: json['referralCode']?.toString() ?? '',
      gender: parseGender(json['gender']?.toString()),
      isOnline: isOnlineBool,
      avatarColor: const Color(0xFF6366F1),
      imageUrl: imageStr,
      whatsapp: json['whatsappNumber']?.toString() ?? json['whatsapp']?.toString() ?? 'N/A',
      profession: json['profession']?.toString() ?? 'N/A',
      dateOfBirth: json['dateOfBirth']?.toString() ?? json['dob']?.toString() ?? 'N/A',
      bankName: bankInfo['bankName']?.toString() ?? json['bankName']?.toString() ?? 'N/A',
      accountHolder: bankInfo['accountHolder']?.toString() ?? json['accountHolder']?.toString() ?? 'N/A',
      accountNumber: bankInfo['accountNumber']?.toString() ?? json['accountNumber']?.toString() ?? 'N/A',
      lastActive: json['lastActive']?.toString() ?? 'N/A',
      isVerified: isVerifiedBool,
    );
  }

  Map<String, dynamic> toJson() {
    final names = name.split(' ');
    final firstName = names.isNotEmpty ? names.first : name;
    final lastName = names.length > 1 ? names.sublist(1).join(' ') : '';

    return {
      'firstname': firstName,
      'lastname': lastName,
      'username': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      'status': status.backendString,
      'accountStatus': status.backendString,
      'isActive': status == UserStatus.active,
      'isVerified': isVerified,
      'city': location,
      'gender': gender,
      'referralCode': referralCode,
      if (imageUrl != null) 'avatar': imageUrl,
      if (whatsapp != 'N/A') 'whatsappNumber': whatsapp,
      if (profession != 'N/A') 'profession': profession,
      if (dateOfBirth != 'N/A') 'dateOfBirth': dateOfBirth,
    };
  }
}
