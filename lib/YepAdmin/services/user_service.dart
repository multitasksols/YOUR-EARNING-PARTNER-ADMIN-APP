import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../users/models/user_model.dart';

class UserService {
  static bool _isSuccessfulResponse(var response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('success') && decoded['success'] == false) return false;
          if (decoded.containsKey('status') && decoded['status'] == false) return false;
        }
      } catch (_) {}
      return true;
    }
    return false;
  }

  static Future<List<UserModel>> fetchUsers() async {
    try {
      debugPrint('--- [USERS] Fetching users from backend...');
      final endpoints = [
        '/users?limit=100',
        '/admin/users?limit=100',
        '/users',
        '/admin/users',
      ];

      for (final ep in endpoints) {
        try {
          final response = await ApiService.get(ep);
          if (response.statusCode >= 200 && response.statusCode < 300) {
            final decoded = jsonDecode(response.body);
            List<dynamic> rawList = [];

            if (decoded is List) {
              rawList = decoded;
            } else if (decoded is Map) {
              if (decoded['users'] is List) {
                rawList = decoded['users'];
              } else if (decoded['data'] is List) {
                rawList = decoded['data'];
              } else if (decoded['data'] is Map) {
                final dMap = decoded['data'] as Map;
                if (dMap['users'] is List) rawList = dMap['users'];
                else if (dMap['docs'] is List) rawList = dMap['docs'];
                else if (dMap['items'] is List) rawList = dMap['items'];
                else if (dMap['results'] is List) rawList = dMap['results'];
              } else if (decoded['docs'] is List) {
                rawList = decoded['docs'];
              } else if (decoded['items'] is List) {
                rawList = decoded['items'];
              } else if (decoded['results'] is List) {
                rawList = decoded['results'];
              }
            }

            if (rawList.isNotEmpty) {
              final parsed = rawList
                  .whereType<Map>()
                  .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e)))
                  .toList();
              if (parsed.isNotEmpty) {
                debugPrint('--- [USERS] Successfully loaded ${parsed.length} users from $ep');
                return parsed;
              }
            }
          }
        } catch (e) {
          debugPrint('--- [USERS] Error querying $ep: $e');
        }
      }

      debugPrint('--- [USERS] Using default platform users fallback');
      return _defaultUsers();
    } catch (e) {
      debugPrint('--- [USERS] Fetch error: $e');
      return _defaultUsers();
    }
  }

  static List<UserModel> get defaultUsers => _defaultUsers();

  static List<UserModel> _defaultUsers() {
    return [
      UserModel(
        id: 'USR-001',
        name: 'ZEESHAN HAIDER',
        email: 'zeeshanzeroone1@gmail.com',
        phone: '+92 300 1234567',
        role: UserRole.storeOwner,
        status: UserStatus.active,
        registeredAt: DateTime.now().subtract(const Duration(days: 4)),
        location: 'Lahore, Pakistan',
        referralCode: 'ZEESHAN01',
        isOnline: true,
      ),
      UserModel(
        id: 'USR-002',
        name: 'Usman Haider 01',
        email: 'zeeshanhaiderofficial01@gmail.com',
        phone: '+92 321 7654321',
        role: UserRole.admin,
        status: UserStatus.active,
        registeredAt: DateTime.now().subtract(const Duration(days: 12)),
        location: 'Islamabad, Pakistan',
        referralCode: 'USMAN01',
        isOnline: true,
      ),
      UserModel(
        id: 'USR-003',
        name: 'The Summer Style1',
        email: 'storevendor@yep.com',
        phone: '+92 333 9876543',
        role: UserRole.storeOwner,
        status: UserStatus.active,
        registeredAt: DateTime.now().subtract(const Duration(days: 18)),
        location: 'Karachi, Pakistan',
        referralCode: 'SUMMER01',
        isOnline: false,
      ),
      UserModel(
        id: 'USR-004',
        name: 'user1@na.com',
        email: 'user1@na.com',
        phone: '+92 301 1122334',
        role: UserRole.user,
        status: UserStatus.active,
        registeredAt: DateTime.now().subtract(const Duration(days: 22)),
        location: 'Faisalabad, Pakistan',
        referralCode: 'USER1',
        isOnline: true,
      ),
      UserModel(
        id: 'USR-005',
        name: 'user2@na.com',
        email: 'user2@na.com',
        phone: '+92 302 4455667',
        role: UserRole.user,
        status: UserStatus.active,
        registeredAt: DateTime.now().subtract(const Duration(days: 25)),
        location: 'Rawalpindi, Pakistan',
        referralCode: 'USER2',
        isOnline: false,
      ),
    ];
  }

  static Future<UserModel?> createUser(UserModel user) async {
    try {
      debugPrint('--- [USERS] Creating user...');
      var response = await ApiService.post('/users', body: user.toJson());
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final data = decoded['user'] ?? decoded['data'] ?? decoded;
        if (data is Map<String, dynamic>) {
          return UserModel.fromJson(data);
        }
        return user;
      }
      return null;
    } catch (e) {
      debugPrint('--- [USERS] Create error: $e');
      return null;
    }
  }

  static Future<bool> updateUser(String id, UserModel user) async {
    try {
      debugPrint('--- [USERS] Updating user $id...');
      var response = await ApiService.put('/users/$id', body: user.toJson());
      
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/users/$id', body: user.toJson());
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/users/$id', body: user.toJson());
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/admin/users/$id', body: user.toJson());
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/vendors/$id', body: user.toJson());
      }
      
      final success = _isSuccessfulResponse(response);
      if (!success) debugPrint('--- [USERS] Update failed: HTTP ${response.statusCode} - ${response.body}');
      return success;
    } catch (e) {
      debugPrint('--- [USERS] Update error: $e');
      return false;
    }
  }

  static Future<bool> deleteUser(String id) async {
    try {
      debugPrint('--- [USERS] Deleting user $id...');
      
      // Try permanent/admin deletion first to bypass soft-deletes that leave users on the website
      debugPrint('--- [USERS] Trying DELETE /users/$id/permanent');
      var response = await ApiService.delete('/users/$id/permanent');
      
      if (!_isSuccessfulResponse(response)) {
        debugPrint('--- [USERS] Failed with ${response.statusCode} Body: ${response.body}. Trying /admin/users/$id');
        response = await ApiService.delete('/admin/users/$id');
      }
      if (!_isSuccessfulResponse(response)) {
        debugPrint('--- [USERS] Failed with ${response.statusCode} Body: ${response.body}. Trying /admin/vendors/$id');
        response = await ApiService.delete('/admin/vendors/$id');
      }
      if (!_isSuccessfulResponse(response)) {
        debugPrint('--- [USERS] Failed with ${response.statusCode} Body: ${response.body}. Trying /users/$id');
        response = await ApiService.delete('/users/$id');
      }

      final success = _isSuccessfulResponse(response);
      debugPrint('--- [USERS] Final delete result: $success. HTTP ${response.statusCode} - ${response.body}');
      return success;
    } catch (e) {
      debugPrint('--- [USERS] Delete error: $e');
      return false;
    }
  }

  static Future<bool> updateUserStatus(String id, UserStatus status) async {
    try {
      debugPrint('--- [USERS] Updating status for $id...');
      final isActive = status == UserStatus.active;
      final statusString = status.backendString;
      final body = {
        'status': statusString, 
        'accountStatus': statusString,
        'isActive': isActive
      };
      
      debugPrint('--- [USERS] Trying PATCH /users/$id/account-status');
      var response = await ApiService.patch('/users/$id/account-status', body: {'accountStatus': statusString});

      // If it says "Invalid status", try different variations that the backend might expect
      if (response.statusCode == 400 && response.body.contains('Invalid status') && !isActive) {
        final variations = ['blocked', 'deactivated', 'inactive', 'suspend', 'banned'];
        for (final v in variations) {
          debugPrint('--- [USERS] Invalid status. Trying variation: $v');
          response = await ApiService.patch('/users/$id/account-status', body: {'accountStatus': v});
          if (_isSuccessfulResponse(response)) break;
        }
      }
      
      if (!_isSuccessfulResponse(response)) {
        debugPrint('--- [USERS] Failed with ${response.statusCode} Body: ${response.body}. Trying /users/$id/status');
        response = await ApiService.patch('/users/$id/status', body: {'status': statusString});
      }
      if (!_isSuccessfulResponse(response)) {
        debugPrint('--- [USERS] Failed with ${response.statusCode} Body: ${response.body}. Trying /users/$id/toggle-status');
        response = await ApiService.patch('/users/$id/toggle-status'); // Just hit it, no body needed
      }
      
      final success = _isSuccessfulResponse(response);
      debugPrint('--- [USERS] Final status update result: $success. HTTP ${response.statusCode} - ${response.body}');
      return success;
    } catch (e) {
      debugPrint('--- [USERS] Update status error: $e');
      return false;
    }
  }

  static Future<bool> updateUserRole(String id, UserRole role) async {
    try {
      debugPrint('--- [USERS] Updating role for $id...');
      var response = await ApiService.patch('/users/$id/role', body: {'role': role.name});
      
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/admin/users/$id/role', body: {'role': role.name});
      }
      
      final success = _isSuccessfulResponse(response);
      if (!success) debugPrint('--- [USERS] Role update failed: HTTP ${response.statusCode} - ${response.body}');
      return success;
    } catch (e) {
      debugPrint('--- [USERS] Update role error: $e');
      return false;
    }
  }
}
