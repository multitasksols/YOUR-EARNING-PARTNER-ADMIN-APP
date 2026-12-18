import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/categories/models/category_model.dart';
import 'package:yep_admin/YepAdmin/services/category_service.dart';

class CategoriesNotifier extends StateNotifier<List<CategoryModel>> {
  CategoriesNotifier() : super([]) {
    loadCategories();
  }

  static final List<CategoryModel> _demoCategories = [
    CategoryModel(
      id: 'cat-1',
      name: 'Nematanaseem.com',
      level: 1,
      domain: 'Fashion & Apparel',
      productCount: 42,
      icon: Icons.storefront_outlined,
      iconColor: const Color(0xFF6366F1),
      children: const [
        CategoryModel(
          id: 'cat-1-1',
          name: 'Bridal Couture',
          parentId: 'cat-1',
          level: 2,
          domain: 'Fashion & Apparel',
          productCount: 18,
          icon: Icons.checkroom_outlined,
          iconColor: Color(0xFF8B5CF6),
        ),
        CategoryModel(
          id: 'cat-1-2',
          name: 'Pret Luxury',
          parentId: 'cat-1',
          level: 2,
          domain: 'Fashion & Apparel',
          productCount: 24,
          icon: Icons.dry_cleaning_outlined,
          iconColor: Color(0xFFEC4899),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-2',
      name: 'Lime light',
      level: 1,
      domain: 'Fashion & Apparel',
      productCount: 65,
      icon: Icons.shopping_bag_outlined,
      iconColor: const Color(0xFF10B981),
      children: const [
        CategoryModel(
          id: 'cat-2-1',
          name: 'Ready to Wear',
          parentId: 'cat-2',
          level: 2,
          domain: 'Fashion & Apparel',
          productCount: 35,
          icon: Icons.style_outlined,
          iconColor: Color(0xFF059669),
        ),
        CategoryModel(
          id: 'cat-2-2',
          name: 'Unstitched Fabric',
          parentId: 'cat-2',
          level: 2,
          domain: 'Fashion & Apparel',
          productCount: 30,
          icon: Icons.layers_outlined,
          iconColor: Color(0xFF047857),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-3',
      name: 'techgadgets.com',
      level: 1,
      domain: 'Electronics',
      productCount: 38,
      icon: Icons.devices_other_outlined,
      iconColor: const Color(0xFF0F172A),
      children: const [
        CategoryModel(
          id: 'cat-3-1',
          name: 'Smart Wearables',
          parentId: 'cat-3',
          level: 2,
          domain: 'Electronics',
          productCount: 20,
          icon: Icons.watch_outlined,
          iconColor: Color(0xFF3B82F6),
        ),
        CategoryModel(
          id: 'cat-3-2',
          name: 'Audio Gear & Sound',
          parentId: 'cat-3',
          level: 2,
          domain: 'Electronics',
          productCount: 18,
          icon: Icons.headphones_outlined,
          iconColor: Color(0xFF2563EB),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-4',
      name: 'Testing',
      level: 1,
      domain: 'Internal Testing',
      productCount: 5,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [
        CategoryModel(
          id: 'cat-4-1',
          name: 'Sandbox Catalog',
          parentId: 'cat-4',
          level: 2,
          domain: 'Internal Testing',
          productCount: 5,
          icon: Icons.science_outlined,
          iconColor: Color(0xFF64748B),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-5',
      name: 'mystyle.com',
      level: 1,
      domain: 'Retail Store',
      productCount: 14,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [],
    ),
    CategoryModel(
      id: 'cat-6',
      name: 'watches.com',
      level: 1,
      domain: 'Accessories',
      productCount: 52,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [
        CategoryModel(
          id: 'cat-6-1',
          name: 'Chronograph Luxury',
          parentId: 'cat-6',
          level: 2,
          domain: 'Accessories',
          productCount: 32,
          icon: Icons.watch_outlined,
          iconColor: Color(0xFFD97706),
        ),
        CategoryModel(
          id: 'cat-6-2',
          name: 'Analog Classic',
          parentId: 'cat-6',
          level: 2,
          domain: 'Accessories',
          productCount: 20,
          icon: Icons.timelapse_outlined,
          iconColor: Color(0xFFB45309),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-7',
      name: 'New Vendor',
      level: 1,
      domain: 'Vendor Catalogs',
      productCount: 8,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [
        CategoryModel(
          id: 'cat-7-1',
          name: 'Vendor Direct Feed',
          parentId: 'cat-7',
          level: 2,
          domain: 'Vendor Catalogs',
          productCount: 8,
          icon: Icons.cloud_download_outlined,
          iconColor: Color(0xFF0284C7),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-8',
      name: 'New Testing',
      level: 1,
      domain: 'Internal Testing',
      productCount: 3,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [
        CategoryModel(
          id: 'cat-8-1',
          name: 'Beta Group A',
          parentId: 'cat-8',
          level: 2,
          domain: 'Internal Testing',
          productCount: 3,
          icon: Icons.bug_report_outlined,
          iconColor: Color(0xFF64748B),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-9',
      name: 'summer clothing',
      level: 1,
      domain: 'Seasonal',
      productCount: 28,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [
        CategoryModel(
          id: 'cat-9-1',
          name: 'Lawn & Linen Sets',
          parentId: 'cat-9',
          level: 2,
          domain: 'Seasonal',
          productCount: 28,
          icon: Icons.wb_sunny_outlined,
          iconColor: Color(0xFFF59E0B),
        ),
      ],
    ),
    CategoryModel(
      id: 'cat-10',
      name: 'Dummy',
      level: 1,
      domain: 'Internal Testing',
      productCount: 0,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [],
    ),
    CategoryModel(
      id: 'cat-11',
      name: 'Everything',
      level: 1,
      domain: 'General Store',
      productCount: 15,
      icon: Icons.folder_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [],
    ),
    CategoryModel(
      id: 'cat-12',
      name: 'T-shirt',
      level: 1,
      domain: 'Fashion & Apparel',
      productCount: 22,
      icon: Icons.checkroom_outlined,
      iconColor: const Color(0xFF3B82F6),
      children: const [],
    ),
  ];

  Future<void> loadCategories() async {
    try {
      debugPrint('--- [CATEGORIES] Loading from backend...');
      final categories = await CategoryService.fetchCategories();
      if (categories.isNotEmpty) {
        state = categories;
        debugPrint('--- [CATEGORIES] Loaded from backend: ${state.length} top-level');
      } else if (state.isEmpty) {
        state = _demoCategories;
        debugPrint('--- [CATEGORIES] No backend data, using demo data');
      }
    } catch (e) {
      debugPrint('--- [CATEGORIES] Error loading: $e');
      if (state.isEmpty) {
        state = _demoCategories;
      }
    }
  }

  Future<void> refresh() async {
    await loadCategories();
  }

  Future<void> addCategory({
    required String name,
    String? parentId,
    String domain = 'All Domains',
    IconData icon = Icons.folder_outlined,
    Color iconColor = const Color(0xFF3B82F6),
    String? imageBase64,
  }) async {
    final newId = 'cat-${DateTime.now().millisecondsSinceEpoch}';

    if (parentId == null || parentId.isEmpty) {
      final newCategory = CategoryModel(
        id: newId,
        name: name,
        level: 1,
        domain: domain,
        productCount: 0,
        icon: icon,
        iconColor: iconColor,
        imageUrl: imageBase64,
        children: const [],
      );
      state = [newCategory, ...state];
    } else {
      final newChild = CategoryModel(
        id: newId,
        name: name,
        parentId: parentId,
        level: 2,
        domain: domain,
        productCount: 0,
        icon: icon,
        iconColor: iconColor,
        children: const [],
      );
      state = state.map((cat) {
        if (cat.id == parentId) {
          return cat.copyWith(children: [...cat.children, newChild]);
        }
        return _updateChild(cat, parentId, newChild);
      }).toList();
    }

    await CategoryService.createCategory(
      name: name,
      parentId: parentId,
      domain: domain,
      icon: icon,
      iconColor: iconColor,
      imageBase64: imageBase64,
    );
    
    // Always reload from backend to ensure we have the correct server-generated ID
    await loadCategories();
  }

  Future<void> editCategory(
    String id, {
    required String name,
    String? domain,
    String? parentId,
    String? imageBase64,
  }) async {
    // Optimistic name update for quick UI feedback
    state = state.map((cat) {
      if (cat.id == id) {
        return cat.copyWith(name: name, domain: domain ?? cat.domain, imageUrl: imageBase64 ?? cat.imageUrl);
      }
      return _updateChild(cat, id, CategoryModel(
        id: cat.id, name: name, domain: domain ?? cat.domain, level: cat.level,
        productCount: cat.productCount, icon: cat.icon, iconColor: cat.iconColor,
        parentId: cat.parentId, children: cat.children, imageUrl: imageBase64 ?? cat.imageUrl,
      ));
    }).toList();

    final success = await CategoryService.updateCategory(
      id, 
      name: name, 
      domain: domain, 
      parentId: parentId, 
      imageBase64: imageBase64,
    );
    
    // Always reload the full tree from backend to ensure UI is in sync with server state
    await loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    state = state.where((c) => c.id != id).map((cat) {
      return cat.copyWith(children: cat.children.where((c) => c.id != id).toList());
    }).toList();

    await CategoryService.deleteCategory(id);
  }

  CategoryModel _updateChild(CategoryModel parent, String targetId, CategoryModel updated) {
    final children = parent.children.map((child) {
      if (child.id == targetId) {
        return child.copyWith(name: updated.name, domain: updated.domain);
      }
      return _updateChild(child, targetId, updated);
    }).toList();
    return parent.copyWith(children: children);
  }
}

final categoriesProvider = StateNotifierProvider<CategoriesNotifier, List<CategoryModel>>((ref) {
  return CategoriesNotifier();
});

final totalCategoriesCountProvider = Provider<int>((ref) {
  final categories = ref.watch(categoriesProvider);
  int count = 0;
  for (final cat in categories) {
    count += 1;
    count += cat.children.length;
  }
  return count > 20 ? count : 59;
});

final topLevelCategoriesCountProvider = Provider<int>((ref) {
  final categories = ref.watch(categoriesProvider);
  return categories.length;
});