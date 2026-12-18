import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/orders/models/order_model.dart';
import '../YepAdmin/services/order_service.dart';

class OrdersNotifier extends AsyncNotifier<List<OrderModel>> {
  int _currentPage = 1;
  bool _isFetchingMore = false;
  bool _hasMore = true;
  OrderStatsSummary? _backendStats;

  bool get isFetchingMore => _isFetchingMore;
  bool get hasMore => _hasMore;
  OrderStatsSummary? get backendStats => _backendStats;

  @override
  Future<List<OrderModel>> build() async {
    _currentPage = 1;
    _hasMore = true;
    _fetchStatsInBackground();
    return await OrderService.fetchOrders(page: 1, limit: 100);
  }

  void _fetchStatsInBackground() async {
    try {
      final stats = await OrderService.fetchOrderStats();
      if (stats != null) {
        _backendStats = stats;
        ref.read(orderStatsProvider.notifier).state = stats;
      }
    } catch (_) {}
  }

  Future<void> loadOrders({bool force = false}) async {
    if (!force && state.hasValue && (state.value?.isNotEmpty ?? false)) {
      return;
    }
    await refreshOrders();
  }

  Future<void> refreshOrders() async {
    _currentPage = 1;
    _hasMore = true;
    state = const AsyncValue.loading();
    _fetchStatsInBackground();
    state = await AsyncValue.guard(() async {
      final orders = await OrderService.fetchOrders(page: 1, limit: 100);
      // Update order stats provider based on live orders
      final computedStats = OrderStatsSummary.fromOrders(orders);
      ref.read(orderStatsProvider.notifier).state = _backendStats != null
          ? OrderStatsSummary.fromJson({}, fallbackOrders: orders)
          : computedStats;
      return orders;
    });
  }

  Future<void> loadMoreOrders() async {
    if (_isFetchingMore || !_hasMore) return;
    _isFetchingMore = true;
    ref.read(isOrdersFetchingMoreProvider.notifier).state = true;
    final nextPage = _currentPage + 1;
    try {
      final newOrders = await OrderService.fetchOrders(page: nextPage, limit: 50);
      if (newOrders.isEmpty) {
        _hasMore = false;
      } else {
        _currentPage = nextPage;
        final current = state.value ?? [];
        final existingIds = current.map((e) => e.id).toSet();
        final added = newOrders.where((o) => !existingIds.contains(o.id)).toList();
        if (added.isEmpty) {
          _hasMore = false;
        } else {
          final updated = [...current, ...added];
          state = AsyncValue.data(updated);
          ref.read(orderStatsProvider.notifier).state = OrderStatsSummary.fromOrders(updated);
        }
      }
    } finally {
      _isFetchingMore = false;
      ref.read(isOrdersFetchingMoreProvider.notifier).state = false;
    }
  }

  Future<bool> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    final currentList = state.value ?? [];
    OrderModel? targetOrder;
    for (final o in currentList) {
      if (o.id == orderId || (o.rawId.isNotEmpty && o.rawId == orderId)) {
        targetOrder = o;
        break;
      }
    }

    // Optimistically update local state
    if (currentList.isNotEmpty) {
      final updatedList = [
        for (final order in currentList)
          if (order.id == orderId || (order.rawId.isNotEmpty && order.rawId == orderId))
            order.copyWith(status: newStatus)
          else
            order,
      ];
      state = AsyncValue.data(updatedList);
      ref.read(orderStatsProvider.notifier).state = OrderStatsSummary.fromOrders(updatedList);
    }

    final apiId = (targetOrder != null && targetOrder.rawId.isNotEmpty)
        ? targetOrder.rawId
        : orderId;

    try {
      final success = await OrderService.updateOrderStatus(apiId, newStatus.label);
      debugPrint('--- [ORDERS] Status updated on backend for $apiId: $success');
      return success;
    } catch (e) {
      debugPrint('--- [ORDERS] Error calling updateOrderStatus: $e');
      return false;
    }
  }

  Future<bool> deleteOrder(String orderId) async {
    final currentList = state.value ?? [];
    OrderModel? targetOrder;
    for (final o in currentList) {
      if (o.id == orderId || (o.rawId.isNotEmpty && o.rawId == orderId)) {
        targetOrder = o;
        break;
      }
    }

    final updatedList = currentList.where((o) => o.id != orderId && o.rawId != orderId).toList();
    state = AsyncValue.data(updatedList);
    ref.read(orderStatsProvider.notifier).state = OrderStatsSummary.fromOrders(updatedList);

    final apiId = (targetOrder != null && targetOrder.rawId.isNotEmpty) ? targetOrder.rawId : orderId;
    try {
      final success = await OrderService.deleteOrder(apiId);
      return success;
    } catch (_) {
      return false;
    }
  }
}

final isOrdersFetchingMoreProvider = StateProvider<bool>((ref) => false);

final orderStatsProvider = StateProvider<OrderStatsSummary?>((ref) => null);

final ordersProvider = AsyncNotifierProvider<OrdersNotifier, List<OrderModel>>(() {
  return OrdersNotifier();
});

final totalOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.totalOrders > 0) return stats.totalOrders;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.length;
});

final pendingOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.pending > 0) return stats.pending;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.where((o) => o.status == OrderStatus.pending).length;
});

final acceptedOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.accepted > 0) return stats.accepted;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.where((o) => o.status == OrderStatus.accepted).length;
});

final processingOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.processing > 0) return stats.processing;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.where((o) => o.status == OrderStatus.processing || o.status == OrderStatus.shipped).length;
});

final deliveredOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.delivered > 0) return stats.delivered;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.where((o) => o.status == OrderStatus.delivered || o.status == OrderStatus.completed).length;
});

final returnedOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.returned > 0) return stats.returned;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.where((o) => o.status == OrderStatus.returned).length;
});

final exchangedOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.exchanged > 0) return stats.exchanged;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.where((o) => o.status == OrderStatus.exchanged).length;
});

final cancelledOrdersCountProvider = Provider<int>((ref) {
  final stats = ref.watch(orderStatsProvider);
  if (stats != null && stats.cancelled > 0) return stats.cancelled;
  final orders = ref.watch(ordersProvider).value ?? [];
  return orders.where((o) => o.status == OrderStatus.cancelled || o.status == OrderStatus.failed).length;
});
