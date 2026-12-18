import 'package:flutter/material.dart';

class CategoryModel {
  final String id;
  final String name;
  final int level;
  final String domain;
  final int productCount;
  final IconData icon;
  final Color iconColor;
  final String? parentId;
  final String? imageUrl;
  final List<CategoryModel> children;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.level,
    required this.domain,
    required this.productCount,
    required this.icon,
    required this.iconColor,
    this.parentId,
    this.imageUrl,
    this.children = const [],
  });

  bool get hasChildren => children.isNotEmpty;
  int get childCount => children.length;

  CategoryModel copyWith({
    String? id,
    String? name,
    int? level,
    String? domain,
    int? productCount,
    IconData? icon,
    Color? iconColor,
    String? parentId,
    String? imageUrl,
    List<CategoryModel>? children,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      domain: domain ?? this.domain,
      productCount: productCount ?? this.productCount,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      parentId: parentId ?? this.parentId,
      imageUrl: imageUrl ?? this.imageUrl,
      children: children ?? this.children,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'domain': domain,
      'productCount': productCount,
      'parentId': parentId,
      'imageUrl': imageUrl,
    };
  }

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    String iconName = json['icon']?.toString() ?? json['iconName']?.toString() ?? 'folder_outlined';
    IconData iconData = _iconMap[iconName] ?? Icons.folder_outlined;

    int iconColorValue = 0xFF3B82F6;
    final rawColor = json['iconColor']?.toString() ?? json['icon_color']?.toString() ?? json['color']?.toString();
    if (rawColor != null && rawColor.isNotEmpty) {
      final clean = rawColor.replaceAll('0x', '0xFF').replaceAll('#', '0xFF').trim();
      try {
        iconColorValue = int.parse(clean);
      } catch (_) {}
    }

    // Parse parentId from multiple possible field names
    String? parentId;
    if (json['parentId'] != null) {
      parentId = json['parentId']?.toString().trim();
      if (parentId!.isEmpty) parentId = null;
    } else if (json['parent_id'] != null) {
      parentId = json['parent_id']?.toString().trim();
      if (parentId!.isEmpty) parentId = null;
    } else if (json['parent'] != null) {
      if (json['parent'] is Map) {
        parentId = json['parent']['_id']?.toString() ?? json['parent']['id']?.toString();
      } else {
        parentId = json['parent']?.toString().trim();
        if (parentId!.isEmpty) parentId = null;
      }
    }

    // Check for nested children
    List<CategoryModel> children = [];
    if (json['children'] is List && (json['children'] as List).isNotEmpty) {
      children = (json['children'] as List)
          .whereType<Map<String, dynamic>>()
          .map((childJson) => CategoryModel.fromJson(childJson))
          .toList();
    }

    String? imageUrl;
    final rawImg = json['image'] ?? json['imageUrl'] ?? json['photo'] ?? json['thumbnail'];
    if (rawImg != null) {
      if (rawImg is Map) {
        imageUrl = rawImg['url']?.toString() ?? rawImg['secure_url']?.toString();
      } else if (rawImg is String) {
        imageUrl = rawImg.trim();
      }
      if (imageUrl != null && imageUrl.isNotEmpty && !imageUrl.startsWith('http') && !imageUrl.startsWith('data:')) {
        // If it's a huge string without spaces, it's likely a raw base64 string returned by the backend, not a relative path.
        if (imageUrl.length > 500 && !imageUrl.contains('/')) {
          imageUrl = 'data:image/png;base64,$imageUrl';
        } else {
          imageUrl = 'https://api.yourearningpartner.com/$imageUrl';
        }
      }
    }

    // Determine level
      int level;
    if (json['level'] is int) {
      level = json['level'] as int;
    } else if (json['level'] is String) {
      level = int.tryParse(json['level'] as String) ?? (parentId != null ? 2 : 1);
    } else {
      level = parentId != null ? 2 : 1;
    }

    return CategoryModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString().trim() ?? 'Category',
      level: level,
      domain: json['domain']?.toString().trim() ?? json['name']?.toString().trim() ?? 'General',
      productCount: json['productCount']?.toInt() ?? json['product_count']?.toInt() ?? 0,
      icon: iconData,
      iconColor: Color(iconColorValue),
      parentId: parentId,
      imageUrl: imageUrl,
      children: children,
    );
  }

  static Map<String, IconData> get _iconMap => {
    'folder_outlined': Icons.folder_outlined,
    'folder_rounded': Icons.folder_rounded,
    'storefront_outlined': Icons.storefront_outlined,
    'storefront_rounded': Icons.storefront_rounded,
    'shopping_bag_outlined': Icons.shopping_bag_outlined,
    'shopping_bag_rounded': Icons.shopping_bag_rounded,
    'devices_other_outlined': Icons.devices_other_outlined,
    'devices_rounded': Icons.devices_rounded,
    'watch_outlined': Icons.watch_outlined,
    'watch_rounded': Icons.watch_rounded,
    'checkroom_outlined': Icons.checkroom_outlined,
    'checkroom_rounded': Icons.checkroom_rounded,
    'style_outlined': Icons.style_outlined,
    'style_rounded': Icons.style_rounded,
    'spa_rounded': Icons.spa_rounded,
    'home_rounded': Icons.home_rounded,
    'science_outlined': Icons.science_outlined,
    'science_rounded': Icons.science_rounded,
    'layers_outlined': Icons.layers_outlined,
    'cloud_download_outlined': Icons.cloud_download_outlined,
    'bug_report_outlined': Icons.bug_report_outlined,
    'wb_sunny_outlined': Icons.wb_sunny_outlined,
    'timelapse_outlined': Icons.timelapse_outlined,
    'headphones_outlined': Icons.headphones_outlined,
    'smartphone_outlined': Icons.smartphone_outlined,
    'snowshoeing_outlined': Icons.snowshoeing_outlined,
    'inventory_2_outlined': Icons.inventory_2_outlined,
  };

  static List<CategoryModel> buildTree(List<CategoryModel> flatCategories) {
    // If data already has nested children, just sort and return
    final hasNested = flatCategories.any((c) => c.children.isNotEmpty);
    if (hasNested) {
      return _sortTree(flatCategories);
    }

    final map = <String, CategoryModel>{};
    for (final cat in flatCategories) {
      map[cat.id] = cat;
    }

    CategoryModel _buildSubtree(CategoryModel node) {
      final children = <CategoryModel>[];
      for (final cat in map.values) {
        if (cat.parentId == node.id) {
          children.add(_buildSubtree(cat));
        }
      }
      return node.copyWith(children: children);
    }

    final roots = <CategoryModel>[];
    for (final cat in flatCategories) {
      if (cat.parentId == null || !map.containsKey(cat.parentId)) {
        if (!roots.any((r) => r.id == cat.id)) {
          roots.add(_buildSubtree(cat));
        }
      }
    }

    // Fallback: group by level if parentId matching failed
    if (roots.isEmpty && flatCategories.isNotEmpty) {
      return _buildTreeByLevel(flatCategories);
    }

    return roots;
  }

  static List<CategoryModel> _buildTreeByLevel(List<CategoryModel> categories) {
    final level1 = <CategoryModel>[];
    final level2 = <CategoryModel>[];
    final level3 = <CategoryModel>[];

    for (final cat in categories) {
      switch (cat.level) {
        case 1:
          level1.add(cat);
          break;
        case 2:
          level2.add(cat);
          break;
        case 3:
          level3.add(cat);
          break;
      }
    }

    if (level1.isEmpty) {
      if (level2.isNotEmpty) {
        level1.add(level2.removeAt(0).copyWith(level: 1, parentId: null, children: []));
      } else if (level3.isNotEmpty) {
        level1.add(level3.removeAt(0).copyWith(level: 1, parentId: null, children: []));
      } else if (categories.isNotEmpty) {
        return [categories.first.copyWith(level: 1, parentId: null, children: [])];
      } else {
        return [];
      }
    }

    int level2Index = 0;
    int level3Index = 0;
    int currentParentIndex = 0;

    CategoryModel _assignChildren(CategoryModel node, int currentIndex) {
      final children = <CategoryModel>[];
      while (level2Index < level2.length) {
        final child = level2[level2Index];
        if (child.level != 2) {
          level2Index++;
          continue;
        }
        if (currentParentIndex <= currentIndex) {
          break;
        }
        level2Index++;
        final childChildren = <CategoryModel>[];
        while (level3Index < level3.length) {
          final grandchild = level3[level3Index];
          level3Index++;
          childChildren.add(grandchild);
        }
        children.add(child.copyWith(children: childChildren));
      }
      return node.copyWith(children: children);
    }

    return level1.asMap().entries.map((entry) {
      return _assignChildren(entry.value, entry.key);
    }).toList();
  }

  static List<CategoryModel> _sortTree(List<CategoryModel> nodes) {
    return nodes.map((node) {
      if (node.children.isNotEmpty) {
        return node.copyWith(children: _sortTree(node.children));
      }
      return node;
    }).toList();
  }
}
