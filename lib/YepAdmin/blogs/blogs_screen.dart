import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/blogs_provider.dart';
import 'models/blog_model.dart';
import 'widgets/blog_card.dart';
import 'widgets/add_edit_blog_sheet.dart';
import 'widgets/blog_detail_sheet.dart';

class BlogsScreen extends ConsumerStatefulWidget {
  const BlogsScreen({super.key});

  @override
  ConsumerState<BlogsScreen> createState() => _BlogsScreenState();
}

class _BlogsScreenState extends ConsumerState<BlogsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All Blogs';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BlogModel> _filterBlogs(List<BlogModel> source) {
    final query = _searchController.text.trim().toLowerCase();

    return source.where((blog) {
      final matchesQuery = query.isEmpty ||
          blog.title.toLowerCase().contains(query) ||
          blog.excerpt.toLowerCase().contains(query) ||
          blog.author.toLowerCase().contains(query) ||
          blog.category.toLowerCase().contains(query);

      final matchesFilter = _selectedFilter == 'All Blogs' ||
          (_selectedFilter == 'Published' && blog.status == BlogStatus.published) ||
          (_selectedFilter == 'Drafts' && blog.status == BlogStatus.draft);

      return matchesQuery && matchesFilter;
    }).toList();
  }

  void _showAddBlogSheet() {
    HapticFeedback.lightImpact();
    AddEditBlogSheet.show(
      context,
      onSave: (newBlog) async {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saving blog...')));
        final success = await ref.read(blogsProvider.notifier).addBlog(newBlog);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Blog "${newBlog.title}" created!'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to create blog'),
                backgroundColor: Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      },
    );
  }

  void _showEditBlogSheet(BlogModel blog) {
    HapticFeedback.lightImpact();
    AddEditBlogSheet.show(
      context,
      blog: blog,
      onSave: (updatedBlog) async {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updating blog...')));
        final success = await ref.read(blogsProvider.notifier).updateBlog(updatedBlog);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Blog "${updatedBlog.title}" updated!'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to update blog'),
                backgroundColor: Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      },
    );
  }

  void _showDetailSheet(BlogModel blog) {
    HapticFeedback.lightImpact();
    BlogDetailSheet.show(
      context,
      blog: blog,
      onEdit: () => _showEditBlogSheet(blog),
      onToggleStatus: () async {
        final success = await ref.read(blogsProvider.notifier).toggleStatus(blog.id);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(blog.status != BlogStatus.published ? 'Blog published!' : 'Blog moved to drafts.'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to change status'),
                backgroundColor: Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      },
      onDelete: () async {
        final success = await ref.read(blogsProvider.notifier).deleteBlog(blog.id);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Deleted "${blog.title}"'),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Failed to delete blog'),
                backgroundColor: Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final blogs = ref.watch(blogsProvider);
    final filteredBlogs = _filterBlogs(blogs);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 24),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'BLOGS',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            ),
            Text(
              'Manage your blog posts',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              onPressed: _showAddBlogSheet,
              icon: const Icon(Icons.add_rounded, color: Color(0xFF2563EB)),
              tooltip: 'New Blog',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                decoration: const InputDecoration(
                                  hintText: 'Search blogs...',
                                  hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              InkWell(
                                onTap: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                child: const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Icon(Icons.clear_rounded, color: Color(0xFF94A3B8), size: 18),
                                ),
                              ),
                            Container(
                              width: 44,
                              decoration: const BoxDecoration(
                                color: Color(0xFF2563EB),
                                borderRadius: BorderRadius.horizontal(right: Radius.circular(7)),
                              ),
                              child: const Center(
                                child: Icon(Icons.search_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedFilter,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
                            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  _selectedFilter = newValue;
                                });
                              }
                            },
                            items: <String>['All Blogs', 'Published', 'Drafts']
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // List
          Expanded(
            child: filteredBlogs.isEmpty
                ? Center(
                    child: Container(
                      margin: const EdgeInsets.all(24),
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.article_outlined, size: 48, color: Color(0xFF94A3B8)),
                          const SizedBox(height: 16),
                          const Text(
                            'No blogs found',
                            style: TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredBlogs.length,
                    itemBuilder: (context, index) {
                      final blog = filteredBlogs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BlogCard(
                          blog: blog,
                          onTap: () => _showDetailSheet(blog),
                          onEdit: () => _showEditBlogSheet(blog),
                          onDelete: () async {
                            final success = await ref.read(blogsProvider.notifier).deleteBlog(blog.id);
                            if (context.mounted && !success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to delete blog'), backgroundColor: Color(0xFFEF4444)),
                              );
                            }
                          },
                          onToggleStatus: () async {
                            final success = await ref.read(blogsProvider.notifier).toggleStatus(blog.id);
                            if (context.mounted && !success) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to update status'), backgroundColor: Color(0xFFEF4444)),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
