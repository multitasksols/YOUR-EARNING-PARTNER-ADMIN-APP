import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/categories_provider.dart';
import '../categories/models/category_model.dart';
import 'widgets/category_tree_item.dart';
import 'widgets/add_edit_category_sheet.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedIds = {};
  String _selectedTopLevelId = 'all';

  void _toggleExpand(String id) {
    setState(() {
      if (_expandedIds.contains(id)) {
        _expandedIds.remove(id);
      } else {
        _expandedIds.add(id);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CategoryModel> _filterCategories(List<CategoryModel> categories) {
    var filtered = categories;

    if (_selectedTopLevelId != 'all') {
      filtered = filtered.where((cat) => cat.id == _selectedTopLevelId).toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return filtered;

    return filtered.where((category) {
      return category.name.toLowerCase().contains(query) ||
          category.domain.toLowerCase().contains(query);
    }).toList();
  }

  void _addCategory() async {
    AddEditCategorySheet.show(
      context,
      availableParents: ref.read(categoriesProvider),
      onSave: ({required name, parentId, domain, imageBase64}) {
        ref.read(categoriesProvider.notifier).addCategory(
          name: name,
          parentId: parentId,
          domain: domain ?? 'All Domains',
          imageBase64: imageBase64,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final filteredCategories = _filterCategories(categories);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 24), onPressed: () => Navigator.pop(context),),
        title: const Text(
          'Categories',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _addCategory,
            icon: const Icon(Icons.add_rounded, color: Color(0xFF2563EB)),
          ),
        ],
      ),
      body: SafeArea(
        child:       RefreshIndicator(
          onRefresh: () async {
            await ref.read(categoriesProvider.notifier).refresh();
          },
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildFilterBar(categories),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: filteredCategories.isEmpty
                    ? SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            'No categories found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final category = filteredCategories[index];
                            return CategoryTreeItem(
                              category: category,
                              isExpanded: _expandedIds.contains(category.id),
                              onToggleExpand: () => _toggleExpand(category.id),
                              onAddChild: () {
                                AddEditCategorySheet.show(
                                  context,
                                  availableParents: filteredCategories,
                                  onSave: ({required name, parentId, domain, imageBase64}) {
                                    ref.read(categoriesProvider.notifier).addCategory(
                                      name: name,
                                      parentId: parentId ?? category.id,
                                      domain: domain ?? 'All Domains',
                                      imageBase64: imageBase64,
                                    );
                                  },
                                );
                              },
                              onEdit: () {
                                AddEditCategorySheet.show(
                                  context,
                                  existingCategory: category,
                                  availableParents: filteredCategories,
                                  onSave: ({required name, parentId, domain, imageBase64}) {
                                    ref.read(categoriesProvider.notifier).editCategory(
                                      category.id,
                                      name: name,
                                      domain: domain,
                                      parentId: parentId,
                                      imageBase64: imageBase64,
                                    );
                                  },
                                );
                              },
                              onDelete: () => ref.read(categoriesProvider.notifier).deleteCategory(category.id),
                              onEditChild: (child) {
                                AddEditCategorySheet.show(
                                  context,
                                  existingCategory: child,
                                  availableParents: filteredCategories,
                                  onSave: ({required name, parentId, domain, imageBase64}) {
                                    ref.read(categoriesProvider.notifier).editCategory(
                                      child.id,
                                      name: name,
                                      domain: domain,
                                      parentId: parentId,
                                      imageBase64: imageBase64,
                                    );
                                  },
                                );
                              },
                              onDeleteChild: (childId) => ref.read(categoriesProvider.notifier).deleteCategory(childId),
                            );
                          },
                          childCount: filteredCategories.length,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(List<CategoryModel> allCategories) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        children: [
          // Search Bar
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintText: 'Search categories...',
                hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF64748B)),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF64748B)),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Dropdown and Action Buttons
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedTopLevelId,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
                      style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                      items: [
                        const DropdownMenuItem(
                          value: 'all',
                          child: Text('All Domains (Top-Level)'),
                        ),
                        ...allCategories.map((cat) => DropdownMenuItem(
                          value: cat.id,
                          child: Text(cat.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                        )),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedTopLevelId = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Expand All
              InkWell(
                onTap: () {
                  setState(() {
                    _expandedIds.addAll(allCategories.map((c) => c.id));
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Text(
                    'EXPAND ALL',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF2563EB)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Collapse All
              InkWell(
                onTap: () {
                  setState(() {
                    _expandedIds.clear();
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Text(
                    'COLLAPSE ALL',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF475569)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
