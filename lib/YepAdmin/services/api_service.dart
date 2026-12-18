import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://api.yourearningpartner.com/api';
  static String? _cookie;
  static String? _token;

  static String? get token => _token ?? _extractToken(_cookie);
  static String? get cookie => _cookie;

  /// Helper to extract JWT token string from cookie or token field
  static String? _extractToken(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    // 1. Look for any JWT pattern (eyJ...) directly
    final jwtRegExp = RegExp(r'(eyJ[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+)');
    final jwtMatch = jwtRegExp.firstMatch(trimmed);
    if (jwtMatch != null) {
      return jwtMatch.group(1);
    }
    // 2. Look for token=... or jwt=... or accessToken=...
    final regExp = RegExp(r'(?:token|jwt|accessToken)=([^;]+)');
    final match = regExp.firstMatch(trimmed);
    if (match != null && match.groupCount >= 1) {
      return match.group(1)!.replaceAll('"', '').trim();
    }
    if (trimmed.startsWith('eyJ')) {
      return trimmed.replaceAll('"', '').trim();
    }
    return null;
  }

  /// Retrieves the stored cookie and token from SharedPreferences on app startup
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _cookie = prefs.getString('auth_cookie');
    _token = prefs.getString('auth_token');

    if (_token == null || _token!.isEmpty) {
      _token = _extractToken(_cookie);
      if (_token == null) {
        final jwtRegExp = RegExp(r'(eyJ[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+)');
        for (final key in prefs.getKeys()) {
          final val = prefs.get(key);
          if (val is String) {
            final match = jwtRegExp.firstMatch(val);
            if (match != null) {
              _token = match.group(1);
              break;
            }
          }
        }
      }
      if (_token != null && _token!.isNotEmpty) {
        await prefs.setString('auth_token', _token!);
        debugPrint('--- [AUTH] Extracted & saved active JWT token: ${_token!.substring(0, 15)}...');
      }
    }
  }

  /// Saves the cookie locally
  static Future<void> _saveCookie(String cookie) async {
    _cookie = cookie;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_cookie', cookie);
  }

  /// Saves the token locally
  static Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  /// Checks whether a JWT token string has expired based on its exp claim
  static bool isTokenExpired(String? token) {
    if (token == null || token.trim().isEmpty) return true;
    try {
      final parts = token.trim().split('.');
      if (parts.length != 3) return false;
      String normalized = base64Url.normalize(parts[1]);
      final payloadStr = utf8.decode(base64Url.decode(normalized));
      final map = jsonDecode(payloadStr);
      if (map is Map && map.containsKey('exp')) {
        final exp = map['exp'];
        final expSec = (exp is num) ? exp.toInt() : int.tryParse(exp.toString());
        if (expSec != null) {
          final expiry = DateTime.fromMillisecondsSinceEpoch(expSec * 1000);
          return DateTime.now().isAfter(expiry);
        }
      }
    } catch (_) {}
    return false;
  }

  /// Clears the cookie and token on logout
  static Future<void> clearCookie() async {
    _cookie = null;
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_cookie');
    await prefs.remove('auth_token');
    await prefs.remove('cached_admin_profile');
  }

  static Map<String, String> _buildHeaders({String? endpoint}) {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36 YepAdminApp/1.0',
    };

    final isPublicAuth = endpoint != null && (
      endpoint.contains('/auth/login') ||
      endpoint.contains('/auth/signup') ||
      endpoint.contains('/auth/forgot-password') ||
      endpoint.contains('/auth/verify-otp') ||
      endpoint.contains('/auth/resend-otp') ||
      endpoint.contains('/auth/verify-reset-otp') ||
      endpoint.contains('/auth/reset-password')
    );

    // On login or public auth endpoints, do not attach old expired tokens or cookies
    if (isPublicAuth) {
      return headers;
    }

    final activeToken = _token ?? _extractToken(_cookie);

    // 1. Send Authorization & token headers (per yep_flutter_docs line 823)
    if (activeToken != null && activeToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $activeToken';
      headers['x-access-token'] = activeToken;
      headers['token'] = activeToken;

      // Ensure Cookie always carries the fresh activeToken
      if (_cookie != null && _cookie!.isNotEmpty) {
        String updatedCookie = _cookie!;
        if (updatedCookie.contains('token=')) {
          updatedCookie = updatedCookie.replaceAll(RegExp(r'token=[^;]+'), 'token=$activeToken');
        } else {
          updatedCookie = 'token=$activeToken; $updatedCookie';
        }
        headers['Cookie'] = updatedCookie;
      } else {
        headers['Cookie'] = 'token=$activeToken';
      }
    } else if (_cookie != null && _cookie!.isNotEmpty) {
      headers['Cookie'] = _cookie!;
    }

    return headers;
  }

  static void _updateCookie(http.Response response) {
    // 1. Process set-cookie headers
    String? rawCookie = response.headers['set-cookie'];
    if (rawCookie != null) {
      int index = rawCookie.indexOf(';');
      String sessionCookie =
          (index == -1) ? rawCookie : rawCookie.substring(0, index);
      _saveCookie(sessionCookie);
      final extracted = _extractToken(rawCookie);
      if (extracted != null) {
        _saveToken(extracted);
      }
    }

    // 2. Scan response body and headers for any JWT token
    try {
      final jwtRegExp = RegExp(r'(eyJ[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+\.[a-zA-Z0-9_-]+)');
      final bodyMatch = jwtRegExp.firstMatch(response.body);
      if (bodyMatch != null) {
        _saveToken(bodyMatch.group(1)!);
      } else {
        final headerMatch = jwtRegExp.firstMatch(response.headers.toString());
        if (headerMatch != null) {
          _saveToken(headerMatch.group(1)!);
        }
      }
    } catch (_) {}
  }

  static Uri _resolveUri(String endpoint) {
    if (endpoint.startsWith('http')) return Uri.parse(endpoint);
    if (baseUrl.endsWith('/api') && endpoint.startsWith('/api/')) {
      final stripped = endpoint.substring(4);
      return Uri.parse('$baseUrl$stripped');
    }
    return Uri.parse('$baseUrl$endpoint');
  }

  static Future<http.Response> post(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = _resolveUri(endpoint);
    final response = await http.post(
      uri,
      headers: _buildHeaders(endpoint: endpoint),
      body: body != null ? jsonEncode(body) : null,
    );
    _updateCookie(response);
    return response;
  }

  static Future<http.Response> get(String endpoint) async {
    final uri = _resolveUri(endpoint);
    final response = await http.get(
      uri,
      headers: _buildHeaders(endpoint: endpoint),
    );
    _updateCookie(response);
    return response;
  }

  static Future<http.Response> put(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = _resolveUri(endpoint);
    final response = await http.put(
      uri,
      headers: _buildHeaders(endpoint: endpoint),
      body: body != null ? jsonEncode(body) : null,
    );
    _updateCookie(response);
    return response;
  }

  static Future<http.Response> patch(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = _resolveUri(endpoint);
    final response = await http.patch(
      uri,
      headers: _buildHeaders(endpoint: endpoint),
      body: body != null ? jsonEncode(body) : null,
    );
    _updateCookie(response);
    return response;
  }

  static Future<http.Response> delete(String endpoint, {Map<String, dynamic>? body}) async {
    final uri = _resolveUri(endpoint);
    final response = await http.delete(
      uri,
      headers: _buildHeaders(endpoint: endpoint),
      body: body != null ? jsonEncode(body) : null,
    );
    _updateCookie(response);
    return response;
  }
}

