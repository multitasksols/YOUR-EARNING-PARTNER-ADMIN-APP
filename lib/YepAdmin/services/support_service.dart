import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../support/models/support_ticket_model.dart';
import 'api_service.dart';

class SupportService {
  static bool _isSuccessfulResponse(var response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('success') && decoded['success'] == false) {
            return false;
          }
          if (decoded.containsKey('status') && decoded['status'] == false) {
            return false;
          }
        }
      } catch (_) {}
      return true;
    }
    return false;
  }

  /// Fetches all support tickets and message threads dynamically from backend
  static Future<List<SupportTicketModel>> fetchTickets() async {
    final endpoints = [
      '/messages/admin/all',
      '/queries',
      '/messages',
      '/admin/messages',
      '/support/tickets',
      '/support',
      '/tickets',
      '/admin/tickets',
    ];

    final List<SupportTicketModel> allTickets = [];
    final Set<String> seenIds = {};

    for (final ep in endpoints) {
      try {
        debugPrint('--- [SUPPORT] Fetching tickets from $ep...');
        final response = await ApiService.get(ep);
        debugPrint('--- [SUPPORT] $ep status: ${response.statusCode}');

        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          List<dynamic> list = [];

          if (decoded is List) {
            list = decoded;
          } else if (decoded is Map<String, dynamic>) {
            if (decoded['threads'] is List) {
              list = decoded['threads'];
            } else if (decoded['messages'] is List) {
              list = decoded['messages'];
            } else if (decoded['queries'] is List) {
              list = decoded['queries'];
            } else if (decoded['tickets'] is List) {
              list = decoded['tickets'];
            } else if (decoded['data'] is List) {
              list = decoded['data'];
            } else if (decoded['items'] is List) {
              list = decoded['items'];
            }
          }

          for (final item in list) {
            if (item is Map<String, dynamic>) {
              final itemMap = Map<String, dynamic>.from(item);
              if (ep.contains('quer')) {
                itemMap['isQuery'] = true;
              }
              final parsed = SupportTicketModel.fromJson(itemMap);
              if (parsed.id.isNotEmpty && !seenIds.contains(parsed.id)) {
                seenIds.add(parsed.id);
                allTickets.add(parsed);
              }
            }
          }
        }
      } catch (e) {
        debugPrint('--- [SUPPORT] Exception fetching from $ep: $e');
      }

      // If we finished querying the two primary endpoints and found data, stop querying fallback endpoints
      if (ep == '/queries' && allTickets.isNotEmpty) {
        break;
      }
    }

    // Sort latest conversations first
    allTickets.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    debugPrint('--- [SUPPORT] Combined total ${allTickets.length} conversations loaded from backend');

    return allTickets;
  }

  /// Fetches single ticket / thread details including all messages from backend
  static Future<SupportTicketModel?> fetchTicketDetails(
    String ticketId, {
    bool isQuery = false,
  }) async {
    final endpoints = isQuery
        ? [
            '/queries/$ticketId',
            '/messages/$ticketId',
            '/admin/messages/$ticketId',
          ]
        : [
            '/messages/$ticketId',
            '/admin/messages/$ticketId',
            '/queries/$ticketId',
            '/support/tickets/$ticketId',
            '/tickets/$ticketId',
          ];

    for (final ep in endpoints) {
      try {
        debugPrint('--- [SUPPORT THREAD] Fetching ticket details from $ep...');
        final response = await ApiService.get(ep);
        final snippet = response.body.length > 200
            ? '${response.body.substring(0, 200)}...'
            : response.body;
        debugPrint('--- [SUPPORT THREAD] $ep status: ${response.statusCode}, body: $snippet');

        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          Map<String, dynamic>? data;

          if (decoded is Map<String, dynamic>) {
            if (decoded['thread'] is Map<String, dynamic>) {
              data = decoded['thread'] as Map<String, dynamic>;
            } else if (decoded['message'] is Map<String, dynamic>) {
              data = decoded['message'] as Map<String, dynamic>;
            } else if (decoded['query'] is Map<String, dynamic>) {
              data = decoded['query'] as Map<String, dynamic>;
            } else if (decoded['data'] is Map<String, dynamic>) {
              data = decoded['data'] as Map<String, dynamic>;
            } else if (decoded['ticket'] is Map<String, dynamic>) {
              data = decoded['ticket'] as Map<String, dynamic>;
            } else if (decoded.containsKey('messages') || decoded.containsKey('_id') || decoded.containsKey('id')) {
              data = decoded;
            }
          }

          if (data != null) {
            final dataMap = Map<String, dynamic>.from(data);
            if (isQuery || ep.contains('quer')) {
              dataMap['isQuery'] = true;
            }
            final ticket = SupportTicketModel.fromJson(dataMap);
            debugPrint('--- [SUPPORT THREAD] Successfully loaded ticket ${ticket.id} with ${ticket.messages.length} messages');
            return ticket;
          }
        }
      } catch (e) {
        debugPrint('--- [SUPPORT THREAD] Exception fetching from $ep: $e');
      }
    }
    return null;
  }

  /// Sends a reply to a support ticket / message thread on backend
  static Future<bool> sendReply({
    required String ticketId,
    required String text,
    bool isQuery = false,
  }) async {
    // If it's a contact query, try query endpoints first
    if (isQuery) {
      final queryEndpoints = [
        {'method': 'PUT', 'url': '/queries/$ticketId', 'body': {'reply': text, 'status': 'In Progress'}},
        {'method': 'PUT', 'url': '/queries/$ticketId/reply', 'body': {'reply': text, 'message': text}},
        {'method': 'POST', 'url': '/queries/$ticketId/reply', 'body': {'reply': text, 'message': text}},
        {'method': 'PUT', 'url': '/queries/$ticketId', 'body': {'reply': text}},
      ];

      for (final ep in queryEndpoints) {
        try {
          final url = ep['url'] as String;
          final method = ep['method'] as String;
          final body = ep['body'] as Map<String, dynamic>;
          debugPrint('--- [SUPPORT REPLY] Sending query reply via $method $url: $body');

          final response = method == 'PUT'
              ? await ApiService.put(url, body: body)
              : await ApiService.post(url, body: body);

          debugPrint('--- [SUPPORT REPLY] Response from $url: ${response.statusCode} - ${response.body}');
          if (_isSuccessfulResponse(response)) {
            debugPrint('--- [SUPPORT REPLY] SUCCESS on $url!');
            return true;
          }
        } catch (e) {
          debugPrint('--- [SUPPORT REPLY] Exception on ${ep['url']}: $e');
        }
      }
    }

    // Message thread endpoints (standard /messages/:id/reply)
    final msgEndpoints = [
      {'method': 'POST', 'url': '/messages/$ticketId/reply'},
      {'method': 'POST', 'url': '/admin/messages/$ticketId/reply'},
      {'method': 'POST', 'url': '/messages/$ticketId'},
      {'method': 'PUT', 'url': '/queries/$ticketId'},
      {'method': 'PUT', 'url': '/queries/$ticketId/reply'},
      {'method': 'POST', 'url': '/support/tickets/$ticketId/reply'},
      {'method': 'POST', 'url': '/tickets/$ticketId/reply'},
    ];

    // Different payloads in case backend controller strictly validates keys
    final payloads = [
      {'message': text, 'sender': 'admin'},
      {'text': text, 'sender': 'admin'},
      {'reply': text, 'sender': 'admin'},
      {
        'message': text,
        'text': text,
        'reply': text,
        'content': text,
        'sender': 'admin',
        'senderType': 'admin',
        'isAdmin': true,
      },
    ];

    for (final ep in msgEndpoints) {
      final url = ep['url'] as String;
      final method = ep['method'] as String;

      for (final payload in payloads) {
        try {
          debugPrint('--- [SUPPORT REPLY] Trying $method $url with payload: $payload');
          final response = method == 'POST'
              ? await ApiService.post(url, body: payload)
              : await ApiService.put(url, body: payload);

          debugPrint('--- [SUPPORT REPLY] Response from $url: ${response.statusCode} - ${response.body}');

          if (_isSuccessfulResponse(response)) {
            debugPrint('--- [SUPPORT REPLY] SUCCESS on $url!');
            return true;
          }

          // If endpoint is not found (404), don't try other payloads on this same wrong endpoint
          if (response.statusCode == 404) {
            break;
          }
        } catch (e) {
          debugPrint('--- [SUPPORT REPLY] Exception on $url: $e');
          break;
        }
      }
    }

    debugPrint('--- [SUPPORT REPLY] All reply endpoints failed for ticket $ticketId');
    return false;
  }

  /// Updates ticket status on backend (e.g. open, inProgress, resolved, closed)
  static Future<bool> updateTicketStatus({
    required String ticketId,
    required TicketStatus status,
    bool isQuery = false,
  }) async {
    final payload = {
      'status': status.name,
      'ticketStatus': status.name,
    };

    final endpoints = [
      if (status == TicketStatus.resolved && isQuery)
        {'method': 'PUT', 'url': '/queries/$ticketId/resolve'},
      if (isQuery) ...[
        {'method': 'PUT', 'url': '/queries/$ticketId'},
        {'method': 'PATCH', 'url': '/queries/$ticketId'},
      ],
      if (status == TicketStatus.resolved)
        {'method': 'PUT', 'url': '/queries/$ticketId/resolve'},
      {'method': 'PATCH', 'url': '/messages/$ticketId/status'},
      {'method': 'PUT', 'url': '/messages/$ticketId/status'},
      {'method': 'PATCH', 'url': '/queries/$ticketId'},
      {'method': 'PUT', 'url': '/queries/$ticketId'},
      {'method': 'PATCH', 'url': '/support/tickets/$ticketId/status'},
      {'method': 'PUT', 'url': '/tickets/$ticketId/status'},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url']!;
        debugPrint('--- [SUPPORT] Updating status to ${status.name} on $url...');
        final response = ep['method'] == 'PATCH'
            ? await ApiService.patch(url, body: payload)
            : await ApiService.put(url, body: payload);

        debugPrint('--- [SUPPORT] Status update on $url response: ${response.statusCode}');
        if (_isSuccessfulResponse(response)) {
          debugPrint('--- [SUPPORT] Ticket status updated on $url');
          return true;
        }
      } catch (e) {
        debugPrint('--- [SUPPORT] Error updating status on ${ep['url']}: $e');
      }
    }

    return true;
  }

  /// Marks a ticket as read on backend
  static Future<bool> markAsRead(String ticketId) async {
    final endpoints = [
      {'method': 'PATCH', 'url': '/messages/$ticketId/read'},
      {'method': 'PUT', 'url': '/messages/$ticketId/read'},
      {'method': 'POST', 'url': '/messages/$ticketId/read'},
      {'method': 'PATCH', 'url': '/admin/messages/$ticketId/read'},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url']!;
        debugPrint('--- [SUPPORT] Marking ticket read on $url...');
        final response = ep['method'] == 'PATCH'
            ? await ApiService.patch(url, body: {'isRead': true})
            : ep['method'] == 'PUT'
                ? await ApiService.put(url, body: {'isRead': true})
                : await ApiService.post(url, body: {'isRead': true});

        if (_isSuccessfulResponse(response)) {
          debugPrint('--- [SUPPORT] Marked read on $url');
          return true;
        }
      } catch (e) {
        debugPrint('--- [SUPPORT] Exception marking read on ${ep['url']}: $e');
      }
    }

    return true;
  }
}
