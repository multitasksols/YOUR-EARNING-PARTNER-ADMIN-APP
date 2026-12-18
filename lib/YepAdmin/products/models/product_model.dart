import 'package:flutter/material.dart';

class ProductModel {
  final String id;
  final String name;
  final String sku;
  final String categoryPath;
  final double price;
  final int stock;
  final String? store;
  final bool isActive;
  final IconData icon;
  final Color iconColor;
  final String? imageUrl;
  final int soldCount;

  const ProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.categoryPath,
    required this.price,
    required this.stock,
    this.store,
    required this.isActive,
    required this.icon,
    required this.iconColor,
    this.imageUrl,
    this.soldCount = 0,
  });

  ProductModel copyWith({
    String? id,
    String? name,
    String? sku,
    String? categoryPath,
    double? price,
    int? stock,
    String? store,
    bool? isActive,
    IconData? icon,
    Color? iconColor,
    String? imageUrl,
    int? soldCount,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      categoryPath: categoryPath ?? this.categoryPath,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      store: store ?? this.store,
      isActive: isActive ?? this.isActive,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      imageUrl: imageUrl ?? this.imageUrl,
      soldCount: soldCount ?? this.soldCount,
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

    dynamic rawImg = json['image'] ??
        json['imageUrl'] ??
        json['thumbnail'] ??
        json['coverImage'] ??
        json['featuredImage'] ??
        json['photo'] ??
        json['img'] ??
        json['pic'] ??
        json['picture'];

    if (rawImg == null && json['images'] is List && (json['images'] as List).isNotEmpty) {
      rawImg = (json['images'] as List).first;
    }
    if (rawImg == null && json['photos'] is List && (json['photos'] as List).isNotEmpty) {
      rawImg = (json['photos'] as List).first;
    }

    // Check nested objects
    if (rawImg == null && json['product'] is Map) {
      final nested = extractImageUrl(json['product']);
      if (nested != null) return nested;
    }
    if (rawImg == null && json['productId'] is Map) {
      final nested = extractImageUrl(json['productId']);
      if (nested != null) return nested;
    }
    if (rawImg == null && json['item'] is Map) {
      final nested = extractImageUrl(json['item']);
      if (nested != null) return nested;
    }
    if (rawImg == null && json['productDetails'] is Map) {
      final nested = extractImageUrl(json['productDetails']);
      if (nested != null) return nested;
    }

    if (rawImg == null) return null;

    String? urlString;
    if (rawImg is String) {
      urlString = rawImg.trim();
    } else if (rawImg is Map) {
      final map = rawImg;
      urlString = (map['url'] ??
              map['secure_url'] ??
              map['path'] ??
              map['src'] ??
              map['link'] ??
              map['location'] ??
              map['uri'])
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

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    String buildCategoryPath() {
      String domainName = 'Unknown Domain';
      if (json['domain'] is Map) {
        domainName = json['domain']['name']?.toString() ?? 'Unknown Domain';
      } else if (json['domain'] is String) {
        domainName = json['domain'].toString();
      }

      String categoryName = 'Unknown Category';
      if (json['category'] is Map) {
        categoryName = json['category']['name']?.toString() ?? 'Unknown Category';
      } else if (json['category'] is String) {
        categoryName = json['category'].toString();
      }

      return '$domainName > $categoryName';
    }

    String storeName = 'Unknown Vendor';
    if (json['createdBy'] is Map) {
      storeName = json['createdBy']['storeName']?.toString() ?? 'Unknown Vendor';
    } else if (json['store'] != null) {
      storeName = json['store'].toString();
    }

    final imageUrl = extractImageUrl(json);

    // Robust status resolver checking all MongoDB / Express naming conventions:
    final rawIsActive = json['isActive'] ?? json['is_active'] ?? json['active'];
    final rawDisabled = json['disabled'] ?? json['isDisabled'] ?? json['is_disabled'];
    final rawHidden = json['isHidden'] ?? json['is_hidden'];
    final rawEnabled = json['isEnabled'] ?? json['is_enabled'] ?? json['enabled'];
    final rawLive = json['isLive'] ?? json['is_live'] ?? json['live'];
    final rawPublished = json['isPublished'] ?? json['is_published'] ?? json['published'];
    final rawApprovalStatus = json['approvalStatus']?.toString().toLowerCase().trim() ??
        json['approval_status']?.toString().toLowerCase().trim();
    final rawStatus = json['status']?.toString().toLowerCase().trim();
    final rawVisibility = json['visibility']?.toString().toLowerCase().trim();
    final rawState = json['state']?.toString().toLowerCase().trim();

    bool isActive = true;

    // 1. Explicit inactive / disabled / false indicators take highest precedence
    if (rawIsActive == false || rawIsActive == 'false' || rawIsActive == 0 || rawIsActive == '0') {
      isActive = false;
    } else if (rawDisabled == true || rawDisabled == 'true' || rawDisabled == 1 || rawDisabled == '1') {
      isActive = false;
    } else if (rawHidden == true || rawHidden == 'true' || rawHidden == 1 || rawHidden == '1') {
      isActive = false;
    } else if (rawApprovalStatus == 'pending' || rawApprovalStatus == 'rejected') {
      isActive = false;
    } else if (rawStatus == 'disabled' ||
        rawStatus == 'inactive' ||
        rawStatus == 'hidden' ||
        rawStatus == 'hide' ||
        rawStatus == 'draft' ||
        rawStatus == 'pending' ||
        rawStatus == 'rejected' ||
        rawStatus == 'blocked' ||
        rawStatus == 'suspended' ||
        rawStatus == 'off') {
      isActive = false;
    } else if (rawVisibility == 'hidden' || rawVisibility == 'hide' || rawVisibility == 'private' || rawVisibility == 'off') {
      isActive = false;
    } else if (rawState == 'disabled' || rawState == 'inactive' || rawState == 'hidden') {
      isActive = false;
    } else if (rawLive == false || rawLive == 'false' || rawLive == 0 || rawLive == '0') {
      isActive = false;
    } else if (rawPublished == false || rawPublished == 'false' || rawPublished == 0 || rawPublished == '0') {
      isActive = false;
    } else if (rawIsActive == true || rawIsActive == 'true' || rawIsActive == 1 || rawIsActive == '1') {
      isActive = true;
    } else if (rawEnabled != null) {
      isActive = (rawEnabled == true || rawEnabled == 'true' || rawEnabled == 1 || rawEnabled == '1');
    } else if (rawLive != null) {
      isActive = (rawLive == true || rawLive == 'true' || rawLive == 1 || rawLive == '1');
    } else if (rawStatus == 'active' ||
        rawStatus == 'enabled' ||
        rawStatus == 'live' ||
        rawStatus == 'published' ||
        rawStatus == 'on') {
      isActive = true;
    } else if (rawVisibility == 'visible' || rawVisibility == 'show' || rawVisibility == 'public') {
      isActive = true;
    }

    final resolvedId = normalizeId(json['_id'] ?? json['id']);

    final resolvedSoldCount = int.tryParse(json['totalSold']?.toString() ??
            json['sold']?.toString() ??
            json['soldCount']?.toString() ??
            json['volumeSold']?.toString() ??
            json['unitsSold']?.toString() ??
            '0') ??
        0;

    return ProductModel(
      id: resolvedId,
      name: json['name']?.toString() ?? 'Unnamed Product',
      sku: json['sku']?.toString() ?? 'No SKU',
      categoryPath: buildCategoryPath(),
      price: double.tryParse(json['price']?.toString() ?? json['salePrice']?.toString() ?? '0') ?? 0.0,
      stock: int.tryParse(json['stock']?.toString() ?? json['quantity']?.toString() ?? '0') ?? 0,
      store: storeName,
      isActive: isActive,
      icon: Icons.inventory_2_outlined,
      iconColor: const Color(0xFF6366F1),
      imageUrl: imageUrl,
      soldCount: resolvedSoldCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'sku': sku,
      'category': categoryPath,
      'price': price,
      'stock': stock,
      'quantity': stock,
      'store': store,
      'isActive': isActive,
      'status': isActive ? 'active' : 'disabled',
      'visibility': isActive ? 'visible' : 'hidden',
      'disabled': !isActive,
      'isLive': isActive,
      'isHidden': !isActive,
      if (imageUrl != null && imageUrl!.isNotEmpty) 'imageUrl': imageUrl,
    };
  }
}
