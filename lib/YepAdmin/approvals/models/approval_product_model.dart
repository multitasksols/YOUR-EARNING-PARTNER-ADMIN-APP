import 'package:flutter/material.dart';

enum ApprovalStatus {
  pending,
  approved,
  rejected;

  String get label {
    switch (this) {
      case ApprovalStatus.pending:
        return 'PENDING';
      case ApprovalStatus.approved:
        return 'APPROVED';
      case ApprovalStatus.rejected:
        return 'REJECTED';
    }
  }

  Color get color {
    switch (this) {
      case ApprovalStatus.pending:
        return const Color(0xFFF59E0B);
      case ApprovalStatus.approved:
        return const Color(0xFF10B981);
      case ApprovalStatus.rejected:
        return const Color(0xFFEF4444);
    }
  }

  Color get bgColor {
    switch (this) {
      case ApprovalStatus.pending:
        return const Color(0xFFFFFBEB);
      case ApprovalStatus.approved:
        return const Color(0xFFECFDF5);
      case ApprovalStatus.rejected:
        return const Color(0xFFFEF2F2);
    }
  }
}

class ApprovalProductModel {
  final String id;
  final String name;
  final String sku;
  final String storeName;
  final String vendorRole;
  final String category;
  final double price;
  final int stock;
  final DateTime submittedDate;
  final String vendorEmail;
  final String vendorName;
  final String domainName;
  final String categoryName;
  final bool isActive;
  final ApprovalStatus status;
  final IconData icon;
  final Color iconColor;
  final String? imageUrl;
  final String? rejectionReason;
  final String? description;
  final Map<String, String>? specifications;

  const ApprovalProductModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.storeName,
    this.vendorEmail = '',
    this.vendorName = '',
    required this.vendorRole,
    this.domainName = '',
    this.categoryName = '',
    required this.category,
    required this.price,
    required this.stock,
    required this.submittedDate,
    required this.status,
    this.isActive = true,
    required this.icon,
    required this.iconColor,
    this.imageUrl,
    this.rejectionReason,
    this.description,
    this.specifications,
  });

  ApprovalProductModel copyWith({
    String? id,
    String? name,
    String? sku,
    String? storeName,
    String? vendorEmail,
    String? vendorName,
    String? vendorRole,
    String? domainName,
    String? categoryName,
    String? category,
    double? price,
    int? stock,
    DateTime? submittedDate,
    ApprovalStatus? status,
    bool? isActive,
    IconData? icon,
    Color? iconColor,
    String? imageUrl,
    String? rejectionReason,
    String? description,
    Map<String, String>? specifications,
  }) {
    return ApprovalProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      storeName: storeName ?? this.storeName,
      vendorEmail: vendorEmail ?? this.vendorEmail,
      vendorName: vendorName ?? this.vendorName,
      vendorRole: vendorRole ?? this.vendorRole,
      domainName: domainName ?? this.domainName,
      categoryName: categoryName ?? this.categoryName,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      submittedDate: submittedDate ?? this.submittedDate,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      imageUrl: imageUrl ?? this.imageUrl,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      description: description ?? this.description,
      specifications: specifications ?? this.specifications,
    );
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

    if (rawImg is Map) {
      final urlString = (rawImg['url'] ??
              rawImg['secure_url'] ??
              rawImg['src'] ??
              rawImg['path'])
          ?.toString()
          .trim();
      if (urlString != null && urlString.isNotEmpty) {
        return _normalizeUrl(urlString);
      }
    } else if (rawImg is String && rawImg.trim().isNotEmpty) {
      return _normalizeUrl(rawImg.trim());
    }

    return null;
  }

  static String _normalizeUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    final cleanPath = url.replaceFirst(RegExp(r'^/+'), '');
    return 'https://api.yourearningpartner.com/$cleanPath';
  }

  static ({IconData icon, Color color}) _getCategoryStyle(String category, String name) {
    final lower = '$category $name'.toLowerCase();
    if (lower.contains('headphone') || lower.contains('audio') || lower.contains('sound')) {
      return (icon: Icons.headphones_outlined, color: const Color(0xFF2563EB));
    }
    if (lower.contains('shoe') || lower.contains('sneaker') || lower.contains('footwear')) {
      return (icon: Icons.snowshoeing_outlined, color: const Color(0xFF10B981));
    }
    if (lower.contains('watch') || lower.contains('wearable')) {
      return (icon: Icons.watch_outlined, color: const Color(0xFF8B5CF6));
    }
    if (lower.contains('phone') || lower.contains('mobile') || lower.contains('tech')) {
      return (icon: Icons.smartphone_outlined, color: const Color(0xFF0284C7));
    }
    if (lower.contains('cloth') || lower.contains('shirt') || lower.contains('dress') || lower.contains('fashion')) {
      return (icon: Icons.checkroom_outlined, color: const Color(0xFFEC4899));
    }
    return (icon: Icons.inventory_2_outlined, color: const Color(0xFF6366F1));
  }

  factory ApprovalProductModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['_id'] ?? json['id'];
    final id = normalizeId(rawId);

    final name = json['name']?.toString().trim() ?? 'Product';
    final sku = json['sku']?.toString().trim() ?? 'SKU-${id.length >= 6 ? id.substring(id.length - 6).toUpperCase() : '000'}';

    // Store Name & Vendor Role & Email
    String storeName = 'Verified Seller';
    String vendorName = '';
    String vendorEmail = '';
    String vendorRole = 'SELLER';

    final createdBy = json['createdBy'];
    if (createdBy is Map) {
      final sName = createdBy['storeName']?.toString().trim();
      final fName = createdBy['firstname']?.toString().trim() ?? '';
      final lName = createdBy['lastname']?.toString().trim() ?? '';
      final fullName = '$fName $lName'.trim();
      final email = createdBy['email']?.toString().trim() ?? '';
      final role = createdBy['role']?.toString().toLowerCase();

      if (fullName.isNotEmpty) {
        vendorName = fullName;
      } else if (sName != null && sName.isNotEmpty) {
        vendorName = sName;
      }

      if (sName != null && sName.isNotEmpty) {
        storeName = sName;
      } else if (fullName.isNotEmpty) {
        storeName = fullName;
      }

      if (email.isNotEmpty) {
        vendorEmail = email;
      }

      if (role == 'store_owner') {
        vendorRole = 'STORE';
      }
    } else if (json['store'] != null && json['store'].toString().trim().isNotEmpty) {
      storeName = json['store'].toString().trim();
      vendorName = storeName;
      vendorRole = 'STORE';
    } else if (json['storeName'] != null && json['storeName'].toString().trim().isNotEmpty) {
      storeName = json['storeName'].toString().trim();
      vendorName = storeName;
      vendorRole = 'STORE';
    }

    if (vendorEmail.isEmpty) {
      if (json['vendorEmail'] != null) {
        vendorEmail = json['vendorEmail'].toString().trim();
      } else if (json['email'] != null) {
        vendorEmail = json['email'].toString().trim();
      } else if (storeName.toLowerCase().contains('summer')) {
        vendorEmail = 'storevendor@yep.com';
      } else {
        vendorEmail = 'zeeshanzeroone1@gmail.com';
      }
    }

    if (vendorName.isEmpty) {
      vendorName = storeName.isNotEmpty ? storeName : 'ZEESHAN HAIDER';
    }

    // Category & Domain Path
    String domainName = '';
    if (json['domain'] is Map) {
      domainName = json['domain']['name']?.toString().trim() ?? '';
    } else if (json['domain'] is String) {
      domainName = json['domain'].toString().trim();
    }

    String categoryName = '';
    if (json['category'] is Map) {
      categoryName = json['category']['name']?.toString().trim() ?? '';
    } else if (json['category'] is String) {
      categoryName = json['category'].toString().trim();
    }

    if (domainName.isEmpty && categoryName.isEmpty && json['category'] is String) {
      final parts = json['category'].toString().split('>');
      if (parts.length >= 2) {
        domainName = parts[0].trim();
        categoryName = parts[1].trim();
      } else {
        domainName = parts[0].trim();
        categoryName = parts[0].trim();
      }
    }
    if (domainName.isEmpty) domainName = categoryName.isNotEmpty ? categoryName : 'NEW TESTING';
    if (categoryName.isEmpty) categoryName = domainName.isNotEmpty ? domainName : 'NEW TESTING';

    final category = '$domainName > $categoryName';

    final price = double.tryParse(json['price']?.toString() ?? '') ?? 0.0;
    final stock = int.tryParse(json['stock']?.toString() ?? '') ?? 0;

    final dateStr = json['createdAt']?.toString() ?? json['submittedDate']?.toString();
    final submittedDate = dateStr != null ? (DateTime.tryParse(dateStr) ?? DateTime.now()) : DateTime.now();

    // Active status (live vs delisted)
    final rawIsActive = json['isActive'];
    final bool isActive = rawIsActive == null ? true : (rawIsActive == true || rawIsActive.toString().toLowerCase() == 'true');

    // Approval Status
    final rawStatus = (json['approvalStatus'] ?? json['status'])?.toString().toLowerCase().trim();
    ApprovalStatus status;
    if (rawStatus == 'pending' || rawStatus == 'pending_approval' || rawStatus == 'unapproved') {
      status = ApprovalStatus.pending;
    } else if (rawStatus == 'rejected' || rawStatus == 'declined') {
      status = ApprovalStatus.rejected;
    } else {
      status = ApprovalStatus.approved;
    }

    final style = _getCategoryStyle(category, name);
    final imageUrl = extractImageUrl(json);
    final rejectionReason = json['rejectionReason']?.toString() ?? json['reason']?.toString();
    final description = json['description']?.toString();

    // Build specifications
    final specs = <String, String>{};
    if (json['sizes'] is List && (json['sizes'] as List).isNotEmpty) {
      specs['Available Sizes'] = (json['sizes'] as List).join(', ');
    }
    if (json['colors'] is List && (json['colors'] as List).isNotEmpty) {
      final colorList = (json['colors'] as List).map((c) {
        if (c is Map && c['name'] != null) return c['name'].toString();
        if (c is String) return c;
        return null;
      }).whereType<String>().toList();
      if (colorList.isNotEmpty) {
        specs['Colors'] = colorList.join(', ');
      }
    }
    if (json['sku'] != null) {
      specs['SKU Code'] = json['sku'].toString();
    }
    if (json['personalEarning'] != null) {
      specs['Vendor Earning'] = 'Rs. ${json['personalEarning']}';
    }

    return ApprovalProductModel(
      id: id,
      name: name,
      sku: sku,
      storeName: storeName,
      vendorEmail: vendorEmail,
      vendorName: vendorName,
      vendorRole: vendorRole,
      domainName: domainName,
      categoryName: categoryName,
      category: category,
      price: price,
      stock: stock,
      submittedDate: submittedDate,
      status: status,
      isActive: isActive,
      icon: style.icon,
      iconColor: style.color,
      imageUrl: imageUrl,
      rejectionReason: rejectionReason,
      description: description,
      specifications: specs.isNotEmpty ? specs : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'storeName': storeName,
      'vendorEmail': vendorEmail,
      'vendorName': vendorName,
      'vendorRole': vendorRole,
      'domainName': domainName,
      'categoryName': categoryName,
      'category': category,
      'price': price,
      'stock': stock,
      'submittedDate': submittedDate.toIso8601String(),
      'approvalStatus': status.name,
      'isActive': isActive,
      'imageUrl': imageUrl,
      'rejectionReason': rejectionReason,
      'description': description,
    };
  }
}
