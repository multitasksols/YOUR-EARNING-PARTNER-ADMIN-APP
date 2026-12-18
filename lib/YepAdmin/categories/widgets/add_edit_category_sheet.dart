import 'package:flutter/material.dart';
import 'package:yep_admin/YepAdmin/categories/models/category_model.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class AddEditCategorySheet extends StatefulWidget {
  final CategoryModel? existingCategory;
  final List<CategoryModel> availableParents;
  final Function({
    required String name,
    String? parentId,
    String? domain,
    String? imageBase64,
  }) onSave;

  const AddEditCategorySheet({
    super.key,
    this.existingCategory,
    required this.availableParents,
    required this.onSave,
  });

  static Future<void> show(
    BuildContext context, {
    CategoryModel? existingCategory,
    required List<CategoryModel> availableParents,
    required Function({
      required String name,
      String? parentId,
      String? domain,
      String? imageBase64,
    }) onSave,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddEditCategorySheet(
        existingCategory: existingCategory,
        availableParents: availableParents,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddEditCategorySheet> createState() => _AddEditCategorySheetState();
}

class _AddEditCategorySheetState extends State<AddEditCategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  String? _selectedParentId;
  String? _logoUrl;
  late List<CategoryModel> _flattenedCategories;

  List<CategoryModel> _getFlattenedCategories(List<CategoryModel> nodes) {
    List<CategoryModel> list = [];
    for (final node in nodes) {
      list.add(node);
      if (node.children.isNotEmpty) {
        list.addAll(_getFlattenedCategories(node.children));
      }
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    final cat = widget.existingCategory;
    _nameController = TextEditingController(text: cat?.name ?? '');
    
    _flattenedCategories = _getFlattenedCategories(widget.availableParents);
    
    // Ensure the selected parent ID exists in the full flattened list
    final bool parentExists = _flattenedCategories.any((p) => p.id == cat?.parentId);
    _selectedParentId = parentExists ? cat?.parentId : null;
    
    _logoUrl = cat?.imageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Select Image Source',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Color(0xFF3B82F6)),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF3B82F6)),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    try {
      final picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 60, // Compress to avoid huge base64 strings
        maxWidth: 800,
        maxHeight: 800,
      );
      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        final extension = image.name.split('.').last.toLowerCase();
        final mimeType = extension == 'png' ? 'image/png' : 'image/jpeg';
        
        setState(() { 
          _logoUrl = 'data:$mimeType;base64,$base64String'; 
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingCategory != null;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Category' : 'Add Category',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 22, color: Color(0xFF94A3B8)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              
              Divider(color: Colors.grey.shade100, height: 16),
              const SizedBox(height: 16),

              // Category Name Label & Input
              const Text(
                'CATEGORY DESIGNATION',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF0F172A)),
                decoration: InputDecoration(
                  hintText: 'e.g. Casual belts',
                  hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFCBD5E1), fontWeight: FontWeight.w400),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFF1F5F9)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFF1F5F9)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Parent Category
              const Text(
                'HIERARCHY POSITION (PARENT)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                value: _selectedParentId,
                isExpanded: true,
                itemHeight: 56, // Increased height to allow for padded cards
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF0F172A)),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.account_tree_outlined, size: 18, color: Color(0xFF94A3B8)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                  ),
                ),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFFCBD5E1)),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('None (Top-Level)', style: TextStyle(color: Color(0xFF94A3B8)), overflow: TextOverflow.ellipsis),
                  ),
                  ..._flattenedCategories.map((parent) {
                    final double padding = (parent.level - 1) * 20.0;
                    
                    Color bgColor = Colors.transparent;
                    Color borderColor = Colors.transparent;
                    
                    if (parent.level == 1) {
                      bgColor = const Color(0xFFF8FAFC);
                      borderColor = const Color(0xFFE2E8F0);
                    } else if (parent.level == 2) {
                      bgColor = const Color(0xFFF0F9FF);
                      borderColor = const Color(0xFFE0F2FE);
                    } else {
                      bgColor = const Color(0xFFF0FDF4);
                      borderColor = const Color(0xFFDCFCE7);
                    }

                    return DropdownMenuItem<String?>(
                      value: parent.id,
                      child: Padding(
                        padding: EdgeInsets.only(left: padding),
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4), // Vertical padding between cards
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), // Increased inner padding
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(24), // Highly circular edges
                            border: Border.all(color: borderColor),
                            boxShadow: parent.level == 1 ? [
                              BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 4, offset: const Offset(0, 1))
                            ] : null,
                          ),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: parent.level > 1
                                        ? Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.subdirectory_arrow_right_rounded, size: 14, color: Color(0xFF94A3B8)),
                                              const SizedBox(width: 6),
                                              Icon(parent.icon, size: 16, color: parent.iconColor),
                                            ],
                                          )
                                        : Icon(parent.icon, size: 18, color: parent.iconColor),
                                  ),
                                ),
                                TextSpan(
                                  text: parent.name,
                                  style: TextStyle(
                                    color: parent.level == 1 ? const Color(0xFF0F172A) : const Color(0xFF334155),
                                    fontWeight: parent.level == 1 ? FontWeight.w700 : FontWeight.w600,
                                    fontSize: parent.level == 1 ? 14 : 13,
                                  ),
                                ),
                              ],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    );
                  }),
                ],
                selectedItemBuilder: (context) {
                  return [
                    const Text('None (Top-Level)', style: TextStyle(color: Color(0xFF0F172A))),
                    ..._flattenedCategories.map((parent) {
                      return Text.rich(
                        TextSpan(
                          children: [
                            WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Icon(parent.icon, size: 18, color: parent.iconColor),
                              ),
                            ),
                            TextSpan(
                              text: parent.name,
                              style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        overflow: TextOverflow.ellipsis,
                      );
                    }),
                  ];
                },
                onChanged: (val) {
                  setState(() {
                    _selectedParentId = val;
                  });
                },
              ),
              const SizedBox(height: 12),

              // Hierarchy Guide Alert
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F9FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0F2FE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, size: 14, color: Color(0xFF0284C7)),
                        SizedBox(width: 6),
                        Text(
                          'HIERARCHY GUIDE',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF0284C7), letterSpacing: 0.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildGuideRow(Icons.folder, 'Top Level - Root categories (e.g., Men, Women)'),
                    _buildGuideRow(Icons.folder_open, 'Level 1 - Main categories (e.g., Clothing, Shoes)'),
                    _buildGuideRow(Icons.file_copy_outlined, 'Level 2 - Subcategories (e.g., T-Shirts, Jeans)'),
                    _buildGuideRow(Icons.assignment_outlined, 'Level 3+ - Specific types (e.g., Casual, Formal)'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Visual Branding
              const Text(
                'VISUAL BRANDING / LOGO',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0), style: BorderStyle.none),
                ),
                child: CustomPaint(
                  painter: _DashedBorderPainter(color: const Color(0xFFCBD5E1), radius: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFF1F5F9)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: _logoUrl != null && _logoUrl!.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: _logoUrl!.startsWith('data:')
                                      ? Image.memory(
                                          base64Decode(_logoUrl!.split(',').last),
                                          width: 64,
                                          height: 64,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.network(
                                          _logoUrl!,
                                          width: 64,
                                          height: 64,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Color(0xFFCBD5E1)),
                                        ),
                                )
                              : const Text(
                                  'C',
                                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFFCBD5E1)),
                                ),
                        ),
                        const SizedBox(width: 20),
                        InkWell(
                          onTap: _pickImage,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.file_upload_outlined, size: 16, color: Color(0xFF2563EB)),
                                SizedBox(width: 6),
                                Text(
                                  'UPLOAD LOGO',
                                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF2563EB)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    ),
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState?.validate() ?? false) {
                        // The user wanted this to send imageBase64, but since we didn't actually pick a local file
                        // _logoUrl will just be the old URL or null, unless we implement base64 extraction.
                        // Here we just pass the values to onSave.
                        widget.onSave(
                          name: _nameController.text.trim(),
                          parentId: _selectedParentId,
                          domain: widget.existingCategory?.domain, // maintain old domain since it's removed from UI
                          imageBase64: _logoUrl != widget.existingCategory?.imageUrl && _logoUrl != null && _logoUrl!.startsWith('data:') ? _logoUrl : null,
                        );
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text(
                      'SAVE CHANGES',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 12, color: const Color(0xFFD97706)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 10, color: Color(0xFF475569), fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    
    final Path path = Path();
    path.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, size.width, size.height), Radius.circular(radius)));
    
    // We cannot easily dash a path in standard flutter canvas without an external package (like path_drawing)
    // For simplicity, we'll draw a solid border that looks soft if dash is not easily available,
    // OR we draw a simple dash manually around the rect.
    // For this context, standard border is acceptable since path_drawing is not in pubspec.
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
