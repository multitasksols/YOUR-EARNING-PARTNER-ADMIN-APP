import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../categories/models/category_model.dart';
import '../category_approvals/models/category_approval_model.dart';

class CategoryService {
  static Future<List<CategoryModel>> fetchCategories() async {
    try {
      debugPrint('--- [CATEGORIES] Fetching from backend...');

      var response = await ApiService.get('/admin/categories?limit=1000');
      if (response.statusCode != 200) {
        response = await ApiService.get('/categories?limit=1000');
      }
      if (response.statusCode != 200) {
        response = await ApiService.get('/admin/categories?level=3&limit=1000');
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        debugPrint('--- [CATEGORIES] Raw response: ${response.body.substring(0, response.body.length > 2000 ? 2000 : response.body.length)}');
        List<dynamic> rawList = [];

        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map) {
          if (decoded['categories'] is List) {
            rawList = decoded['categories'];
          } else if (decoded['data'] is List) {
            rawList = decoded['data'];
          } else if (decoded['items'] is List) {
            rawList = decoded['items'];
          } else if (decoded['docs'] is List) {
            rawList = decoded['docs'];
          } else if (decoded['data'] is Map && decoded['data']['categories'] is List) {
            rawList = decoded['data']['categories'];
          }
        }

        debugPrint('--- [CATEGORIES] Parsed ${rawList.length} items from response');

        if (rawList.isNotEmpty) {
          debugPrint('--- [CATEGORIES] First item keys: ${rawList.first.keys.toList()}');
          debugPrint('--- [CATEGORIES] First item: ${rawList.first}');
        }

        final flat = rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => CategoryModel.fromJson(e))
            .toList();

        if (flat.isNotEmpty) {
          debugPrint('--- [CATEGORIES] After parse: ${flat.length} items');
          debugPrint('--- [CATEGORIES] Sample: id=${flat[0].id}, parentId=${flat[0].parentId}, level=${flat[0].level}, name=${flat[0].name}');
          for (final c in flat) {
            if (c.parentId != null) {
              debugPrint('--- [CATEGORIES] CHILD FOUND: id=${c.id}, parent=${c.parentId}, name=${c.name}');
              break;
            }
          }
        }

        final tree = CategoryModel.buildTree(flat);
        debugPrint('--- [CATEGORIES] Loaded ${tree.length} top-level categories (${flat.length} total)');
        return tree;
      } else {
        debugPrint('--- [CATEGORIES] Failed: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('--- [CATEGORIES] Error: $e');
      return [];
    }
  }

  static Future<bool> createCategory({
    required String name,
    String? parentId,
    String domain = 'All Domains',
    IconData icon = Icons.folder_outlined,
    Color iconColor = const Color(0xFF3B82F6),
    String? imageBase64,
  }) async {
    try {
      final body = {
        'name': name,
        'parentId': parentId,
        'domain': domain,
        'icon': icon.toString().replaceAll('Icons.', ''),
        'iconColor': '#${iconColor.value.toRadixString(16).padLeft(8, "0")}',
      };

      if (imageBase64 != null) {
        String rawBase64 = imageBase64;
        if (rawBase64.contains(',')) {
          rawBase64 = rawBase64.split(',').last;
        }
        body['image'] = rawBase64;
      }

      var response = await ApiService.post('/admin/categories', body: body);
      if (response.statusCode >= 200 && response.statusCode < 300) return true;
      response = await ApiService.post('/categories', body: body);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('--- [CATEGORIES] Error creating: $e');
      return false;
    }
  }

  static Future<bool> updateCategory(String id, {required String name, String? domain, String? parentId, String? imageBase64}) async {
    try {
      final body = <String, dynamic>{
        'name': name,
      };
      if (domain != null) body['domain'] = domain;
      if (parentId != null) body['parentId'] = parentId;
      
      if (imageBase64 != null) {
        // Many backends (like Node.js with Sharp or Cloudinary) crash if the base64 string
        // includes the 'data:image/png;base64,' prefix. We must strip it.
        String rawBase64 = imageBase64;
        if (rawBase64.contains(',')) {
          rawBase64 = rawBase64.split(',').last;
        }
        body['image'] = rawBase64;
      }
      
      debugPrint('--- [CATEGORIES] Attempting to update category $id...');
      debugPrint('--- [CATEGORIES] Request Payload Keys: ${body.keys.toList()}');
      
      var response = await ApiService.put('/admin/categories/$id', body: body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('--- [CATEGORIES] Successfully updated via PUT /admin/categories/$id (Status: ${response.statusCode})');
        return true;
      }
      
      response = await ApiService.patch('/admin/categories/$id', body: body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('--- [CATEGORIES] Successfully updated via PATCH /admin/categories/$id (Status: ${response.statusCode})');
        return true;
      }
      
      response = await ApiService.put('/categories/$id', body: body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint('--- [CATEGORIES] Successfully updated via PUT /categories/$id (Status: ${response.statusCode})');
        return true;
      }
      
      debugPrint('--- [CATEGORIES] UPDATE FAILED! Final API Response: ${response.statusCode} - ${response.body}');
      return false;
    } catch (e) {
      debugPrint('--- [CATEGORIES] Error updating: $e');
      return false;
    }
  }

  static Future<bool> deleteCategory(String id) async {
    try {
      var response = await ApiService.delete('/admin/categories/$id');
      if (response.statusCode >= 200 && response.statusCode < 300) return true;
      response = await ApiService.delete('/categories/$id');
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('--- [CATEGORIES] Error deleting: $e');
      return false;
    }
  }

  // ==========================================
  // Category Approvals (Dynamic Integration)
  // ==========================================

  static Future<List<CategoryApprovalModel>> fetchPendingCategoryApprovals() async {
    try {
      debugPrint('--- [CATEGORY APPROVALS] Fetching pending requests...');
      var response = await ApiService.get('/admin/category-approvals?status=pending');
      
      // Fallback endpoint if specific approvals endpoint doesn't exist yet
      if (response.statusCode != 200) {
        response = await ApiService.get('/admin/categories?status=pending');
      }

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> rawList = [];
        
        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map) {
          if (decoded['approvals'] is List) rawList = decoded['approvals'];
          else if (decoded['data'] is List) rawList = decoded['data'];
          else if (decoded['categories'] is List) rawList = decoded['categories'];
        }

        return rawList.whereType<Map<String, dynamic>>().map((e) {
          // Map backend generic category/approval format to the Approval Model
          return CategoryApprovalModel(
            id: e['_id']?.toString() ?? e['id']?.toString() ?? '',
            vendorName: e['vendorName']?.toString() ?? e['user']?['name']?.toString() ?? 'Unknown Vendor',
            vendorRole: e['vendorRole']?.toString() ?? 'SELLER',
            requestedCategoryName: e['name']?.toString() ?? e['requestedCategoryName']?.toString() ?? 'Unknown',
            proposedParentName: e['parentName']?.toString() ?? e['proposedParentName']?.toString() ?? 'Root Level',
            proposedDomain: e['domain']?.toString() ?? 'General',
            reason: e['reason']?.toString() ?? e['description']?.toString() ?? 'No reason provided by vendor.',
            submittedDate: e['createdAt'] != null ? DateTime.tryParse(e['createdAt']) ?? DateTime.now() : DateTime.now(),
            status: CategoryApprovalStatus.pending,
            icon: Icons.new_releases_outlined,
            iconColor: const Color(0xFF3B82F6),
          );
        }).toList();
      }
      return [];
    } catch (e) {
      debugPrint('--- [CATEGORY APPROVALS] Fetch error: $e');
      return [];
    }
  }

  static Future<bool> approveCategoryRequest(String id) async {
    try {
      debugPrint('--- [CATEGORY APPROVALS] Approving request $id...');
      var response = await ApiService.post('/admin/category-approvals/$id/approve');
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        // Fallback: update status directly on categories endpoint
        response = await ApiService.patch('/admin/categories/$id', body: {'status': 'approved'});
      }
      
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('--- [CATEGORY APPROVALS] Approve error: $e');
      return false;
    }
  }

  static Future<bool> rejectCategoryRequest(String id, String reason) async {
    try {
      debugPrint('--- [CATEGORY APPROVALS] Rejecting request $id...');
      var response = await ApiService.post('/admin/category-approvals/$id/reject', body: {'reason': reason});
      
      if (response.statusCode != 200 && response.statusCode != 201) {
        // Fallback: update status directly on categories endpoint
        response = await ApiService.patch('/admin/categories/$id', body: {'status': 'rejected', 'reason': reason});
      }
      
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('--- [CATEGORY APPROVALS] Reject error: $e');
      return false;
    }
  }
}
