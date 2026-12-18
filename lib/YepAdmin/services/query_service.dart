import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../queries/models/user_query_model.dart';
import 'api_service.dart';

class QueryService {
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

  /// Fetches all contact queries from the backend server
  static Future<List<UserQueryModel>> fetchQueries() async {
    final endpoints = ['/queries', '/admin/queries'];
    for (final ep in endpoints) {
      try {
        debugPrint('--- [QUERIES] Fetching queries from $ep...');
        final response = await ApiService.get(ep).timeout(const Duration(seconds: 10));
        debugPrint('--- [QUERIES] $ep status: ${response.statusCode}');

        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          List<dynamic> list = [];
          if (decoded is List) {
            list = decoded;
          } else if (decoded is Map) {
            if (decoded['queries'] is List) {
              list = decoded['queries'];
            } else if (decoded['data'] is List) {
              list = decoded['data'];
            } else if (decoded['items'] is List) {
              list = decoded['items'];
            } else if (decoded['results'] is List) {
              list = decoded['results'];
            }
          }

          final List<UserQueryModel> queries = [];
          for (final item in list) {
            if (item is Map) {
              try {
                final itemMap = Map<String, dynamic>.from(item);
                queries.add(UserQueryModel.fromJson(itemMap));
              } catch (e) {
                debugPrint('--- [QUERIES] Error parsing query item: $e');
              }
            }
          }

          queries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          debugPrint('--- [QUERIES] Successfully loaded ${queries.length} queries from $ep');
          if (queries.isNotEmpty) {
            return queries;
          }
        }
      } catch (e) {
        debugPrint('--- [QUERIES] Exception on $ep: $e');
      }
    }
    return [];
  }

  /// Marks a query as resolved on the backend
  static Future<bool> resolveQuery(String queryId) async {
    final endpoints = [
      {'method': 'PUT', 'url': '/queries/$queryId/resolve'},
      {'method': 'PUT', 'url': '/queries/$queryId', 'body': {'status': 'Resolved'}},
      {'method': 'PATCH', 'url': '/queries/$queryId', 'body': {'status': 'Resolved'}},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url'] as String;
        final method = ep['method'] as String;
        final body = ep['body'] as Map<String, dynamic>?;
        debugPrint('--- [QUERIES] Resolving query via $method $url');
        final response = method == 'PUT'
            ? await ApiService.put(url, body: body)
            : await ApiService.patch(url, body: body);

        debugPrint('--- [QUERIES] Resolve response: ${response.statusCode} - ${response.body}');
        if (_isSuccessfulResponse(response)) return true;
      } catch (e) {
        debugPrint('--- [QUERIES] Error resolving query: $e');
      }
    }
    return false;
  }

  /// Submits an admin reply to a query on the backend
  static Future<bool> replyQuery(String queryId, String replyText) async {
    final endpoints = [
      {'method': 'PUT', 'url': '/queries/$queryId', 'body': {'reply': replyText, 'status': 'In Progress'}},
      {'method': 'PUT', 'url': '/queries/$queryId/reply', 'body': {'reply': replyText, 'message': replyText}},
      {'method': 'POST', 'url': '/queries/$queryId/reply', 'body': {'reply': replyText, 'message': replyText}},
      {'method': 'PATCH', 'url': '/queries/$queryId', 'body': {'reply': replyText}},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url'] as String;
        final method = ep['method'] as String;
        final body = ep['body'] as Map<String, dynamic>;
        debugPrint('--- [QUERIES] Replying via $method $url');
        final response = method == 'PUT'
            ? await ApiService.put(url, body: body)
            : method == 'POST'
                ? await ApiService.post(url, body: body)
                : await ApiService.patch(url, body: body);

        debugPrint('--- [QUERIES] Reply response: ${response.statusCode} - ${response.body}');
        if (_isSuccessfulResponse(response)) return true;
      } catch (e) {
        debugPrint('--- [QUERIES] Error replying to query: $e');
      }
    }
    return false;
  }

  /// Deletes a query from the backend
  static Future<bool> deleteQuery(String queryId) async {
    final endpoints = [
      '/queries/$queryId',
      '/admin/queries/$queryId',
    ];

    for (final ep in endpoints) {
      try {
        debugPrint('--- [QUERIES] Deleting query on $ep');
        final response = await ApiService.delete(ep);
        debugPrint('--- [QUERIES] Delete response: ${response.statusCode} - ${response.body}');
        if (_isSuccessfulResponse(response)) return true;
      } catch (e) {
        debugPrint('--- [QUERIES] Error deleting query: $e');
      }
    }
    return false;
  }
}
