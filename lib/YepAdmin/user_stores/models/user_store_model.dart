import 'package:flutter/material.dart';

enum UserStoreStatus {
  active,
  pending,
  suspended;

  String get label {
    switch (this) {
      case UserStoreStatus.active:
        return 'ACTIVE';
      case UserStoreStatus.pending:
        return 'PENDING';
      case UserStoreStatus.suspended:
        return 'SUSPENDED';
    }
  }

  Color get color {
    switch (this) {
      case UserStoreStatus.active:
        return const Color(0xFF10B981);
      case UserStoreStatus.pending:
        return const Color(0xFFF59E0B);
      case UserStoreStatus.suspended:
        return const Color(0xFFEF4444);
    }
  }

  Color get bgColor {
    switch (this) {
      case UserStoreStatus.active:
        return const Color(0xFFECFDF5);
      case UserStoreStatus.pending:
        return const Color(0xFFFFFBEB);
      case UserStoreStatus.suspended:
        return const Color(0xFFFEF2F2);
    }
  }
}

class SocialChannels {
  final String? facebook;
  final String? instagram;
  final String? whatsapp;
  final String? tiktok;
  final String? youtube;
  final String? website;

  const SocialChannels({
    this.facebook,
    this.instagram,
    this.whatsapp,
    this.tiktok,
    this.youtube,
    this.website,
  });

  bool get hasAny {
    final list = [facebook, instagram, whatsapp, tiktok, youtube, website];
    return list.any((s) => s != null && s.trim().isNotEmpty && s.trim() != '-');
  }

  int get connectedCount {
    final list = [facebook, instagram, whatsapp, tiktok, youtube, website];
    return list.where((s) => s != null && s.trim().isNotEmpty && s.trim() != '-').length;
  }
}

class UserStoreModel {
  final String id;
  final String storeName;
  final String handle;
  final String ownerName;
  final String ownerEmail;
  final String ownerPhone;
  final String initials;
  final UserStoreStatus status;
  final String cluster;
  final DateTime createdAt;
  final Color avatarColor;
  final SocialChannels socialChannels;
  final int productsCount;
  final int ordersCount;
  final String? logoBadge;
  final String? logoUrl;
  final String? bannerUrl;

  const UserStoreModel({
    required this.id,
    required this.storeName,
    required this.handle,
    required this.ownerName,
    required this.ownerEmail,
    required this.ownerPhone,
    required this.initials,
    required this.status,
    required this.cluster,
    required this.createdAt,
    required this.avatarColor,
    this.socialChannels = const SocialChannels(),
    this.productsCount = 0,
    this.ordersCount = 0,
    this.logoBadge,
    this.logoUrl,
    this.bannerUrl,
  });

  UserStoreModel copyWith({
    String? id,
    String? storeName,
    String? handle,
    String? ownerName,
    String? ownerEmail,
    String? ownerPhone,
    String? initials,
    UserStoreStatus? status,
    String? cluster,
    DateTime? createdAt,
    Color? avatarColor,
    SocialChannels? socialChannels,
    int? productsCount,
    int? ordersCount,
    String? logoBadge,
    String? logoUrl,
    String? bannerUrl,
  }) {
    return UserStoreModel(
      id: id ?? this.id,
      storeName: storeName ?? this.storeName,
      handle: handle ?? this.handle,
      ownerName: ownerName ?? this.ownerName,
      ownerEmail: ownerEmail ?? this.ownerEmail,
      ownerPhone: ownerPhone ?? this.ownerPhone,
      initials: initials ?? this.initials,
      status: status ?? this.status,
      cluster: cluster ?? this.cluster,
      createdAt: createdAt ?? this.createdAt,
      avatarColor: avatarColor ?? this.avatarColor,
      socialChannels: socialChannels ?? this.socialChannels,
      productsCount: productsCount ?? this.productsCount,
      ordersCount: ordersCount ?? this.ordersCount,
      logoBadge: logoBadge ?? this.logoBadge,
      logoUrl: logoUrl ?? this.logoUrl,
      bannerUrl: bannerUrl ?? this.bannerUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storeName': storeName,
      'name': storeName,
      'slug': handle.replaceAll('@', ''),
      'contactEmail': ownerEmail,
      'phoneNumber': ownerPhone,
      'isActive': status == UserStoreStatus.active,
      'status': status.label.toLowerCase(),
      'accountStatus': status.label.toLowerCase(),
      'cluster': cluster,
      'logo': logoUrl != null ? {'url': logoUrl} : null,
      'banner': bannerUrl != null ? {'url': bannerUrl} : null,
      'socialLinks': {
        'facebook': socialChannels.facebook,
        'instagram': socialChannels.instagram,
        'whatsapp': socialChannels.whatsapp,
        'tiktok': socialChannels.tiktok,
        'youtube': socialChannels.youtube,
        'customDomain': socialChannels.website,
      },
    };
  }

  static String normalizeId(String rawId) {
    return rawId.trim();
  }

  factory UserStoreModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : (json['owner'] is Map<String, dynamic> ? json['owner'] as Map<String, dynamic> : null);

    final firstName = json['firstname']?.toString() ?? userMap?['firstname']?.toString() ?? '';
    final lastName = json['lastname']?.toString() ?? userMap?['lastname']?.toString() ?? '';
    String ownerName = '$firstName $lastName'.trim();
    if (ownerName.isEmpty) {
      ownerName = json['ownerName']?.toString() ??
          userMap?['name']?.toString() ??
          json['username']?.toString() ??
          userMap?['username']?.toString() ??
          'Store Owner';
    }

    final rawStoreName = json['storeName']?.toString() ??
        json['name']?.toString() ??
        userMap?['storeName']?.toString() ??
        json['title']?.toString() ??
        '';
    final storeName = rawStoreName.isNotEmpty ? rawStoreName : "$ownerName's Store";

    final rawSlug = json['slug']?.toString() ??
        json['username']?.toString() ??
        userMap?['username']?.toString() ??
        'store';
    final cleanSlug = rawSlug.replaceAll('@', '').trim();
    final handle = cleanSlug.isNotEmpty ? '@$cleanSlug' : '@store';

    final email = json['contactEmail']?.toString() ??
        json['email']?.toString() ??
        userMap?['email']?.toString() ??
        'No Email';
    final phone = json['phoneNumber']?.toString() ??
        json['phone']?.toString() ??
        userMap?['phoneNumber']?.toString() ??
        userMap?['phone']?.toString() ??
        'N/A';

    final isActive = json['isActive'] ?? userMap?['isActive'];
    final statusStr = json['status']?.toString().toLowerCase() ??
        json['accountStatus']?.toString().toLowerCase();
    UserStoreStatus status = UserStoreStatus.active;
    if (isActive == false ||
        statusStr == 'suspended' ||
        statusStr == 'blocked' ||
        statusStr == 'inactive') {
      status = UserStoreStatus.suspended;
    } else if (statusStr == 'pending' ||
        statusStr == 'pending_approval' ||
        statusStr == 'unverified') {
      status = UserStoreStatus.pending;
    }

    final rawSocial = json['socialLinks'] is Map
        ? json['socialLinks'] as Map
        : (json['socialChannels'] is Map ? json['socialChannels'] as Map : {});
    final social = SocialChannels(
      facebook: rawSocial['facebook']?.toString(),
      instagram: rawSocial['instagram']?.toString(),
      whatsapp: rawSocial['whatsapp']?.toString(),
      tiktok: rawSocial['tiktok']?.toString(),
      youtube: rawSocial['youtube']?.toString(),
      website: rawSocial['customDomain']?.toString() ??
          json['customDomain']?.toString() ??
          rawSocial['website']?.toString(),
    );

    final rawId = json['_id']?.toString() ??
        json['id']?.toString() ??
        'store-${DateTime.now().millisecondsSinceEpoch}';
    final initials = storeName.trim().isNotEmpty ? storeName.trim()[0].toUpperCase() : 'S';

    final cluster = json['cluster']?.toString() ??
        json['region']?.toString() ??
        (json['domain'] is Map ? json['domain']['name']?.toString() : null) ??
        'Cluster-${(rawId.hashCode.abs() % 12 + 1).toString().padLeft(2, '0')}';

    final palette = const [
      Color(0xFF2563EB),
      Color(0xFF7C3AED),
      Color(0xFF059669),
      Color(0xFFD97706),
      Color(0xFFDC2626),
      Color(0xFF0284C7),
      Color(0xFFDB2777),
      Color(0xFF4F46E5),
      Color(0xFF0D9488),
    ];
    final color = palette[storeName.hashCode.abs() % palette.length];

    int products = 0;
    if (json['productsCount'] is int) {
      products = json['productsCount'];
    } else if (json['totalProducts'] is int) {
      products = json['totalProducts'];
    } else if (json['products'] is List) {
      products = (json['products'] as List).length;
    }

    int orders = 0;
    if (json['ordersCount'] is int) {
      orders = json['ordersCount'];
    } else if (json['totalOrders'] is int) {
      orders = json['totalOrders'];
    } else if (json['orders'] is List) {
      orders = (json['orders'] as List).length;
    }

    String? extractUrl(dynamic field) {
      if (field == null) return null;
      if (field is String && field.trim().startsWith('http')) return field.trim();
      if (field is Map) {
        if (field['url'] is String && (field['url'] as String).trim().startsWith('http')) {
          return (field['url'] as String).trim();
        }
        if (field['secure_url'] is String && (field['secure_url'] as String).trim().startsWith('http')) {
          return (field['secure_url'] as String).trim();
        }
      }
      return null;
    }

    final logoUrl = extractUrl(json['logo']) ??
        extractUrl(json['avatar']) ??
        extractUrl(json['image']) ??
        extractUrl(json['storeLogo']) ??
        extractUrl(json['logoUrl']) ??
        extractUrl(json['avatarUrl']) ??
        extractUrl(userMap?['avatar']) ??
        extractUrl(userMap?['logo']) ??
        extractUrl(userMap?['image']);

    final bannerUrl = extractUrl(json['banner']) ??
        extractUrl(json['storeBanner']) ??
        extractUrl(json['bannerUrl']) ??
        extractUrl(userMap?['storeBanner']) ??
        extractUrl(userMap?['banner']);

    final logoBadge = json['logoBadge']?.toString() ??
        (json['logo'] is Map ? json['logo']['url']?.toString() : null);

    return UserStoreModel(
      id: rawId,
      storeName: storeName,
      handle: handle,
      ownerName: ownerName,
      ownerEmail: email,
      ownerPhone: phone,
      initials: initials,
      status: status,
      cluster: cluster,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      avatarColor: color,
      socialChannels: social,
      productsCount: products,
      ordersCount: orders,
      logoBadge: logoBadge,
      logoUrl: logoUrl,
      bannerUrl: bannerUrl,
    );
  }
}
