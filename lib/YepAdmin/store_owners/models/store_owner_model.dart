import 'package:flutter/material.dart';

enum OwnerStatus {
  active,
  suspended,
  blocked,
  pending;

  String get label {
    switch (this) {
      case OwnerStatus.active:
        return 'ACTIVE';
      case OwnerStatus.suspended:
        return 'SUSPENDED';
      case OwnerStatus.blocked:
        return 'BLOCKED';
      case OwnerStatus.pending:
        return 'PENDING';
    }
  }

  Color get color {
    switch (this) {
      case OwnerStatus.active:
        return const Color(0xFF10B981);
      case OwnerStatus.suspended:
        return const Color(0xFFF59E0B);
      case OwnerStatus.blocked:
        return const Color(0xFFEF4444);
      case OwnerStatus.pending:
        return const Color(0xFF6366F1);
    }
  }

  Color get bgColor {
    switch (this) {
      case OwnerStatus.active:
        return const Color(0xFFECFDF5);
      case OwnerStatus.suspended:
        return const Color(0xFFFFFBEB);
      case OwnerStatus.blocked:
        return const Color(0xFFFEF2F2);
      case OwnerStatus.pending:
        return const Color(0xFFEEF2FF);
    }
  }
}

class StoreSocialLinks {
  final String? facebook;
  final String? instagram;
  final String? whatsapp;
  final String? tiktok;
  final String? youtube;
  final String? customDomain;

  const StoreSocialLinks({
    this.facebook,
    this.instagram,
    this.whatsapp,
    this.tiktok,
    this.youtube,
    this.customDomain,
  });

  bool get hasFacebook => _has(facebook);
  bool get hasInstagram => _has(instagram);
  bool get hasWhatsapp => _has(whatsapp);
  bool get hasTiktok => _has(tiktok);
  bool get hasYoutube => _has(youtube);
  bool get hasCustomDomain => _has(customDomain);

  bool get hasAny =>
      hasFacebook ||
      hasInstagram ||
      hasWhatsapp ||
      hasTiktok ||
      hasYoutube ||
      hasCustomDomain;

  static bool _has(String? s) {
    if (s == null) return false;
    final t = s.trim();
    return t.isNotEmpty && t != '-' && t != 'N/A';
  }

  factory StoreSocialLinks.fromMap(dynamic map) {
    if (map is! Map) return const StoreSocialLinks();

    final source = Map<String, dynamic>.from(map);
    final nested = source['socialLinks'];
    final socialMap = nested is Map
        ? {...source, ...Map<String, dynamic>.from(nested)}
        : source;

    return StoreSocialLinks(
      facebook: socialMap['facebook']?.toString(),
      instagram: socialMap['instagram']?.toString(),
      whatsapp: socialMap['whatsapp']?.toString(),
      tiktok: socialMap['tiktok']?.toString(),
      youtube: socialMap['youtube']?.toString(),
      customDomain:
          socialMap['customDomain']?.toString() ??
          socialMap['website']?.toString() ??
          socialMap['domain']?.toString(),
    );
  }
}

class StoreOwnerModel {
  final String id;
  final String? userId;
  final String? _name;
  final String? _storeName;
  final String? _ownerName;
  final String? _slug;
  final String username;
  final String email;
  final String phone;
  final OwnerStatus status;
  final String initials;
  final Color avatarColor;
  final int totalProducts;
  final int totalOrders;
  final double totalSales;
  final String joinedDate;
  final String location;
  final String? imageUrl;
  final StoreSocialLinks socialLinks;
  final String? customDomain;
  final String? customAsset;
  final bool isVerified;

  const StoreOwnerModel({
    required this.id,
    this.userId,
    String? name,
    String? storeName,
    String? ownerName,
    String? slug,
    required this.username,
    required this.email,
    required this.phone,
    required this.status,
    required this.initials,
    required this.avatarColor,
    this.totalProducts = 0,
    this.totalOrders = 0,
    this.totalSales = 0.0,
    this.joinedDate = 'Active',
    this.location = 'Pakistan',
    this.imageUrl,
    this.socialLinks = const StoreSocialLinks(),
    this.customDomain,
    this.customAsset,
    this.isVerified = true,
  }) : _name = name,
       _storeName = storeName,
       _ownerName = ownerName,
       _slug = slug;

  String get storeName {
    final s = _storeName?.trim();
    if (s != null && s.isNotEmpty) return s;
    final n = _name?.trim();
    if (n != null && n.isNotEmpty) return n;
    final o = _ownerName?.trim();
    if (o != null && o.isNotEmpty) return "$o'S STORE";
    return 'Vendor Store';
  }

  String get ownerName {
    final o = _ownerName?.trim();
    if (o != null && o.isNotEmpty) return o;
    final n = _name?.trim();
    if (n != null && n.isNotEmpty) return n;
    final s = _storeName?.trim();
    if (s != null && s.isNotEmpty) return s;
    return 'Store Owner';
  }

  // Compatibility getters so any component accessing name or legacy stats works seamlessly
  String get name => storeName;

  String get slug {
    final s = _slug?.trim();
    if (s != null && s.isNotEmpty) return s;
    if (username.startsWith('@')) return username.substring(1).trim();
    return username.trim();
  }

  StoreOwnerModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? storeName,
    String? ownerName,
    String? slug,
    String? username,
    String? email,
    String? phone,
    OwnerStatus? status,
    String? initials,
    Color? avatarColor,
    int? totalProducts,
    int? totalOrders,
    double? totalSales,
    String? joinedDate,
    String? location,
    String? imageUrl,
    StoreSocialLinks? socialLinks,
    String? customDomain,
    String? customAsset,
    bool? isVerified,
  }) {
    return StoreOwnerModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      storeName: storeName ?? this.storeName,
      ownerName: ownerName ?? this.ownerName,
      slug: slug ?? this.slug,
      username: username ?? this.username,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      initials: initials ?? this.initials,
      avatarColor: avatarColor ?? this.avatarColor,
      totalProducts: totalProducts ?? this.totalProducts,
      totalOrders: totalOrders ?? this.totalOrders,
      totalSales: totalSales ?? this.totalSales,
      joinedDate: joinedDate ?? this.joinedDate,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      socialLinks: socialLinks ?? this.socialLinks,
      customDomain: customDomain ?? this.customDomain,
      customAsset: customAsset ?? this.customAsset,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  static String? extractImageUrl(dynamic json) {
    if (json == null) return null;
    if (json is String) {
      final s = json.trim();
      if (s.isEmpty) return null;
      return _normalizeUrl(s);
    }
    if (json is! Map) return null;

    dynamic rawImg =
        json['avatar'] ??
        json['avatarUrl'] ??
        json['image'] ??
        json['imageUrl'] ??
        json['logo'] ??
        json['storeLogo'] ??
        json['profileImage'] ??
        json['profilePic'] ??
        json['photo'] ??
        json['thumbnail'] ??
        json['coverImage'];

    if (rawImg == null && json['store'] is Map) {
      final nested = extractImageUrl(json['store']);
      if (nested != null) return nested;
    }
    if (rawImg == null && json['vendor'] is Map) {
      final nested = extractImageUrl(json['vendor']);
      if (nested != null) return nested;
    }
    if (rawImg == null && json['user'] is Map) {
      final nested = extractImageUrl(json['user']);
      if (nested != null) return nested;
    }

    if (rawImg == null) return null;

    String? urlString;
    if (rawImg is String) {
      urlString = rawImg.trim();
    } else if (rawImg is Map) {
      urlString =
          (rawImg['url'] ??
                  rawImg['secure_url'] ??
                  rawImg['path'] ??
                  rawImg['src'] ??
                  rawImg['link'] ??
                  rawImg['location'] ??
                  rawImg['uri'])
              ?.toString()
              .trim();
    }

    if (urlString == null || urlString.isEmpty) return null;
    return _normalizeUrl(urlString);
  }

  static String _normalizeUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    final cleanPath = url.replaceFirst(RegExp(r'^/+'), '');
    return 'https://api.yourearningpartner.com/$cleanPath';
  }

  static String normalizeId(dynamic raw) {
    if (raw == null) return '';
    if (raw is Map) {
      if (raw['\$oid'] != null) return normalizeId(raw['\$oid']);
    }
    final s = raw.toString().trim();
    final match = RegExp(r'[0-9a-fA-F]{24}').firstMatch(s);
    if (match != null) {
      return match.group(0)!;
    }
    return s;
  }

  factory StoreOwnerModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> asMap(dynamic value) {
      if (value is Map<String, dynamic>) return value;
      if (value is Map) return Map<String, dynamic>.from(value);
      return const <String, dynamic>{};
    }

    final userMap = asMap(json['user']);
    final storeMap = asMap(json['store'] ?? json['storeProfile']);
    final vendorMap = asMap(json['vendor']);

    OwnerStatus parseStatus() {
      final isActive =
          json['isActive'] ??
          storeMap['isActive'] ??
          userMap['isActive'] ??
          vendorMap['isActive'];
      if (isActive == false || isActive == 'false' || isActive == 0) {
        return OwnerStatus.suspended;
      }

      final raw =
          (json['accountStatus'] ??
                  json['status'] ??
                  storeMap['accountStatus'] ??
                  storeMap['status'] ??
                  userMap['accountStatus'] ??
                  userMap['status'] ??
                  vendorMap['accountStatus'] ??
                  vendorMap['status'])
              ?.toString()
              .toLowerCase()
              .trim();

      if (raw == 'suspended' || raw == 'inactive') {
        return OwnerStatus.suspended;
      }
      if (raw == 'blocked' ||
          raw == 'deactivated' ||
          raw == 'rejected' ||
          raw == 'disabled') {
        return OwnerStatus.blocked;
      }
      if (raw == 'pending' ||
          raw == 'pending_approval' ||
          raw == 'unverified' ||
          raw == 'approval_pending') {
        return OwnerStatus.pending;
      }
      return OwnerStatus.active;
    }

    final firstName =
        (json['firstname'] ??
                userMap['firstname'] ??
                vendorMap['firstname'] ??
                '')
            .toString();
    final lastName =
        (json['lastname'] ?? userMap['lastname'] ?? vendorMap['lastname'] ?? '')
            .toString();
    var ownerFullName = '$firstName $lastName'.trim();
    if (ownerFullName.isEmpty) {
      ownerFullName =
          (json['ownerName'] ??
                  json['vendorName'] ??
                  userMap['name'] ??
                  vendorMap['name'] ??
                  json['name'] ??
                  '')
              .toString();
    }

    final rawStoreName =
        (json['storeName'] ??
                storeMap['storeName'] ??
                vendorMap['storeName'] ??
                userMap['storeName'] ??
                '')
            .toString();
    final resolvedStoreName = rawStoreName.isNotEmpty
        ? rawStoreName
        : (ownerFullName.isNotEmpty
              ? "$ownerFullName'S STORE"
              : 'Vendor Store');

    final rawSlug =
        (json['slug'] ??
                storeMap['slug'] ??
                json['username'] ??
                userMap['username'] ??
                vendorMap['username'] ??
                '')
            .toString();
    final cleanSlug = rawSlug.replaceAll('@', '').trim();
    final formattedHandle = cleanSlug.isNotEmpty ? '@$cleanSlug' : '@vendor';

    final rawId =
        json['_id'] ??
        json['id'] ??
        vendorMap['_id'] ??
        vendorMap['id'] ??
        storeMap['_id'] ??
        storeMap['id'] ??
        userMap['_id'] ??
        userMap['id'];
    final resolvedId = normalizeId(rawId);
    final rawUserId = userMap['_id'] ?? userMap['id'];
    final resolvedUserId = rawUserId != null ? normalizeId(rawUserId) : null;

    final email =
        (json['contactEmail'] ??
                storeMap['contactEmail'] ??
                json['email'] ??
                userMap['email'] ??
                vendorMap['email'] ??
                '')
            .toString();
    final phone =
        (json['phoneNumber'] ??
                storeMap['phoneNumber'] ??
                json['phone'] ??
                userMap['phoneNumber'] ??
                userMap['phone'] ??
                userMap['whatsappNumber'] ??
                vendorMap['phone'] ??
                '')
            .toString();

    final socialLinks = StoreSocialLinks.fromMap(
      json['socialLinks'] ??
          storeMap['socialLinks'] ??
          userMap['socialLinks'] ??
          vendorMap['socialLinks'] ??
          json,
    );

    final customFields =
        json['customFields'] ??
        storeMap['customFields'] ??
        vendorMap['customFields'];
    var customAsset = '';
    if (customFields is List && customFields.isNotEmpty) {
      final first = customFields.first;
      if (first is Map) {
        customAsset =
            first['value']?.toString() ?? first['label']?.toString() ?? '';
      } else if (first is String) {
        customAsset = first;
      }
    }
    if (customAsset.isEmpty) {
      customAsset =
          (json['customAsset'] ??
                  json['customAssets'] ??
                  storeMap['customAsset'] ??
                  vendorMap['customAsset'])
              ?.toString() ??
          '';
    }

    final wallet =
        json['wallet'] ??
        userMap['wallet'] ??
        vendorMap['wallet'] ??
        storeMap['wallet'];
    final earnings =
        double.tryParse(
          (wallet is Map
                  ? (wallet['totalEarnings'] ?? wallet['balance'] ?? 0)
                  : (json['totalEarnings'] ??
                        storeMap['totalEarnings'] ??
                        userMap['totalEarnings'] ??
                        vendorMap['totalEarnings'] ??
                        json['totalSales'] ??
                        0))
              .toString(),
        ) ??
        0.0;
    final totalProducts =
        int.tryParse(
          (json['totalProducts'] ??
                  storeMap['totalProducts'] ??
                  userMap['totalProducts'] ??
                  vendorMap['totalProducts'] ??
                  0)
              .toString(),
        ) ??
        0;
    final totalOrders =
        int.tryParse(
          (json['totalOrders'] ??
                  storeMap['totalOrders'] ??
                  userMap['totalOrders'] ??
                  vendorMap['totalOrders'] ??
                  0)
              .toString(),
        ) ??
        0;

    final joinedDate =
        (json['createdAt'] ??
                json['joinedDate'] ??
                storeMap['createdAt'] ??
                userMap['createdAt'] ??
                vendorMap['createdAt'] ??
                '')
            .toString();
    final location =
        (json['location'] ??
                storeMap['location'] ??
                userMap['location'] ??
                userMap['areaOfLiving'] ??
                vendorMap['location'] ??
                '')
            .toString();
    final verifiedValue =
        json['isVerified'] ??
        storeMap['isVerified'] ??
        userMap['isVerified'] ??
        vendorMap['isVerified'];

    return StoreOwnerModel(
      id: resolvedId,
      userId: resolvedUserId,
      storeName: resolvedStoreName,
      ownerName: ownerFullName.isNotEmpty ? ownerFullName : resolvedStoreName,
      slug: cleanSlug,
      username: formattedHandle,
      email: email.isEmpty ? 'No Email' : email,
      phone: phone.isEmpty ? 'N/A' : phone,
      status: parseStatus(),
      initials: resolvedStoreName.isNotEmpty
          ? resolvedStoreName[0].toUpperCase()
          : (ownerFullName.isNotEmpty ? ownerFullName[0].toUpperCase() : 'V'),
      avatarColor: const Color(0xFF6366F1),
      totalProducts: totalProducts,
      totalOrders: totalOrders,
      totalSales: earnings,
      joinedDate: joinedDate.isEmpty ? 'Active' : joinedDate,
      location: location.isEmpty ? 'Pakistan' : location,
      imageUrl: extractImageUrl(json),
      socialLinks: socialLinks,
      customDomain: socialLinks.customDomain,
      customAsset: customAsset.isEmpty ? null : customAsset,
      isVerified: verifiedValue == null
          ? true
          : verifiedValue is bool
          ? verifiedValue
          : verifiedValue.toString().toLowerCase() == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'storeName': storeName,
      'name': storeName,
      'slug': slug,
      'username': slug,
      'contactEmail': email,
      'email': email,
      'phoneNumber': phone,
      'phone': phone,
      'whatsappNumber': phone,
      'role': 'store_owner',
      'accountStatus': status.name,
      'isActive': status == OwnerStatus.active,
      if (imageUrl != null && imageUrl!.isNotEmpty) 'logo': imageUrl,
      if (imageUrl != null && imageUrl!.isNotEmpty) 'avatar': imageUrl,
      if (socialLinks.hasAny)
        'socialLinks': {
          if (socialLinks.facebook != null) 'facebook': socialLinks.facebook,
          if (socialLinks.instagram != null) 'instagram': socialLinks.instagram,
          if (socialLinks.whatsapp != null) 'whatsapp': socialLinks.whatsapp,
          if (socialLinks.tiktok != null) 'tiktok': socialLinks.tiktok,
          if (socialLinks.youtube != null) 'youtube': socialLinks.youtube,
          if (socialLinks.customDomain != null)
            'customDomain': socialLinks.customDomain,
        },
      if (customAsset != null && customAsset!.isNotEmpty)
        'customFields': [
          {'label': 'Asset', 'value': customAsset},
        ],
    };
  }
}
