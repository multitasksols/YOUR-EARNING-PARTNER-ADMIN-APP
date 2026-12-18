import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_service.dart';
import '../orders/models/order_model.dart';

class OrderStatsSummary {
  final int totalOrders;
  final int pending;
  final int accepted;
  final int processing;
  final int shipped;
  final int delivered;
  final int returned;
  final int exchanged;
  final int cancelled;
  final double totalRevenue;

  const OrderStatsSummary({
    this.totalOrders = 0,
    this.pending = 0,
    this.accepted = 0,
    this.processing = 0,
    this.shipped = 0,
    this.delivered = 0,
    this.returned = 0,
    this.exchanged = 0,
    this.cancelled = 0,
    this.totalRevenue = 0.0,
  });

  factory OrderStatsSummary.fromOrders(List<OrderModel> orders) {
    int pending = 0;
    int accepted = 0;
    int processing = 0;
    int shipped = 0;
    int delivered = 0;
    int returned = 0;
    int exchanged = 0;
    int cancelled = 0;
    double revenue = 0.0;

    for (final o in orders) {
      revenue += o.revenue;
      switch (o.status) {
        case OrderStatus.pending:
          pending++;
          break;
        case OrderStatus.accepted:
          accepted++;
          break;
        case OrderStatus.processing:
          processing++;
          break;
        case OrderStatus.shipped:
          shipped++;
          break;
        case OrderStatus.delivered:
        case OrderStatus.completed:
          delivered++;
          break;
        case OrderStatus.returned:
          returned++;
          break;
        case OrderStatus.exchanged:
          exchanged++;
          break;
        case OrderStatus.cancelled:
        case OrderStatus.failed:
          cancelled++;
          break;
        case OrderStatus.all:
          break;
      }
    }

    return OrderStatsSummary(
      totalOrders: orders.length,
      pending: pending,
      accepted: accepted,
      processing: processing,
      shipped: shipped,
      delivered: delivered,
      returned: returned,
      exchanged: exchanged,
      cancelled: cancelled,
      totalRevenue: revenue,
    );
  }

  factory OrderStatsSummary.fromJson(Map<String, dynamic> json, {List<OrderModel>? fallbackOrders}) {
    int parseInt(dynamic val) {
      if (val == null) return 0;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString()) ?? 0;
    }

    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    final data = json['data'] is Map ? json['data'] as Map<String, dynamic> : json;

    int total = parseInt(data['totalOrders'] ?? data['total'] ?? data['count']);
    int pend = parseInt(data['pending'] ?? data['pendingOrders'] ?? data['pending_orders']);
    int acc = parseInt(data['accepted'] ?? data['acceptedOrders'] ?? data['confirmed'] ?? data['confirmedOrders']);
    int proc = parseInt(data['processing'] ?? data['processingOrders'] ?? data['in_progress']);
    int ship = parseInt(data['shipped'] ?? data['shippedOrders'] ?? data['dispatched']);
    int deliv = parseInt(data['delivered'] ?? data['deliveredOrders'] ?? data['completed'] ?? data['completedOrders']);
    int ret = parseInt(data['returned'] ?? data['returnedOrders']);
    int exch = parseInt(data['exchanged'] ?? data['exchangedOrders']);
    int canc = parseInt(data['cancelled'] ?? data['cancelledOrders'] ?? data['canceled'] ?? data['failed']);
    double rev = parseDouble(data['totalRevenue'] ?? data['revenue'] ?? data['totalEarnings'] ?? data['totalSales']);

    if (fallbackOrders != null && fallbackOrders.isNotEmpty) {
      final computed = OrderStatsSummary.fromOrders(fallbackOrders);
      if (total == 0) total = computed.totalOrders;
      if (pend == 0) pend = computed.pending;
      if (acc == 0) acc = computed.accepted;
      if (proc == 0) proc = computed.processing;
      if (ship == 0) ship = computed.shipped;
      if (deliv == 0) deliv = computed.delivered;
      if (ret == 0) ret = computed.returned;
      if (exch == 0) exch = computed.exchanged;
      if (canc == 0) canc = computed.cancelled;
      if (rev == 0.0) rev = computed.totalRevenue;
    }

    return OrderStatsSummary(
      totalOrders: total,
      pending: pend,
      accepted: acc,
      processing: proc,
      shipped: ship,
      delivered: deliv,
      returned: ret,
      exchanged: exch,
      cancelled: canc,
      totalRevenue: rev,
    );
  }
}

class OrderService {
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
        if (json['status'] == false) return false;
      }
    } catch (_) {}
    return true;
  }

  /// Helper to extract list of raw order maps from various JSON response shapes
  static List<dynamic> extractOrdersList(dynamic json) {
    if (json == null) return [];
    if (json is List) return json;
    if (json is Map) {
      final List<dynamic> combined = [];
      final Set<String> seenIds = {};

      void maybeAddList(dynamic list) {
        if (list is List) {
          for (final item in list) {
            if (item is Map) {
              final id = item['_id']?.toString() ??
                  item['id']?.toString() ??
                  item['orderId']?.toString() ??
                  item['orderNumber']?.toString() ??
                  item['customId']?.toString() ??
                  item['order_id']?.toString() ??
                  item['order_number']?.toString();
              if (id != null && id.isNotEmpty) {
                if (!seenIds.contains(id)) {
                  seenIds.add(id);
                  combined.add(item);
                }
              } else {
                combined.add(item);
              }
            }
          }
        }
      }

      // Check all known order list container keys
      const listKeys = [
        'orders',
        'vendorOrders',
        'vendor_orders',
        'storeOrders',
        'store_orders',
        'myOrders',
        'my_orders',
        'recentOrders',
        'recent_orders',
        'allOrders',
        'all_orders',
        'pendingOrders',
        'cancelledOrders',
        'docs',
        'items',
        'results',
        'records',
        'data',
      ];

      for (final key in listKeys) {
        if (json[key] is List) {
          maybeAddList(json[key]);
        }
      }

      // Also inspect nested under 'data'
      if (json['data'] is Map) {
        final dMap = json['data'] as Map;
        for (final key in listKeys) {
          if (dMap[key] is List) {
            maybeAddList(dMap[key]);
          }
        }
      }

      // If nothing matched explicit keys, inspect any top-level list whose items look like orders
      if (combined.isEmpty) {
        for (final entry in json.entries) {
          if (entry.value is List && (entry.value as List).isNotEmpty) {
            final first = (entry.value as List).first;
            if (first is Map &&
                (first.containsKey('_id') ||
                    first.containsKey('id') ||
                    first.containsKey('orderNumber') ||
                    first.containsKey('totalAmount') ||
                    first.containsKey('status'))) {
              maybeAddList(entry.value);
            }
          }
        }
      }

      if (combined.isNotEmpty) return combined;
    }
    return [];
  }

  /// Fetches orders directly from backend with multi-endpoint fallback
  static Future<List<OrderModel>> fetchOrders({
    int page = 1,
    int limit = 100,
    String? status,
  }) async {
    try {
      final List<dynamic> allRawOrders = [];
      final Set<String> seenOrderIds = {};

      void addOrdersIfNew(List<dynamic> list, String sourceTag) {
        int added = 0;
        for (final o in list) {
          if (o is Map) {
            final id = o['_id']?.toString() ??
                o['id']?.toString() ??
                o['orderId']?.toString() ??
                o['orderNumber']?.toString() ??
                o['customId']?.toString() ??
                o['order_id']?.toString() ??
                o['order_number']?.toString() ??
                o['code']?.toString() ??
                o['uuid']?.toString() ??
                'order_${seenOrderIds.length}';
            if (id.isNotEmpty && !seenOrderIds.contains(id)) {
              seenOrderIds.add(id);
              allRawOrders.add(o);
              added++;
            }
          }
        }
        debugPrint('🛍️ [ORDER SERVICE] $sourceTag: received ${list.length} raw, added $added new unique orders (running total: ${allRawOrders.length})');
      }

      final statusParam = (status != null && status.isNotEmpty && status.toLowerCase() != 'all')
          ? '&status=${status.toLowerCase()}'
          : '';

      final candidateEndpoints = [
        '/orders?page=$page&limit=$limit$statusParam',
        '/admin/orders?page=$page&limit=$limit$statusParam',
        '/vendor/orders?page=$page&limit=$limit$statusParam',
        '/orders$statusParam',
        '/admin/orders$statusParam',
      ];

      for (final endpoint in candidateEndpoints) {
        try {
          debugPrint('📡 [ORDER SERVICE] Fetching: $endpoint');
          final res = await ApiService.get(endpoint);
          if (_isSuccessfulResponse(res)) {
            final json = jsonDecode(res.body);
            final list = extractOrdersList(json);
            if (list.isNotEmpty) {
              addOrdersIfNew(list, 'GET $endpoint');
              break;
            }
          }
        } catch (e) {
          debugPrint('⚠️ [ORDER SERVICE] Exception fetching $endpoint: $e');
        }
      }

      debugPrint('✅ [ORDER SERVICE] FINAL TOTAL: Successfully loaded ${allRawOrders.length} orders');
      final parsedList = allRawOrders
          .whereType<Map>()
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return parsedList;
    } catch (e) {
      debugPrint('❌ [ORDER SERVICE] Critical error in fetchOrders: $e');
      rethrow;
    }
  }

  /// Fetch order statistics directly from backend stats endpoints
  static Future<OrderStatsSummary?> fetchOrderStats() async {
    const endpoints = [
      '/orders/stats/overview',
      '/orders/dashboard-stats',
      '/admin/orders/stats',
      '/orders/stats',
      '/admin/stats',
    ];

    for (final ep in endpoints) {
      try {
        final res = await ApiService.get(ep);
        if (_isSuccessfulResponse(res)) {
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            debugPrint('📊 [ORDER SERVICE] Extracted order stats from $ep');
            return OrderStatsSummary.fromJson(decoded);
          }
        }
      } catch (e) {
        debugPrint('⚠️ [ORDER SERVICE] Exception fetching stats from $ep: $e');
      }
    }
    return null;
  }

  /// Update order status on backend
  static Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      final body = {'status': status.toLowerCase()};

      // 1. Try /admin/orders/$orderId/status
      var response = await ApiService.put('/admin/orders/$orderId/status', body: body);
      if (_isSuccessfulResponse(response)) return true;

      // 2. Try PATCH /admin/orders/$orderId/status
      response = await ApiService.patch('/admin/orders/$orderId/status', body: body);
      if (_isSuccessfulResponse(response)) return true;

      // 3. Try PUT /admin/orders/$orderId
      response = await ApiService.put('/admin/orders/$orderId', body: body);
      if (_isSuccessfulResponse(response)) return true;

      // 4. Try PATCH /admin/orders/$orderId
      response = await ApiService.patch('/admin/orders/$orderId', body: body);
      if (_isSuccessfulResponse(response)) return true;

      // 5. Try /orders/$orderId/status
      response = await ApiService.put('/orders/$orderId/status', body: body);
      if (_isSuccessfulResponse(response)) return true;

      response = await ApiService.patch('/orders/$orderId/status', body: body);
      if (_isSuccessfulResponse(response)) return true;

      // 6. Try /orders/$orderId
      response = await ApiService.put('/orders/$orderId', body: body);
      if (_isSuccessfulResponse(response)) return true;

      response = await ApiService.patch('/orders/$orderId', body: body);
      if (_isSuccessfulResponse(response)) return true;

      return false;
    } catch (e) {
      debugPrint('❌ [ORDER SERVICE] Error updating order status: $e');
      return false;
    }
  }

  /// Delete order from backend
  static Future<bool> deleteOrder(String orderId) async {
    try {
      var response = await ApiService.delete('/admin/orders/$orderId');
      if (_isSuccessfulResponse(response)) return true;

      response = await ApiService.delete('/orders/$orderId');
      if (_isSuccessfulResponse(response)) return true;

      return false;
    } catch (e) {
      debugPrint('❌ [ORDER SERVICE] Error deleting order: $e');
      return false;
    }
  }
}
