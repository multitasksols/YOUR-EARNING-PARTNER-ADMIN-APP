import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../user_stores/models/user_store_model.dart';

class StoreService {
  static bool _isSuccessfulResponse(dynamic response) {
    if (response == null) return false;
    final statusCode = response.statusCode as int;
    if (statusCode < 200 || statusCode >= 300) return false;
    final body = (response.body as String).trim();
    if (body.isEmpty) return true;
    if (body.startsWith('<') || body.contains('<!DOCTYPE') || body.contains('<html')) {
      return false;
    }
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        if (json['success'] == false) return false;
        if (json.containsKey('error') && json['error'] != null) return false;
      }
    } catch (_) {}
    return true;
  }

  static List<dynamic> _extractRecords(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is! Map) return const [];

    final map = decoded;
    const keys = ['stores', 'vendors', 'data', 'docs', 'items', 'results', 'records', 'users'];
    for (final key in keys) {
      final val = map[key];
      if (val is List) return val;
      if (val is Map) {
        for (final subKey in keys) {
          if (val[subKey] is List) return val[subKey];
        }
      }
    }
    return const [];
  }

  /// Fetches all stores from backend with multi-endpoint fallback
  static Future<List<UserStoreModel>> fetchStores() async {
    final endpoints = [
      '/stores?limit=200',
      '/stores',
      '/admin/stores?limit=200',
      '/admin/stores',
      '/users?role=store_owner&limit=200',
      '/users?role=store_owner',
      '/admin/vendors?limit=200',
      '/admin/vendors',
    ];

    for (final endpoint in endpoints) {
      try {
        debugPrint('--- [STORES] Fetching from $endpoint...');
        final response = await ApiService.get(endpoint);
        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          final rawList = _extractRecords(decoded);
          final parsed = rawList
              .whereType<Map>()
              .map((e) => UserStoreModel.fromJson(Map<String, dynamic>.from(e)))
              .toList();

          if (parsed.isNotEmpty || endpoint == endpoints.last) {
            debugPrint('--- [STORES] Loaded ${parsed.length} stores from $endpoint');
            return parsed;
          }
        }
      } catch (e) {
        debugPrint('--- [STORES] Error fetching $endpoint: $e');
      }
    }

    return [];
  }

  /// Create store on backend
  static Future<UserStoreModel?> createStore(UserStoreModel store) async {
    try {
      debugPrint('--- [STORES] Creating store ${store.storeName}...');
      var response = await ApiService.post('/stores', body: store.toJson());
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.post('/admin/stores', body: store.toJson());
      }

      if (_isSuccessfulResponse(response)) {
        final decoded = jsonDecode(response.body);
        final data = decoded['store'] ?? decoded['data'] ?? decoded;
        if (data is Map<String, dynamic>) {
          return UserStoreModel.fromJson(data);
        }
        return store;
      }
      debugPrint('--- [STORES] Create failed: HTTP ${response.statusCode} - ${response.body}');
      return null;
    } catch (e) {
      debugPrint('--- [STORES] Create error: $e');
      return null;
    }
  }

  /// Update store on backend
  static Future<bool> updateStore(String id, UserStoreModel store) async {
    try {
      debugPrint('--- [STORES] Updating store $id...');
      var response = await ApiService.put('/stores/$id', body: store.toJson());
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/stores/$id', body: store.toJson());
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/stores/$id', body: store.toJson());
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/admin/stores/$id', body: store.toJson());
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/vendors/$id', body: store.toJson());
      }

      final success = _isSuccessfulResponse(response);
      debugPrint('--- [STORES] Update store $id: $success (HTTP ${response.statusCode})');
      return success;
    } catch (e) {
      debugPrint('--- [STORES] Update error: $e');
      return false;
    }
  }

  /// Delete store on backend
  static Future<bool> deleteStore(String id) async {
    try {
      debugPrint('--- [STORES] Deleting store $id...');
      var response = await ApiService.delete('/stores/$id');
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.delete('/admin/stores/$id');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.delete('/admin/vendors/$id');
      }

      final success = _isSuccessfulResponse(response);
      debugPrint('--- [STORES] Delete store $id: $success (HTTP ${response.statusCode})');
      return success;
    } catch (e) {
      debugPrint('--- [STORES] Delete error: $e');
      return false;
    }
  }

  /// Toggle store status on backend (active <-> suspended)
  static Future<bool> toggleStoreStatus(String id, UserStoreStatus targetStatus) async {
    try {
      debugPrint('--- [STORES] Toggling status for $id to ${targetStatus.label}...');
      final isActive = targetStatus == UserStoreStatus.active;
      final statusStr = targetStatus == UserStoreStatus.active ? 'active' : 'suspended';

      final body = {
        'isActive': isActive,
        'status': statusStr,
        'accountStatus': statusStr,
      };

      var response = await ApiService.patch('/stores/$id/toggle');
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/stores/$id', body: body);
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/users/$id/account-status', body: {'accountStatus': statusStr});
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/users/$id/toggle-status');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/vendors/$id', body: body);
      }

      final success = _isSuccessfulResponse(response);
      debugPrint('--- [STORES] Toggle status for $id: $success (HTTP ${response.statusCode})');
      return success;
    } catch (e) {
      debugPrint('--- [STORES] Toggle status error: $e');
      return false;
    }
  }
}
