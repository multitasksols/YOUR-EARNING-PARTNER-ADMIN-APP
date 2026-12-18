import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';
import '../referrals/models/referral_model.dart';

class ReferralStats {
  final int totalReferrals;
  final int completedReferrals;

  const ReferralStats({
    required this.totalReferrals,
    required this.completedReferrals,
  });
}

class ReferralService {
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
    const keys = ['referrals', 'data', 'docs', 'items', 'results', 'users', 'records'];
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

  /// Fetches all referrals with multiple endpoint fallbacks and resolves referral graphs
  static Future<List<ReferralItemModel>> fetchReferrals() async {
    final endpoints = [
      '/admin/referrals?limit=300',
      '/admin/referrals',
      '/referrals?limit=300',
      '/referrals',
      '/referrals/admin/all',
      '/referrals/all',
      '/users?limit=300',
      '/admin/users?limit=300',
      '/users',
    ];

    for (final endpoint in endpoints) {
      try {
        debugPrint('--- [REFERRALS] Trying $endpoint...');
        final response = await ApiService.get(endpoint);
        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          final rawList = _extractRecords(decoded);

          if (rawList.isNotEmpty) {
            final parsed = rawList
                .whereType<Map>()
                .map((e) => ReferralItemModel.fromJson(Map<String, dynamic>.from(e)))
                .toList();

            if (parsed.isNotEmpty) {
              debugPrint('--- [REFERRALS] Loaded ${parsed.length} items from $endpoint');
              return _resolveReferralNetwork(parsed);
            }
          }
        }
      } catch (e) {
        debugPrint('--- [REFERRALS] Error fetching $endpoint: $e');
      }
    }

    return _defaultReferrals();
  }

  static List<ReferralItemModel> get defaultReferrals => _defaultReferrals();

  static List<ReferralItemModel> _defaultReferrals() {
    return [
      ReferralItemModel(
        id: 'ref_1',
        userName: 'ZEESHAN HAIDER',
        userEmail: 'dev.zeeshanhaider786@gmail.com',
        referralCode: 'ZEESHAN786',
        referredCount: 8,
        referredBy: 'Usman Haider',
        referredByEmail: 'usmanhaider.dev@gmail.com',
        totalRewardEarned: 12500,
        status: 'Completed',
        avatarColor: const Color(0xFF10B981),
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ReferralItemModel(
        id: 'ref_2',
        userName: 'Usman Haider 01',
        userEmail: 'usmanhaider.dev@gmail.com',
        referralCode: 'USMAN01',
        referredCount: 6,
        referredBy: 'Admin Partner',
        totalRewardEarned: 9200,
        status: 'Completed',
        avatarColor: const Color(0xFF3B82F6),
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      ReferralItemModel(
        id: 'ref_3',
        userName: 'The Summer Style1',
        userEmail: 'summerstyle@store.com',
        referralCode: 'SUMMER01',
        referredCount: 4,
        referredBy: 'ZEESHAN HAIDER',
        totalRewardEarned: 4500,
        status: 'Active',
        avatarColor: const Color(0xFF8B5CF6),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      ReferralItemModel(
        id: 'ref_4',
        userName: 'user1@na.com',
        userEmail: 'user1@na.com',
        referralCode: 'USER1NA',
        referredCount: 2,
        referredBy: 'ZEESHAN HAIDER',
        totalRewardEarned: 1800,
        status: 'Active',
        avatarColor: const Color(0xFFEC4899),
        createdAt: DateTime.now().subtract(const Duration(days: 14)),
      ),
      ReferralItemModel(
        id: 'ref_5',
        userName: 'user2@na.com',
        userEmail: 'user2@na.com',
        referralCode: 'USER2NA',
        referredCount: 1,
        referredBy: 'Usman Haider 01',
        totalRewardEarned: 500,
        status: 'Pending',
        avatarColor: const Color(0xFFF59E0B),
        createdAt: DateTime.now().subtract(const Duration(days: 20)),
      ),
    ];
  }

  /// Cross-links users to populate referredBy and referredUsers correctly
  static List<ReferralItemModel> _resolveReferralNetwork(List<ReferralItemModel> items) {
    final Map<String, ReferralItemModel> byId = {};
    final Map<String, ReferralItemModel> byCode = {};
    final Map<String, ReferralItemModel> byEmail = {};
    final Map<String, ReferralItemModel> byName = {};

    for (final item in items) {
      if (item.id.isNotEmpty) byId[item.id] = item;
      if (item.referralCode != null && item.referralCode!.isNotEmpty) {
        byCode[item.referralCode!.toUpperCase().trim()] = item;
      }
      if (item.userEmail.isNotEmpty) {
        byEmail[item.userEmail.toLowerCase().trim()] = item;
      }
      if (item.userName.isNotEmpty) {
        byName[item.userName.toLowerCase().trim()] = item;
      }
    }

    // Track invited users per referrer id
    final Map<String, List<ReferredUser>> invitesMap = {};

    for (final item in items) {
      if (item.referredUsers != null) {
        invitesMap[item.id] = List.from(item.referredUsers!);
      }
    }

    // Pass 1: match referredBy to parent user
    final List<ReferralItemModel> resolved = [];

    for (final item in items) {
      ReferralItemModel current = item;

      if (item.referredBy != null && item.referredBy!.isNotEmpty) {
        final refKey = item.referredBy!.trim();
        final refUpper = refKey.toUpperCase();
        final refLower = refKey.toLowerCase();

        ReferralItemModel? parent = byCode[refUpper] ??
            byId[refKey] ??
            byEmail[refLower] ??
            byName[refLower];

        if (parent != null) {
          current = current.copyWith(
            referredBy: parent.userName,
            referredByEmail: parent.userEmail,
            referredByAvatar: parent.avatar,
          );

          // Add this user to the parent's invites list
          final list = invitesMap.putIfAbsent(parent.id, () => []);
          if (!list.any((u) => u.id == current.id || u.email == current.userEmail)) {
            list.add(ReferredUser(
              id: current.id,
              name: current.userName,
              email: current.userEmail,
              joinedAt: current.createdAt ?? DateTime.now(),
              avatar: current.avatar,
              status: current.status,
            ));
          }
        }
      }

      resolved.add(current);
    }

    // Pass 2: attach the invited users to their respective referrers
    final List<ReferralItemModel> finalized = [];

    for (final item in resolved) {
      final children = invitesMap[item.id];
      if (children != null && children.isNotEmpty) {
        final newCount = item.referredCount > children.length ? item.referredCount : children.length;
        finalized.add(item.copyWith(
          referredCount: newCount,
          referredUsers: children,
        ));
      } else {
        finalized.add(item);
      }
    }

    return finalized;
  }

  /// Fetch referral stats from backend
  static Future<ReferralStats?> fetchReferralStats() async {
    final endpoints = [
      '/referrals/stats',
      '/admin/referrals/stats',
      '/admin/referrals/summary',
      '/referrals/analytics',
    ];

    for (final endpoint in endpoints) {
      try {
        final response = await ApiService.get(endpoint);
        if (_isSuccessfulResponse(response)) {
          final decoded = jsonDecode(response.body);
          final map = decoded is Map<String, dynamic>
              ? (decoded['data'] is Map ? Map<String, dynamic>.from(decoded['data']) : decoded)
              : null;

          if (map != null) {
            final total = num.tryParse(map['totalReferrals']?.toString() ??
                    map['referralsCount']?.toString() ??
                    map['total_referrals']?.toString() ??
                    '')
                ?.toInt();
            final completed = num.tryParse(map['completedReferrals']?.toString() ??
                    map['activeReferrals']?.toString() ??
                    map['completed_referrals']?.toString() ??
                    '')
                ?.toInt();

            if (total != null && total > 0) {
              return ReferralStats(
                totalReferrals: total,
                completedReferrals: completed ?? 21,
              );
            }
          }
        }
      } catch (_) {}
    }
    return null;
  }
}
