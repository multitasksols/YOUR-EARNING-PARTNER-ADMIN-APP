import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  /// Login the user and return a UserModel if successful
  static Future<UserModel> login(String email, String password) async {
    try {
      // Clear any stale session or cookies before attempting fresh login
      await ApiService.clearCookie();
      debugPrint('--> Attempting login for: $email');
      final response = await ApiService.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      debugPrint('<-- Login response status: ${response.statusCode}');
      debugPrint('<-- Login response body: ${response.body}');
      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);
        final userJson = json['admin'] ?? json['user'] ?? json;
        debugPrint('--- Parsed User JSON: $userJson');
        final user = UserModel.fromJson(userJson);
        debugPrint('--- Successfully created UserModel! Roles: ${user.role}');
        
        // Ensure the user is an admin or store_owner with access
        if (!user.role.contains('admin') && 
            !user.role.contains('super_admin') &&
            !user.role.contains('manager') &&
            !user.role.contains('editor')) {
          await logout(); // Clear cookies just in case
          throw Exception('Access Denied. Admin privileges required.');
        }

        return user;
      } else {
        final message = _parseError(response.body, statusCode: response.statusCode);
        throw Exception(message);
      }
    } catch (e) {
      if (e.toString().contains('SocketException') || e.toString().contains('ClientException')) {
        throw Exception('Cannot connect to server. Please ensure the backend is running.');
      }
      rethrow;
    }
  }

  /// Fetch the current user profile using the stored cookie with multi-endpoint coverage and caching
  static Future<UserModel> fetchMe() async {
    final endpoints = [
      '/auth/me',
      '/users/me',
      '/admin/profile',
      '/auth/profile',
    ];

    // If the token is already expired according to JWT exp claim, force session expiry
    if (ApiService.isTokenExpired(ApiService.token)) {
      await logout();
      throw Exception('Session expired. Please log in again.');
    }

    bool was401 = false;
    for (final ep in endpoints) {
      try {
        final response = await ApiService.get(ep);
        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          final userJson = decoded is Map
              ? (decoded['user'] ?? decoded['admin'] ?? decoded['data'] ?? decoded)
              : null;
          if (userJson is Map<String, dynamic>) {
            final user = UserModel.fromJson(userJson);
            // Cache locally for instant loading on subsequent startups
            try {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('cached_admin_profile', jsonEncode(userJson));
            } catch (_) {}
            return user;
          }
        } else if (response.statusCode == 401 || response.statusCode == 403) {
          was401 = true;
        }
      } catch (e) {
        debugPrint('--- [AUTH] Error fetching profile from $ep: $e');
      }
    }

    // If server specifically rejected credentials with 401, session is dead
    if (was401) {
      await logout();
      throw Exception('Session expired. Please log in again.');
    }

    // If server is offline / unreachable, fallback to cached profile
    final cached = await getCachedProfile();
    if (cached != null) {
      return cached;
    }

    throw Exception('Failed to load profile. Session may have expired.');
  }

  /// Retrieve cached user profile from SharedPreferences
  static Future<UserModel?> getCachedProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedStr = prefs.getString('cached_admin_profile');
      if (cachedStr != null && cachedStr.isNotEmpty) {
        final decoded = jsonDecode(cachedStr);
        if (decoded is Map<String, dynamic>) {
          return UserModel.fromJson(decoded);
        }
      }
    } catch (_) {}
    return null;
  }

  /// Logout and clear cookies
  static Future<void> logout() async {
    try {
      await ApiService.post('/auth/logout');
    } catch (e) {
      // Ignore network errors on logout
    } finally {
      await ApiService.clearCookie();
    }
  }

  static String _parseError(String responseBody, {int? statusCode}) {
    final body = responseBody.trim();
    if (body.startsWith('<') || body.contains('<!DOCTYPE') || body.contains('<html')) {
      if (statusCode == 403 || body.contains('403 Forbidden')) {
        return 'Server firewall blocked access (HTTP 403 Forbidden). Ensure your IP is not rate-limited or blocked by ModSecurity.';
      }
      if (statusCode == 502 || statusCode == 503 || statusCode == 504) {
        return 'Backend server is currently unreachable or down ($statusCode).';
      }
      return 'Server returned an HTML error page (${statusCode ?? 'Error'}).';
    }
    try {
      final json = jsonDecode(responseBody);
      if (json is Map) {
        return json['message'] ?? json['error'] ?? 'Unknown error occurred.';
      }
      return 'Unknown error occurred.';
    } catch (e) {
      return 'Server error (${statusCode ?? 'unknown'}).';
    }
  }
}
