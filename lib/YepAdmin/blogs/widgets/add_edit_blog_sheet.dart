import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/blog_model.dart';

class AddEditBlogSheet extends StatefulWidget {
  final BlogModel? initialBlog;
  final ValueChanged<BlogModel> onSave;

  const AddEditBlogSheet({
    super.key,
    this.initialBlog,
    required this.onSave,
  });

  static void show(
    BuildContext context, {
    BlogModel? blog,
    required ValueChanged<BlogModel> onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditBlogSheet(
        initialBlog: blog,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddEditBlogSheet> createState() => _AddEditBlogSheetState();
}

class _AddEditBlogSheetState extends State<AddEditBlogSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _excerptController;
  late TextEditingController _contentController;
  late TextEditingController _readTimeController;
  late TextEditingController _tagsController;

  late String _selectedCategory;
  late BlogStatus _status;
  late bool _isFeatured;

  final List<String> _categories = [
    'E-Commerce Growth',
    'Seller Guide',
    'Platform Updates',
    'Marketing Tips',
    'Platform Policies',
    'General Announcements',
  ];

  @override
  void initState() {
    super.initState();
    final b = widget.initialBlog;
    _titleController = TextEditingController(text: b?.title ?? '');
    _authorController = TextEditingController(text: b?.author ?? 'Adnan Admin');
    _excerptController = TextEditingController(text: b?.excerpt ?? '');
    _contentController = TextEditingController(text: b?.content ?? '');
    _readTimeController = TextEditingController(text: b?.readTimeMinutes.toString() ?? '4');
    _tagsController = TextEditingController(text: b?.tags.join(', ') ?? '');

    _selectedCategory = b?.category ?? _categories.first;
    if (!_categories.contains(_selectedCategory)) {
      _categories.add(_selectedCategory);
    }
    _status = b?.status ?? BlogStatus.published;
    _isFeatured = b?.isFeatured ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _excerptController.dispose();
    _contentController.dispose();
    _readTimeController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final tagsList = _tagsController.text
          .split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      final blog = BlogModel(
        id: widget.initialBlog?.id ?? 'blog-${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        excerpt: _excerptController.text.trim(),
        content: _contentController.text.trim(),
        category: _selectedCategory,
        author: _authorController.text.trim(),
        status: _status,
        viewsCount: widget.initialBlog?.viewsCount ?? 0,
        readTimeMinutes: int.tryParse(_readTimeController.text.trim()) ?? 4,
        publishedAt: widget.initialBlog?.publishedAt ?? DateTime.now(),
        tags: tagsList,
        isFeatured: _isFeatured,
        icon: widget.initialBlog?.icon ?? Icons.article_outlined,
        iconColor: widget.initialBlog?.iconColor ?? const Color(0xFF2563EB),
      );

      widget.onSave(blog);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialBlog != null;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: keyboardHeight + 16,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Indicator handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.article_rounded, color: Color(0xFF2563EB), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isEditing ? 'Edit Blog Post' : 'Create New Blog',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      padding: const EdgeInsets.all(6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Scrollable Form Fields
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Post Title
                      _buildLabel('Post Title *'),
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        decoration: _inputDecoration('e.g., How to Boost Store Conversions in 2026'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 14),

                      // Category & Status in Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Category Dropdown
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Category *'),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedCategory,
                                      isExpanded: true,
                                      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF64748B)),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF1E293B),
                                      ),
                                      items: _categories.map((c) {
                                        return DropdownMenuItem(value: c, child: Text(c, overflow: TextOverflow.ellipsis));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setState(() => _selectedCategory = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Status Dropdown
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Status'),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<BlogStatus>(
                                      value: _status,
                                      isExpanded: true,
                                      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF64748B)),
                                      items: const [
                                        DropdownMenuItem(
                                          value: BlogStatus.published,
                                          child: Text('Published', style: TextStyle(fontSize: 12.5, color: Color(0xFF059669), fontWeight: FontWeight.bold)),
                                        ),
                                        DropdownMenuItem(
                                          value: BlogStatus.draft,
                                          child: Text('Draft', style: TextStyle(fontSize: 12.5, color: Color(0xFFD97706), fontWeight: FontWeight.bold)),
                                        ),
                                      ],
                                      onChanged: (val) {
                                        if (val != null) setState(() => _status = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Author & Read Time in Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Author'),
                                TextFormField(
                                  controller: _authorController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('e.g. Adnan Admin'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Read Time (min)'),
                                TextFormField(
                                  controller: _readTimeController,
                                  keyboardType: TextInputType.number,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('e.g. 5'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Excerpt / Summary
                      _buildLabel('Short Excerpt *'),
                      TextFormField(
                        controller: _excerptController,
                        maxLines: 2,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDecoration('Provide a brief 1-2 sentence summary of this post...'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Excerpt is required' : null,
                      ),
                      const SizedBox(height: 14),

                      // Full Content
                      _buildLabel('Blog Content *'),
                      TextFormField(
                        controller: _contentController,
                        maxLines: 6,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDecoration('Write the main article content or guidelines here...'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Content is required' : null,
                      ),
                      const SizedBox(height: 14),

                      // Tags
                      _buildLabel('Tags (comma separated)'),
                      TextFormField(
                        controller: _tagsController,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDecoration('e.g. Marketing, Sales, Guidelines'),
                      ),
                      const SizedBox(height: 14),

                      // Featured post switch
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.star_outline_rounded, color: Color(0xFFF59E0B), size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Feature on Highlights',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                            Switch.adaptive(
                              value: _isFeatured,
                              activeColor: const Color(0xFF2563EB),
                              onChanged: (val) => setState(() => _isFeatured = val),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check, size: 16, color: Colors.white),
                      label: Text(
                        isEditing ? 'Save Changes' : 'Publish Blog',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF334155),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }
}
