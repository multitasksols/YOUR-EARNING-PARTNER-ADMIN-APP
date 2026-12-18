import 'package:flutter/material.dart';
import 'package:yep_admin/YepAdmin/categories/models/category_model.dart';
import 'dart:convert';

class CategoryTreeItem extends StatelessWidget {
  final CategoryModel category;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onAddChild;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final Function(CategoryModel child) onEditChild;
  final Function(String childId) onDeleteChild;

  const CategoryTreeItem({
    super.key,
    required this.category,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.onAddChild,
    required this.onEdit,
    required this.onDelete,
    required this.onEditChild,
    required this.onDeleteChild,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExpanded ? const Color(0xFF818CF8) : const Color(0xFFE2E8F0),
          width: isExpanded ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isExpanded
                ? const Color(0xFF6366F1).withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.025),
            blurRadius: isExpanded ? 12 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            // Top-Level Card Header
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: category.hasChildren ? onToggleExpand : null,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      // Expand/Collapse Chevron Indicator
                      if (category.hasChildren)
                        AnimatedRotation(
                          turns: isExpanded ? 0.25 : 0.0,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeInOut,
                          child: Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isExpanded ? const Color(0xFFEEF2FF) : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: isExpanded ? const Color(0xFF4F46E5) : const Color(0xFF64748B),
                            ),
                          ),
                        )
                      else
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade300,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      const SizedBox(width: 10),

                      // Category Icon Box with soft alpha
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: category.iconColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: category.iconColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: category.imageUrl != null && category.imageUrl!.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(11),
                                child: category.imageUrl!.startsWith('data:')
                                    ? Image.memory(base64Decode(category.imageUrl!.split(',').last), width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(category.icon, size: 22, color: category.iconColor))
                                    : Image.network(category.imageUrl!, width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(category.icon, size: 22, color: category.iconColor)),
                              )
                            : Icon(category.icon, size: 22, color: category.iconColor),
                      ),
                      const SizedBox(width: 12),

                      // Name, Domain & Meta Chips
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F172A),
                                letterSpacing: -0.2,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                // Domain Chip
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    category.domain,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),

                                // Products Count Pill
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.inventory_2_outlined, size: 10.5, color: Color(0xFF64748B)),
                                      const SizedBox(width: 3.5),
                                      Text(
                                        '${category.productCount} items',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Subcategories Count Badge
                                if (category.hasChildren)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEEF2FF),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFC7D2FE)),
                                    ),
                                    child: Text(
                                      '${category.childCount} ${category.childCount == 1 ? 'sub' : 'subs'}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF4F46E5),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Actions Popup Menu
                      PopupMenuButton<String>(
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(Icons.more_vert_rounded, size: 17, color: Color(0xFF64748B)),
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 4,
                        onSelected: (val) {
                          switch (val) {
                            case 'add':
                              onAddChild();
                              break;
                            case 'edit':
                              onEdit();
                              break;
                            case 'delete':
                              onDelete();
                              break;
                          }
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'add',
                            child: Row(
                              children: [
                                Icon(Icons.add_circle_outline_rounded, size: 17, color: Color(0xFF4F46E5)),
                                SizedBox(width: 10),
                                Text(
                                  'Add Subcategory',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 17, color: Color(0xFF0F172A)),
                                SizedBox(width: 10),
                                Text(
                                  'Edit Category',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                          const PopupMenuDivider(height: 1),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFEF4444)),
                                SizedBox(width: 10),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFEF4444),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Collapsible Indented Subcategory Tree
            if (category.hasChildren && isExpanded) ...[
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFFF8FAFC),
                  border: Border(
                    top: BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  children: [
                    // Subcategories Header Indicator
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10, left: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.subdirectory_arrow_right_rounded, size: 15, color: Color(0xFF94A3B8)),
                          const SizedBox(width: 6),
                          Text(
                            'SUB-CATEGORIES (${category.childCount})',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Children Cards
                    ...category.children.map((child) => CategoryChildCard(
                      child: child,
                      onEditChild: onEditChild,
                      onDeleteChild: onDeleteChild,
                    )),

                    const SizedBox(height: 4),

                    // Quick "+ Add Subcategory" action button inside the expanded section
                    InkWell(
                      onTap: onAddChild,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFC7D2FE),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded, size: 16, color: Color(0xFF4F46E5)),
                            SizedBox(width: 6),
                            Text(
                              'Add Child Subcategory',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4F46E5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

}

class CategoryChildCard extends StatefulWidget {
  final CategoryModel child;
  final Function(CategoryModel child) onEditChild;
  final Function(String childId) onDeleteChild;

  const CategoryChildCard({
    super.key,
    required this.child,
    required this.onEditChild,
    required this.onDeleteChild,
  });

  @override
  State<CategoryChildCard> createState() => _CategoryChildCardState();
}

class _CategoryChildCardState extends State<CategoryChildCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isExpanded ? const Color(0xFF818CF8) : const Color(0xFFE2E8F0),
              width: _isExpanded ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isExpanded 
                    ? const Color(0xFF6366F1).withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.015),
                blurRadius: _isExpanded ? 8 : 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: child.hasChildren ? () => setState(() => _isExpanded = !_isExpanded) : null,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    if (child.hasChildren)
                      AnimatedRotation(
                        turns: _isExpanded ? 0.25 : 0.0,
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeInOut,
                        child: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _isExpanded ? const Color(0xFFEEF2FF) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 16,
                            color: _isExpanded ? const Color(0xFF4F46E5) : const Color(0xFF64748B),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: Color(0xFF818CF8),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    const SizedBox(width: 10),

                    // Image or Icon Box
                    Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: child.iconColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: child.imageUrl != null && child.imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: child.imageUrl!.startsWith('data:')
                                  ? Image.memory(base64Decode(child.imageUrl!.split(',').last), width: 32, height: 32, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(child.icon, size: 16, color: child.iconColor))
                                  : Image.network(child.imageUrl!, width: 32, height: 32, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(child.icon, size: 16, color: child.iconColor)),
                            )
                          : Icon(child.icon, size: 16, color: child.iconColor),
                    ),
                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            child.name,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Level 2 • ${child.productCount} Products',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF64748B)),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                      tooltip: 'Edit Subcategory',
                      onPressed: () => widget.onEditChild(child),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFEF4444)),
                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                      padding: EdgeInsets.zero,
                      tooltip: 'Delete Subcategory',
                      onPressed: () => widget.onDeleteChild(child.id),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (child.hasChildren && _isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 24, bottom: 8),
            child: Column(
              children: child.children.map((gc) => CategoryGrandchildCard(
                grandchild: gc,
                onEditChild: widget.onEditChild,
                onDeleteChild: widget.onDeleteChild,
              )).toList(),
            ),
          ),
      ],
    );
  }
}

class CategoryGrandchildCard extends StatelessWidget {
  final CategoryModel grandchild;
  final Function(CategoryModel child) onEditChild;
  final Function(String childId) onDeleteChild;

  const CategoryGrandchildCard({
    super.key,
    required this.grandchild,
    required this.onEditChild,
    required this.onDeleteChild,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 3,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFF34D399),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),

          // Image or Icon Box
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: grandchild.iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: grandchild.imageUrl != null && grandchild.imageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: grandchild.imageUrl!.startsWith('data:')
                        ? Image.memory(base64Decode(grandchild.imageUrl!.split(',').last), width: 28, height: 28, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(grandchild.icon, size: 14, color: grandchild.iconColor))
                        : Image.network(grandchild.imageUrl!, width: 28, height: 28, fit: BoxFit.cover, errorBuilder: (_,__,___) => Icon(grandchild.icon, size: 14, color: grandchild.iconColor)),
                  )
                : Icon(grandchild.icon, size: 14, color: grandchild.iconColor),
          ),
          const SizedBox(width: 8),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  grandchild.name,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Level 3 • ${grandchild.productCount} Products',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 14, color: Color(0xFF64748B)),
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            padding: EdgeInsets.zero,
            tooltip: 'Edit Subcategory',
            onPressed: () => onEditChild(grandchild),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, size: 14, color: Color(0xFFEF4444)),
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            padding: EdgeInsets.zero,
            tooltip: 'Delete Subcategory',
            onPressed: () => onDeleteChild(grandchild.id),
          ),
        ],
      ),
    );
  }
}
