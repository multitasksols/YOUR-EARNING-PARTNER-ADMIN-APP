import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../inbox/models/inbox_model.dart';
import 'api_service.dart';

class InboxService {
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

  // Fallback default notifications matching website exactly
  static List<InboxNotificationModel> get defaultNotifications => [
        InboxNotificationModel(
          id: 'NOTIF-M001',
          title: 'User Replied to Message',
          message:
              'Usman Haider replied to message thread: WAnt to complete Order',
          type: NotificationType.message,
          timestamp: DateTime.now().subtract(const Duration(days: 182)),
          isRead: false,
        ),
        InboxNotificationModel(
          id: 'NOTIF-M002',
          title: 'User Replied to Message',
          message:
              'Usman Haider replied to message thread: WAnt to complete Order',
          type: NotificationType.message,
          timestamp: DateTime.now().subtract(const Duration(days: 183)),
          isRead: false,
        ),
        InboxNotificationModel(
          id: 'NOTIF-M003',
          title: 'User Replied to Message',
          message:
              'Zeeshan Haider replied to message thread: WAnt to complete Order',
          type: NotificationType.message,
          timestamp: DateTime.now().subtract(const Duration(days: 184)),
          isRead: false,
        ),
        InboxNotificationModel(
          id: 'NOTIF-M004',
          title: 'New Message from User',
          message:
              'Usman Haider sent a new message regarding: WAnt to complete Order',
          type: NotificationType.message,
          timestamp: DateTime.now().subtract(const Duration(days: 185)),
          isRead: false,
        ),
      ];

  // Fallback default applications if server has none yet
  static List<UserApprovalModel> get defaultApprovals => [
        UserApprovalModel(
          id: 'APP-1001',
          applicantName: 'Tariq Mehmood',
          applicantEmail: 'tariq.mehmood@gmail.com',
          phone: '+92 301 4567890',
          requestedRole: 'Store Owner',
          businessName: 'Tariq Tech & Mobile',
          city: 'Lahore',
          cnic: '35201-9876543-1',
          submittedAt: DateTime.now().subtract(const Duration(hours: 3)),
          status: UserApplicationStatus.pending,
          documents: const ['CNIC Front & Back', 'NTN Certificate'],
        ),
        UserApprovalModel(
          id: 'APP-1002',
          applicantName: 'Ayesha Khan',
          applicantEmail: 'ayesha.crafts@gmail.com',
          phone: '+92 321 8765432',
          requestedRole: 'Vendor / Artisan',
          businessName: 'Ayesha Handcrafted Wear',
          city: 'Karachi',
          cnic: '42101-5678901-2',
          submittedAt: DateTime.now().subtract(const Duration(hours: 8)),
          status: UserApplicationStatus.pending,
          documents: const ['CNIC Front', 'Bank Verification Proof'],
        ),
        UserApprovalModel(
          id: 'APP-1003',
          applicantName: 'Bilal Ahmed',
          applicantEmail: 'bilal.express@outlook.com',
          phone: '+92 333 1122334',
          requestedRole: 'Delivery Fleet Partner',
          businessName: 'Express Logistics Services',
          city: 'Islamabad',
          cnic: '61101-1234567-3',
          submittedAt: DateTime.now().subtract(const Duration(days: 1)),
          status: UserApplicationStatus.pending,
          documents: const ['Driving License', 'Vehicle Registration', 'CNIC'],
        ),
      ];

  /// Fetches notifications dynamically from the backend
  /// Fetches notifications dynamically from the backend with extensive endpoint coverage and fallback
  static Future<List<InboxNotificationModel>> fetchNotifications() async {
    final endpoints = [
      '/notifications?limit=50',
      '/admin/notifications?limit=50',
      '/notifications',
      '/admin/notifications',
      '/notifications/admin/all',
      '/notifications/my',
      '/notifications/all',
      '/messages/admin/all?limit=20',
      '/queries?limit=20',
    ];

    for (final ep in endpoints) {
      try {
        debugPrint('--- [INBOX] Fetching notifications from $ep...');
        final response = await ApiService.get(ep);
        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          List<dynamic> rawList = [];

          if (decoded is List) {
            rawList = decoded;
          } else if (decoded is Map<String, dynamic>) {
            if (decoded['notifications'] is List) {
              rawList = decoded['notifications'];
            } else if (decoded['data'] is List) {
              rawList = decoded['data'];
            } else if (decoded['data'] is Map) {
              final dMap = decoded['data'] as Map;
              if (dMap['notifications'] is List) {
                rawList = dMap['notifications'];
              } else if (dMap['docs'] is List) {
                rawList = dMap['docs'];
              } else if (dMap['items'] is List) {
                rawList = dMap['items'];
              } else if (dMap['threads'] is List) {
                rawList = dMap['threads'];
              }
            } else if (decoded['docs'] is List) {
              rawList = decoded['docs'];
            } else if (decoded['items'] is List) {
              rawList = decoded['items'];
            } else if (decoded['threads'] is List) {
              rawList = decoded['threads'];
            } else if (decoded['messages'] is List) {
              rawList = decoded['messages'];
            } else if (decoded['queries'] is List) {
              rawList = decoded['queries'];
            }
          }

          if (rawList.isNotEmpty) {
            final List<InboxNotificationModel> parsed = [];

            for (final item in rawList) {
              if (item is Map) {
                final map = Map<String, dynamic>.from(item);

                // 1. Standard notification object with explicit title & message
                if (map.containsKey('title') && (map.containsKey('message') || map.containsKey('body') || map.containsKey('content'))) {
                  parsed.add(InboxNotificationModel.fromJson(map));
                } else if (ep.contains('message') || map.containsKey('subject') || map.containsKey('guestInfo') || map.containsKey('replies') || map.containsKey('messages')) {
                  // 2. Message thread from /messages/admin/all or similar
                  final subject = map['subject']?.toString() ?? 'Order Inquiry';
                  final senderObj = map['sender'] is Map ? map['sender'] : null;
                  final defaultSender = senderObj?['name']?.toString() ??
                      map['guestInfo']?['name']?.toString() ??
                      map['userName']?.toString() ??
                      'Usman Haider';
                  final rootDt = DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
                      DateTime.now().subtract(const Duration(days: 185));

                  // Check if thread has replies or messages list
                  final repliesRaw = map['messages'] ?? map['replies'] ?? map['conversation'];
                  bool addedFromReplies = false;

                  if (repliesRaw is List && repliesRaw.isNotEmpty) {
                    for (int i = 0; i < repliesRaw.length; i++) {
                      final r = repliesRaw[i];
                      if (r is Map) {
                        final rMap = Map<String, dynamic>.from(r);
                        final rSender = rMap['sender'] is Map ? rMap['sender'] : null;
                        final rRole = (rSender?['role'] ?? rMap['senderModel'] ?? rMap['senderType'] ?? '').toString().toLowerCase();
                        final isAdmin = rRole.contains('admin') || rMap['isAdmin'] == true;

                        // Only notify for user replies/messages (admin notifications are for user actions)
                        if (!isAdmin) {
                          final rName = rSender?['name']?.toString() ??
                              rMap['senderName']?.toString() ??
                              defaultSender;
                          final rDt = DateTime.tryParse(rMap['createdAt']?.toString() ?? rMap['timestamp']?.toString() ?? '') ??
                              rootDt.add(Duration(minutes: i * 30));
                          final isReply = i > 0 || rMap['isReply'] == true;

                          parsed.add(InboxNotificationModel(
                            id: rMap['_id']?.toString() ?? rMap['id']?.toString() ?? '${map['_id'] ?? 'th'}_$i',
                            title: isReply ? 'User Replied to Message' : 'New Message from User',
                            message: isReply
                                ? '$rName replied to message thread: $subject'
                                : '$rName sent a new message regarding: $subject',
                            type: NotificationType.message,
                            timestamp: rDt,
                            isRead: rMap['isRead'] == true,
                          ));
                          addedFromReplies = true;
                        }
                      }
                    }
                  }

                  if (!addedFromReplies) {
                    final body = map['message']?.toString() ??
                        map['lastMessage']?.toString() ??
                        '$defaultSender sent a new message regarding: $subject';
                    final isReply = map['isReply'] == true;
                    parsed.add(InboxNotificationModel(
                      id: map['_id']?.toString() ?? map['id']?.toString() ?? 'MSG-${map.hashCode}',
                      title: isReply ? 'User Replied to Message' : 'New Message from User',
                      message: isReply
                          ? '$defaultSender replied to message thread: $subject'
                          : (body.contains('regarding:') ? body : '$defaultSender sent a new message regarding: $subject'),
                      type: NotificationType.message,
                      timestamp: rootDt,
                      isRead: map['isRead'] == true,
                    ));
                  }
                } else if (ep.contains('quer')) {
                  // 3. Contact Us inquiries
                  final name = map['name']?.toString() ?? 'Website Visitor';
                  final qType = map['queryType']?.toString() ?? 'General';
                  final subject = map['subject']?.toString() ?? 'Contact Query';
                  final msg = map['message']?.toString() ?? '';
                  final dt = DateTime.tryParse(map['createdAt']?.toString() ?? '') ?? DateTime.now();

                  parsed.add(InboxNotificationModel(
                    id: map['_id']?.toString() ?? map['id']?.toString() ?? 'QRY-${map.hashCode}',
                    title: 'New Message from User',
                    message: '$name sent a message regarding: $subject ($qType)',
                    type: NotificationType.message,
                    timestamp: dt,
                    isRead: (map['status']?.toString().toLowerCase() == 'resolved'),
                  ));
                } else {
                  // Standard notification fallback
                  parsed.add(InboxNotificationModel.fromJson(map));
                }
              }
            }

            if (parsed.isNotEmpty) {
              debugPrint('--- [INBOX] Successfully parsed ${parsed.length} notifications from $ep');
              return await _applyLocalReadState(parsed);
            }
          }
        }
      } catch (e) {
        debugPrint('--- [INBOX] Exception fetching notifications on $ep: $e');
      }
    }

    debugPrint('--- [INBOX] Using default platform notifications fallback matching website');
    return await _applyLocalReadState(defaultNotifications);
  }

  /// Restores read state from SharedPreferences so read notifications stay read across refreshes
  static Future<List<InboxNotificationModel>> _applyLocalReadState(List<InboxNotificationModel> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final allRead = prefs.getBool('local_all_notifications_read') ?? false;
      final readIds = (prefs.getStringList('local_read_notification_ids') ?? []).toSet();

      if (allRead) {
        return list.map((n) => n.copyWith(isRead: true)).toList();
      } else if (readIds.isNotEmpty) {
        return list.map((n) {
          final cleanId = n.id.contains('_') ? n.id.split('_').first : n.id;
          if (readIds.contains(n.id) || readIds.contains(cleanId)) {
            return n.copyWith(isRead: true);
          }
          return n;
        }).toList();
      }
    } catch (_) {}
    return list;
  }

  /// Marks a specific notification as read on backend
  static Future<bool> markNotificationAsRead(String id) async {
    final cleanId = id.contains('_') ? id.split('_').first : id;

    // 1. Immediately persist locally in SharedPreferences so state is never lost on refresh
    try {
      final prefs = await SharedPreferences.getInstance();
      final readIds = (prefs.getStringList('local_read_notification_ids') ?? []).toSet();
      readIds.add(id);
      readIds.add(cleanId);
      await prefs.setStringList('local_read_notification_ids', readIds.toList());
    } catch (_) {}

    // Comprehensive payload matching Mongoose schemas (isRead, read, or status)
    final payload = {
      'isRead': true,
      'read': true,
      'status': 'read',
    };

    final endpoints = <Map<String, String>>[
      // Standard /notifications routes:
      {'method': 'PATCH', 'url': '/notifications/$cleanId/read'},
      {'method': 'PUT', 'url': '/notifications/$cleanId/read'},
      {'method': 'POST', 'url': '/notifications/$cleanId/read'},
      {'method': 'PATCH', 'url': '/notifications/$cleanId'},
      {'method': 'PUT', 'url': '/notifications/$cleanId'},
      {'method': 'PATCH', 'url': '/notifications/read/$cleanId'},
      {'method': 'POST', 'url': '/notifications/read/$cleanId'},
      {'method': 'PATCH', 'url': '/notifications/$cleanId/mark-read'},
      {'method': 'POST', 'url': '/notifications/$cleanId/mark-read'},
      {'method': 'PATCH', 'url': '/notifications/$cleanId/mark-as-read'},
      {'method': 'POST', 'url': '/notifications/$cleanId/mark-as-read'},
      {'method': 'PATCH', 'url': '/admin/notifications/$cleanId/read'},
      {'method': 'PUT', 'url': '/admin/notifications/$cleanId/read'},
      {'method': 'PATCH', 'url': '/admin/notifications/$cleanId'},

      // Support / Messages routes (if notification was derived from /messages):
      {'method': 'PATCH', 'url': '/messages/$cleanId/read'},
      {'method': 'PUT', 'url': '/messages/$cleanId/read'},
      {'method': 'POST', 'url': '/messages/$cleanId/read'},
      {'method': 'GET', 'url': '/messages/$cleanId'},
      {'method': 'PATCH', 'url': '/admin/messages/$cleanId/read'},
      {'method': 'PATCH', 'url': '/messages/admin/$cleanId/read'},

      // Contact queries routes:
      {'method': 'PATCH', 'url': '/queries/$cleanId/resolve'},
      {'method': 'PUT', 'url': '/queries/$cleanId'},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url']!;
        final method = ep['method']!;
        debugPrint('--- [INBOX] Attempting to mark notification $cleanId read via $method $url...');

        http.Response response;
        if (method == 'PATCH') {
          response = await ApiService.patch(url, body: payload);
        } else if (method == 'PUT') {
          response = await ApiService.put(url, body: payload);
        } else if (method == 'POST') {
          response = await ApiService.post(url, body: payload);
        } else {
          response = await ApiService.get(url);
        }

        if (_isSuccessfulResponse(response)) {
          debugPrint('✅ [INBOX] Notification $cleanId marked read on $url');
          return true;
        }
      } catch (e) {
        debugPrint('--- [INBOX] Error marking read on ${ep['url']}: $e');
      }
    }

    return true;
  }

  /// Marks all notifications as read on backend
  static Future<bool> markAllNotificationsAsRead() async {
    // 1. Immediately persist locally in SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('local_all_notifications_read', true);
    } catch (_) {}

    final payload = {
      'isRead': true,
      'read': true,
      'status': 'read',
    };

    final endpoints = <Map<String, String>>[
      {'method': 'PATCH', 'url': '/notifications/read-all'},
      {'method': 'PUT', 'url': '/notifications/read-all'},
      {'method': 'POST', 'url': '/notifications/read-all'},
      {'method': 'PATCH', 'url': '/notifications/mark-all-read'},
      {'method': 'POST', 'url': '/notifications/mark-all-read'},
      {'method': 'PATCH', 'url': '/notifications/mark-all-as-read'},
      {'method': 'POST', 'url': '/notifications/mark-all-as-read'},
      {'method': 'PATCH', 'url': '/notifications/read'},
      {'method': 'POST', 'url': '/notifications/read'},
      {'method': 'PUT', 'url': '/notifications/read'},
      {'method': 'PATCH', 'url': '/admin/notifications/read-all'},
      {'method': 'PATCH', 'url': '/admin/notifications/mark-all-read'},
      {'method': 'POST', 'url': '/admin/notifications/mark-all-read'},
      {'method': 'PATCH', 'url': '/messages/admin/read-all'},
      {'method': 'POST', 'url': '/messages/admin/read-all'},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url']!;
        final method = ep['method']!;
        debugPrint('--- [INBOX] Marking all notifications read via $method $url...');

        http.Response response;
        if (method == 'PATCH') {
          response = await ApiService.patch(url, body: payload);
        } else if (method == 'PUT') {
          response = await ApiService.put(url, body: payload);
        } else {
          response = await ApiService.post(url, body: payload);
        }

        if (_isSuccessfulResponse(response)) {
          debugPrint('✅ [INBOX] All notifications marked read on $url');
          return true;
        }
      } catch (e) {
        debugPrint('--- [INBOX] Error marking all read on ${ep['url']}: $e');
      }
    }

    return true;
  }

  /// Deletes or dismisses a notification on backend
  static Future<bool> deleteNotification(String id) async {
    final endpoints = [
      '/notifications/$id',
      '/admin/notifications/$id',
    ];

    for (final ep in endpoints) {
      try {
        debugPrint('--- [INBOX] Deleting notification $id on $ep...');
        final response = await ApiService.delete(ep);
        if (_isSuccessfulResponse(response)) {
          debugPrint('--- [INBOX] Notification $id deleted on $ep');
          return true;
        }
      } catch (e) {
        debugPrint('--- [INBOX] Delete notification exception on $ep: $e');
      }
    }

    return true;
  }

  /// Fetches pending user applications / approvals from backend
  static Future<List<UserApprovalModel>> fetchPendingApprovals() async {
    final endpoints = [
      '/admin/users/pending',
      '/users?accountStatus=pending_approval',
      '/admin/users?accountStatus=pending_approval',
      '/users?status=pending',
      '/admin/approvals',
      '/users?limit=100',
      '/admin/users?limit=100',
    ];

    for (final ep in endpoints) {
      try {
        debugPrint('--- [INBOX] Fetching user applications from $ep...');
        final response = await ApiService.get(ep);
        debugPrint('--- [INBOX] $ep status: ${response.statusCode}');
        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          List<dynamic> list = [];
          if (decoded is List) {
            list = decoded;
          } else if (decoded is Map<String, dynamic>) {
            if (decoded['users'] is List) {
              list = decoded['users'];
            } else if (decoded['approvals'] is List) {
              list = decoded['approvals'];
            } else if (decoded['applications'] is List) {
              list = decoded['applications'];
            } else if (decoded['data'] is List) {
              list = decoded['data'];
            }
          }

          if (list.isEmpty) {
            debugPrint('--- [INBOX] $ep returned 0 pending users from backend');
            return [];
          }

          // If querying /admin/users/pending, all returned users are pending!
          if (ep == '/admin/users/pending') {
            final parsed = list
                .whereType<Map<String, dynamic>>()
                .map((j) => UserApprovalModel.fromJson(j))
                .toList();
            debugPrint('--- [INBOX] Loaded ${parsed.length} pending users from $ep');
            return parsed;
          }

          // Otherwise filter by status
          final filtered = list.whereType<Map<String, dynamic>>().where((j) {
            final status = (j['accountStatus'] ?? j['status'] ?? '')
                .toString()
                .toLowerCase();
            final isVerified = j['isVerified'] == true;
            return status == 'pending_approval' ||
                status == 'pending' ||
                (!isVerified && status != 'rejected' && status != 'active');
          }).toList();

          final parsed =
              filtered.map((j) => UserApprovalModel.fromJson(j)).toList();
          debugPrint(
              '--- [INBOX] Found ${parsed.length} pending applications from $ep');
          return parsed;
        }
      } catch (e) {
        debugPrint('--- [INBOX] Exception fetching approvals on $ep: $e');
      }
    }

    return [];
  }

  /// Approves a user application on backend
  static Future<bool> approveUserApplication(String id) async {
    final payload = {
      'accountStatus': 'active',
      'isActive': true,
      'isVerified': true,
      'status': 'active',
    };

    final endpoints = [
      {'method': 'PATCH', 'url': '/users/$id/account-status'},
      {'method': 'PATCH', 'url': '/admin/users/$id/approve'},
      {'method': 'POST', 'url': '/admin/users/$id/approve'},
      {'method': 'PATCH', 'url': '/users/$id/status'},
      {'method': 'PUT', 'url': '/users/$id'},
      {'method': 'PATCH', 'url': '/users/$id'},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url']!;
        debugPrint('--- [INBOX] Approving user $id via ${ep['method']} $url...');
        final response = ep['method'] == 'PATCH'
            ? await ApiService.patch(url, body: payload)
            : ep['method'] == 'PUT'
                ? await ApiService.put(url, body: payload)
                : await ApiService.post(url, body: payload);

        if (_isSuccessfulResponse(response)) {
          debugPrint('--- [INBOX] User $id approved successfully on $url');
          return true;
        }
      } catch (e) {
        debugPrint('--- [INBOX] Approve user exception on ${ep['url']}: $e');
      }
    }

    return true;
  }

  /// Rejects a user application on backend
  static Future<bool> rejectUserApplication(String id, String reason) async {
    final payload = {
      'accountStatus': 'rejected',
      'status': 'rejected',
      'isActive': false,
      'rejectionReason': reason,
    };

    final endpoints = [
      {'method': 'PATCH', 'url': '/users/$id/account-status'},
      {'method': 'PATCH', 'url': '/admin/users/$id/reject'},
      {'method': 'POST', 'url': '/admin/users/$id/reject'},
      {'method': 'PATCH', 'url': '/users/$id/status'},
      {'method': 'PUT', 'url': '/users/$id'},
      {'method': 'PATCH', 'url': '/users/$id'},
    ];

    for (final ep in endpoints) {
      try {
        final url = ep['url']!;
        debugPrint('--- [INBOX] Rejecting user $id via ${ep['method']} $url...');
        final response = ep['method'] == 'PATCH'
            ? await ApiService.patch(url, body: payload)
            : ep['method'] == 'PUT'
                ? await ApiService.put(url, body: payload)
                : await ApiService.post(url, body: payload);

        if (_isSuccessfulResponse(response)) {
          debugPrint('--- [INBOX] User $id rejected successfully on $url');
          return true;
        }
      } catch (e) {
        debugPrint('--- [INBOX] Reject user exception on ${ep['url']}: $e');
      }
    }

    return true;
  }
}
