import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/blogs/models/blog_model.dart';
import '../YepAdmin/services/blog_service.dart';

class BlogsNotifier extends StateNotifier<List<BlogModel>> {
  BlogsNotifier() : super([]) {
    fetchBlogs();
  }

  Future<void> fetchBlogs() async {
    final blogs = await BlogService.fetchBlogs();
    state = blogs;
  }

  Future<bool> addBlog(BlogModel blog) async {
    final created = await BlogService.createBlog(blog);
    if (created != null) {
      state = [created, ...state];
      return true;
    }
    return false;
  }

  Future<bool> updateBlog(BlogModel blog) async {
    final success = await BlogService.updateBlog(blog.id, blog);
    if (success) {
      state = [
        for (final item in state)
          if (item.id == blog.id) blog else item
      ];
      return true;
    }
    return false;
  }

  Future<bool> deleteBlog(String id) async {
    final success = await BlogService.deleteBlog(id);
    if (success) {
      state = state.where((blog) => blog.id != id).toList();
      return true;
    }
    return false;
  }

  Future<bool> toggleStatus(String id) async {
    final item = state.firstWhere((blog) => blog.id == id);
    final newStatus = item.status == BlogStatus.published ? BlogStatus.draft : BlogStatus.published;
    final updatedItem = item.copyWith(status: newStatus);

    final success = await BlogService.updateBlog(id, updatedItem);
    if (success) {
      state = [
        for (final blog in state)
          if (blog.id == id) updatedItem else blog
      ];
      return true;
    }
    return false;
  }

  Future<bool> toggleFeatured(String id) async {
    final item = state.firstWhere((blog) => blog.id == id);
    final updatedItem = item.copyWith(isFeatured: !item.isFeatured);

    final success = await BlogService.updateBlog(id, updatedItem);
    if (success) {
      state = [
        for (final blog in state)
          if (blog.id == id) updatedItem else blog
      ];
      return true;
    }
    return false;
  }
}

final blogsProvider = StateNotifierProvider<BlogsNotifier, List<BlogModel>>((ref) {
  return BlogsNotifier();
});

final totalBlogsCountProvider = Provider<int>((ref) {
  return ref.watch(blogsProvider).length;
});

final publishedBlogsCountProvider = Provider<int>((ref) {
  return ref.watch(blogsProvider).where((b) => b.status == BlogStatus.published).length;
});

final draftBlogsCountProvider = Provider<int>((ref) {
  return ref.watch(blogsProvider).where((b) => b.status == BlogStatus.draft).length;
});

final totalViewsCountProvider = Provider<int>((ref) {
  final list = ref.watch(blogsProvider);
  return list.fold(0, (sum, item) => sum + item.viewsCount);
});
