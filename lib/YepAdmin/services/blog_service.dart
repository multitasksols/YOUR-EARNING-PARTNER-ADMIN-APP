import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../blogs/models/blog_model.dart';

class BlogService {
  static Future<List<BlogModel>> fetchBlogs() async {
    try {
      debugPrint('--- [BLOGS] Fetching blogs...');
      var response = await ApiService.get('/admin/blogs');
      
      if (response.statusCode != 200) {
        response = await ApiService.get('/blogs');
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> rawList = [];

        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map) {
          if (decoded['blogs'] is List) rawList = decoded['blogs'];
          else if (decoded['data'] is List) rawList = decoded['data'];
        }

        return rawList.whereType<Map<String, dynamic>>().map((e) => BlogModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('--- [BLOGS] Fetch error: $e');
      return [];
    }
  }

  static Future<BlogModel?> createBlog(BlogModel blog) async {
    try {
      debugPrint('--- [BLOGS] Creating blog...');
      var response = await ApiService.post('/admin/blogs', body: blog.toJson());
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final data = decoded['blog'] ?? decoded['data'] ?? decoded;
        if (data is Map<String, dynamic>) {
          return BlogModel.fromJson(data);
        }
        return blog; // fallback if backend doesn't return the full model
      }
      return null;
    } catch (e) {
      debugPrint('--- [BLOGS] Create error: $e');
      return null;
    }
  }

  static Future<bool> updateBlog(String id, BlogModel blog) async {
    try {
      debugPrint('--- [BLOGS] Updating blog $id...');
      var response = await ApiService.put('/admin/blogs/$id', body: blog.toJson());
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        response = await ApiService.patch('/admin/blogs/$id', body: blog.toJson());
      }
      
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('--- [BLOGS] Update error: $e');
      return false;
    }
  }

  static Future<bool> deleteBlog(String id) async {
    try {
      debugPrint('--- [BLOGS] Deleting blog $id...');
      var response = await ApiService.delete('/admin/blogs/$id');
      
      if (response.statusCode != 200 && response.statusCode != 204) {
        response = await ApiService.delete('/blogs/$id');
      }
      
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('--- [BLOGS] Delete error: $e');
      return false;
    }
  }
}
