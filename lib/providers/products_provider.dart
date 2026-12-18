import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../YepAdmin/products/models/product_model.dart';
import '../YepAdmin/orders/models/order_model.dart';
import '../YepAdmin/services/api_service.dart';
import 'dashboard_stats_provider.dart';
import 'orders_provider.dart';

class ProductsNotifier extends StateNotifier<List<ProductModel>> {
  final Ref? _ref;
  ProductsNotifier([this._ref]) : super([]) {
    loadProducts();
  }

  int serverTotalCount = 0;
  int? serverTotalSold;

  static const String _disabledKey = 'local_disabled_product_ids';
  static const String _activeKey = 'local_active_product_ids';

  static bool _isSuccessfulResponse(dynamic res) {
    if (res == null) return false;
    final statusCode = res.statusCode as int;
    if (statusCode < 200 || statusCode >= 300) return false;
    final body = (res.body as String).trim();
    if (body.isEmpty) return true;
    // Check if server returned an HTML error / login redirect page
    if (body.startsWith('<') || body.contains('<!DOCTYPE') || body.contains('<html')) {
      return false;
    }
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        if (json['success'] == false) return false;
        if (json.containsKey('error') && json['error'] != null) return false;
        final msg = json['message']?.toString().toLowerCase() ?? '';
        if (msg.contains('unauthorized') || msg.contains('forbidden') || msg.contains('token expired')) {
          return false;
        }
      }
    } catch (_) {}
    return true;
  }

  List<dynamic> _extractRawProductList(dynamic decoded) {
    if (decoded == null) return [];
    if (decoded is List) return decoded;
    if (decoded is Map) {
      final List<dynamic> combined = [];
      final Set<String> seenIds = {};

      void maybeAddList(dynamic list) {
        if (list is List) {
          for (final item in list) {
            if (item is Map) {
              final id = item['_id']?.toString() ??
                  item['id']?.toString() ??
                  item['productId']?.toString() ??
                  item['sku']?.toString();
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

      const listKeys = [
        'products',
        'pendingProducts',
        'approvedProducts',
        'vendorProducts',
        'vendor_products',
        'storeProducts',
        'store_products',
        'pending',
        'approved',
        'data',
        'docs',
        'items',
        'results',
        'records',
      ];

      for (final key in listKeys) {
        if (decoded[key] is List) {
          maybeAddList(decoded[key]);
        }
      }

      if (decoded['data'] is Map) {
        final dMap = decoded['data'] as Map;
        for (final key in listKeys) {
          if (dMap[key] is List) {
            maybeAddList(dMap[key]);
          }
        }
      }

      if (combined.isEmpty) {
        for (final entry in decoded.entries) {
          if (entry.value is List && (entry.value as List).isNotEmpty) {
            final first = (entry.value as List).first;
            if (first is Map &&
                (first.containsKey('_id') ||
                    first.containsKey('id') ||
                    first.containsKey('title') ||
                    first.containsKey('name') ||
                    first.containsKey('price') ||
                    first.containsKey('sku'))) {
              maybeAddList(entry.value);
            }
          }
        }
      }

      if (combined.isNotEmpty) return combined;
    }
    return [];
  }

  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;
  bool _isFetchingMore = false;
  static const int _pageSize = 50;

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  bool get isFetchingMore => _isFetchingMore;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadProducts({bool force = false}) async {
    if (_isLoading && !force) return;
    if (state.isNotEmpty && !force) return;

    _isLoading = true;
    _currentPage = 1;
    _hasMore = true;
    _isFetchingMore = false;
    _ref?.read(isProductsLoadingProvider.notifier).state = true;

    try {
      debugPrint('📦 [PRODUCTS API] Starting parallel load of active + inactive products... (force: $force)');
      final List<dynamic> initialRawProducts = [];
      final Set<String> seenIds = {};
      int? extractedTotal;

      void addProductsIfNew(List<dynamic> list, String sourceTag) {
        int added = 0;
        for (final item in list) {
          if (item is Map) {
            final id = item['_id']?.toString() ??
                item['id']?.toString() ??
                item['productId']?.toString() ??
                item['sku']?.toString() ??
                item['title']?.toString() ??
                'prod_${seenIds.length}';
            if (id.isNotEmpty && !seenIds.contains(id)) {
              seenIds.add(id);
              initialRawProducts.add(item);
              added++;
            }
          }
        }
        debugPrint('📦 [PRODUCTS API] $sourceTag: added $added new products (batch: ${initialRawProducts.length})');
      }

      // Fast concurrent query across endpoints so both active and inactive/pending products are fetched:
      final endpointsToQuery = [
        '/products?status=all&page=1&limit=$_pageSize',
        '/products?page=1&limit=$_pageSize',
        '/vendor/products?page=1&limit=$_pageSize',
        '/admin/products/pending?limit=$_pageSize',
        '/admin/products/approved?limit=$_pageSize',
      ];

      final responses = await Future.wait(
        endpointsToQuery.map((ep) => ApiService.get(ep).catchError((err) {
          debugPrint('⚠️ [PRODUCTS API] Error on $ep: $err');
          return null;
        })),
      );

      for (int i = 0; i < responses.length; i++) {
        final res = responses[i];
        final ep = endpointsToQuery[i];
        if (res != null && _isSuccessfulResponse(res)) {
          final decoded = jsonDecode(res.body);
          if (decoded is Map) {
            for (final metaKey in ['total', 'totalProducts', 'count', 'totalCount', 'totalDocs']) {
              if (decoded.containsKey(metaKey) && decoded[metaKey] != null) {
                final parsedMeta = int.tryParse(decoded[metaKey].toString());
                if (parsedMeta != null && (extractedTotal == null || parsedMeta > extractedTotal!)) {
                  extractedTotal = parsedMeta;
                }
              }
            }
            for (final soldKey in ['totalSold', 'totalUnitsSold', 'productsSold', 'volumeSold', 'unitsSold']) {
              if (decoded.containsKey(soldKey) && decoded[soldKey] != null) {
                final parsedSold = int.tryParse(decoded[soldKey].toString());
                if (parsedSold != null && parsedSold > 0) {
                  serverTotalSold = parsedSold;
                }
              }
            }
            final tPages = int.tryParse(decoded['totalPages']?.toString() ?? '1') ?? 1;
            if (tPages > _totalPages) _totalPages = tPages;
          }

          final list = _extractRawProductList(decoded);
          // Mark items from pending endpoint explicitly as inactive/pending
          if (ep.contains('pending')) {
            for (final item in list) {
              if (item is Map) {
                item['isActive'] = false;
                item['approvalStatus'] = 'pending';
                item['status'] = 'pending';
              }
            }
          }
          addProductsIfNew(list, ep);
        }
      }

      List<ProductModel> parsed = initialRawProducts
          .whereType<Map>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      // Apply any local SharedPreferences toggles
      try {
        final prefs = await SharedPreferences.getInstance();
        final localDisabled = (prefs.getStringList(_disabledKey) ?? [])
            .map((e) => ProductModel.normalizeId(e))
            .toSet();
        final localActive = (prefs.getStringList(_activeKey) ?? [])
            .map((e) => ProductModel.normalizeId(e))
            .toSet();

        if (localDisabled.isNotEmpty || localActive.isNotEmpty) {
          parsed = parsed.map((p) {
            final cleanId = ProductModel.normalizeId(p.id);
            if (localDisabled.contains(cleanId)) return p.copyWith(isActive: false);
            if (localActive.contains(cleanId)) return p.copyWith(isActive: true);
            return p;
          }).toList();
        }
      } catch (_) {}

      if (parsed.isNotEmpty) {
        state = parsed;
        serverTotalCount = (extractedTotal != null && extractedTotal! > state.length)
            ? extractedTotal!
            : state.length;
      }
      final activeCount = state.where((p) => p.isActive).length;
      final inactiveCount = state.where((p) => !p.isActive).length;
      debugPrint('✅ [PRODUCTS API] INITIAL LOAD DONE: Loaded ${state.length} products ($activeCount active, $inactiveCount inactive | serverTotalCount: $serverTotalCount, serverTotalSold: $serverTotalSold)');
    } catch (e) {
      debugPrint('❌ [PRODUCTS API] EXCEPTION in loadProducts: $e');
    } finally {
      _isLoading = false;
      _ref?.read(isProductsLoadingProvider.notifier).state = false;
    }
  }

  /// Progressive step-by-step lazy loading as user scrolls
  Future<void> loadMoreProducts() async {
    if (_isFetchingMore || !_hasMore || _isLoading) return;

    _isFetchingMore = true;
    _ref?.read(isProductsFetchingMoreProvider.notifier).state = true;
    final nextPage = _currentPage + 1;
    debugPrint('🔄 [PRODUCTS API] Lazy loading page $nextPage...');

    try {
      final endpoints = [
        '/products?page=$nextPage&limit=20',
        '/vendor/products?page=$nextPage&limit=20',
        '/admin/products/pending?page=$nextPage&limit=20',
      ];

      final responses = await Future.wait(
        endpoints.map((ep) => ApiService.get(ep).catchError((_) => null)),
      );

      final existingIds = state.map((p) => ProductModel.normalizeId(p.id)).toSet();
      final List<ProductModel> newItems = [];

      for (int i = 0; i < responses.length; i++) {
        final res = responses[i];
        final ep = endpoints[i];
        if (res != null && _isSuccessfulResponse(res)) {
          final decoded = jsonDecode(res.body);
          final list = _extractRawProductList(decoded);
          for (final item in list) {
            if (item is Map) {
              final map = Map<String, dynamic>.from(item);
              if (ep.contains('pending')) {
                map['isActive'] = false;
                map['approvalStatus'] = 'pending';
                map['status'] = 'pending';
              }
              final prod = ProductModel.fromJson(map);
              final cleanId = ProductModel.normalizeId(prod.id);
              if (!existingIds.contains(cleanId)) {
                newItems.add(prod);
                existingIds.add(cleanId);
              }
            }
          }
        }
      }

      if (newItems.isEmpty) {
        _hasMore = false;
        debugPrint('🏁 [PRODUCTS API] No more new products on page $nextPage.');
      } else {
        _currentPage = nextPage;
        state = [...state, ...newItems];
        debugPrint('✅ [PRODUCTS API] Appended ${newItems.length} new products (Total in state: ${state.length})');
      }
    } catch (e) {
      debugPrint('⚠️ [PRODUCTS API] Error during loadMoreProducts: $e');
    } finally {
      _isFetchingMore = false;
      _ref?.read(isProductsFetchingMoreProvider.notifier).state = false;
    }
  }

  Future<bool> addProduct(ProductModel product) async {
    // Optimistically prepend to state
    state = [product, ...state];

    try {
      final body = product.toJson();
      var response = await ApiService.post('/admin/products', body: body);
      if (!(_isSuccessfulResponse(response))) {
        response = await ApiService.post('/products', body: body);
      }

      if (_isSuccessfulResponse(response)) {
        final decoded = jsonDecode(response.body);
        Map<String, dynamic>? createdData;
        if (decoded is Map<String, dynamic>) {
          if (decoded['product'] is Map<String, dynamic>) {
            createdData = decoded['product'];
          } else if (decoded['data'] is Map<String, dynamic>) {
            createdData = decoded['data'];
          } else if (decoded.containsKey('_id') || decoded.containsKey('id')) {
            createdData = decoded;
          }
        }

        if (createdData != null) {
          final serverProduct = ProductModel.fromJson(createdData);
          state = [
            for (final p in state)
              if (p.id == product.id) serverProduct else p,
          ];
        }
        debugPrint('--- Successfully created product on backend: ${product.name}');
        loadProducts(force: true);
        return true;
      } else {
        debugPrint('Backend create product returned status: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      debugPrint('Error creating product on backend: $e');
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel updated) async {
    final cleanId = ProductModel.normalizeId(updated.id);
    final previousState = state;
    // Optimistic update
    state = [
      for (final p in state)
        if (ProductModel.normalizeId(p.id) == cleanId) updated else p,
    ];

    try {
      final body = updated.toJson();
      var response = await ApiService.put('/products/$cleanId', body: body);
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/products/$cleanId', body: body);
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/products/$cleanId', body: body);
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/admin/products/$cleanId', body: body);
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint('--- Successfully updated product $cleanId on backend');
        loadProducts(force: true);
        return true;
      } else {
        debugPrint('Backend update product returned status: ${response.statusCode}');
        state = previousState;
        return false;
      }
    } catch (e) {
      debugPrint('Error updating product on backend: $e');
      state = previousState;
      return false;
    }
  }

  Future<({bool success, String message})> toggleProductActive(String id) async {
    final cleanId = ProductModel.normalizeId(id);
    final productIndex = state.indexWhere((p) => ProductModel.normalizeId(p.id) == cleanId);
    if (productIndex == -1) {
      debugPrint('--- Toggle failed: Product ID "$cleanId" not found in current state');
      return (success: false, message: 'Product ID "$cleanId" not found in state');
    }

    final currentProduct = state[productIndex];
    final newActiveState = !currentProduct.isActive;

    // 1. Optimistic UI update so user immediately sees change
    state = [
      for (final p in state)
        if (ProductModel.normalizeId(p.id) == cleanId) p.copyWith(isActive: newActiveState) else p,
    ];

    // 2. Dispatch to backend across candidate endpoints sequentially
    bool backendSuccess = false;
    dynamic lastResponse;
    String matchedCandidate = '';

    try {
      final statusString = newActiveState ? 'active' : 'disabled';
      final visibilityString = newActiveState ? 'visible' : 'hidden';

      final Map<String, dynamic> bodyWithStatus = {
        'isActive': newActiveState,
        'status': statusString,
        'visibility': visibilityString,
        'disabled': !newActiveState,
        'isLive': newActiveState,
        'isHidden': !newActiveState,
        'enabled': newActiveState,
      };

      final Map<String, dynamic> fullModelBody = {
        ...currentProduct.copyWith(isActive: newActiveState).toJson(),
        ...bodyWithStatus,
      };

      // Candidates strictly based on yep_flutter_docs (1).md & standard Express/Mongoose routes:
      // Candidate 1: PUT /api/products/:id (Official doc line 552: standard update product in MongoDB)
      // Candidate 2: PATCH /api/admin/products/:id/toggle-status (Official doc line 563: with status body)
      // Candidate 3: PATCH /api/products/:id (with status body)
      // Candidate 4: PATCH /api/admin/products/:id (with status body)
      // Candidate 5: PUT /api/admin/products/:id (with full model body)
      // Candidate 6: PATCH /api/admin/products/:id/status (with status body)
      // Candidate 7: PUT /api/admin/products/:id/status (with status body)
      // Candidate 8: PATCH /api/products/:id/toggle-status (with status body)
      // Candidate 9: PATCH /api/admin/products/:id/toggle-status (toggle flag only)
      final candidates = <Future<dynamic> Function()>[
        () => ApiService.put('/products/$cleanId', body: fullModelBody),
        () => ApiService.patch('/admin/products/$cleanId/toggle-status', body: bodyWithStatus),
        () => ApiService.patch('/products/$cleanId', body: bodyWithStatus),
        () => ApiService.patch('/admin/products/$cleanId', body: bodyWithStatus),
        () => ApiService.put('/admin/products/$cleanId', body: fullModelBody),
        () => ApiService.patch('/admin/products/$cleanId/status', body: {'status': statusString, 'isActive': newActiveState}),
        () => ApiService.put('/admin/products/$cleanId/status', body: {'status': statusString, 'isActive': newActiveState}),
        () => ApiService.patch('/products/$cleanId/toggle-status', body: bodyWithStatus),
        () => ApiService.patch('/admin/products/$cleanId/toggle-status', body: {'isActive': newActiveState}),
        () => ApiService.patch('/admin/products/$cleanId/toggle-status'),
      ];

      for (int i = 0; i < candidates.length; i++) {
        try {
          final res = await candidates[i]();
          lastResponse = res;
          final preview = res.body.toString().length > 120 ? res.body.toString().substring(0, 120) : res.body.toString();
          debugPrint('--- [TOGGLE TRY #$i] Status: ${res.statusCode}, Body: $preview');
          if (_isSuccessfulResponse(res)) {
            backendSuccess = true;
            matchedCandidate = 'Candidate #$i (HTTP ${res.statusCode})';
            break;
          }
        } catch (err) {
          debugPrint('--- [TOGGLE TRY #$i] Exception: $err');
        }
      }

      if (backendSuccess) {
        // Clean up any stale local preference overrides
        try {
          final prefs = await SharedPreferences.getInstance();
          final localDisabled = (prefs.getStringList(_disabledKey) ?? []).map((e) => ProductModel.normalizeId(e)).toSet();
          final localActive = (prefs.getStringList(_activeKey) ?? []).map((e) => ProductModel.normalizeId(e)).toSet();
          localDisabled.remove(cleanId);
          localActive.remove(cleanId);
          await prefs.setStringList(_disabledKey, localDisabled.toList());
          await prefs.setStringList(_activeKey, localActive.toList());
        } catch (_) {}

        debugPrint('--- [TOGGLE SUCCESS] Product $cleanId synced via $matchedCandidate');
        // Refresh products list in background to sync with real MongoDB state
        loadProducts(force: true);
        return (success: true, message: 'Status updated on server');
      } else {
        // Revert optimistic update
        state = [
          for (final p in state)
            if (ProductModel.normalizeId(p.id) == cleanId) currentProduct else p,
        ];
        String errSnippet = 'Server did not accept request';
        if (lastResponse != null) {
          errSnippet = 'HTTP ${lastResponse.statusCode}: ${lastResponse.body.toString().length > 60 ? lastResponse.body.toString().substring(0, 60) : lastResponse.body}';
        }
        debugPrint('--- [TOGGLE FAILED] $errSnippet');
        return (success: false, message: errSnippet);
      }
    } catch (e) {
      // Revert optimistic update on exception
      state = [
        for (final p in state)
          if (ProductModel.normalizeId(p.id) == cleanId) currentProduct else p,
      ];
      debugPrint('Error dispatching product toggle to backend: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> deleteProduct(String id) async {
    final cleanId = ProductModel.normalizeId(id);
    if (cleanId.isEmpty) {
      return (success: false, message: 'Invalid product ID');
    }

    final productIndex = state.indexWhere((p) => ProductModel.normalizeId(p.id) == cleanId);
    final previousProduct = productIndex != -1 ? state[productIndex] : null;
    final previousState = state;

    // Optimistic removal so UI immediately responds
    state = state.where((p) => ProductModel.normalizeId(p.id) != cleanId).toList();

    bool backendSuccess = false;
    String serverMessage = 'Failed to delete product from server';
    dynamic lastResponse;

    // Candidates per yep_flutter_docs (1).md line 553 & 562:
    // 1. DELETE /api/products/:id (standard product delete)
    // 2. DELETE /api/admin/products/:id (admin product delete)
    // 3. POST   /api/products/:id/delete
    // 4. POST   /api/admin/products/:id/delete
    // 5. DELETE /api/admin/products/delete/:id
    final candidates = <Future<dynamic> Function()>[
      () => ApiService.delete('/products/$cleanId'),
      () => ApiService.delete('/admin/products/$cleanId'),
      () => ApiService.post('/products/$cleanId/delete'),
      () => ApiService.post('/admin/products/$cleanId/delete'),
      () => ApiService.delete('/admin/products/delete/$cleanId'),
      () => ApiService.delete('/products/delete/$cleanId'),
    ];

    for (int i = 0; i < candidates.length; i++) {
      try {
        final res = await candidates[i]();
        lastResponse = res;
        final bodyStr = res.body?.toString() ?? '';
        final preview = bodyStr.length > 80 ? bodyStr.substring(0, 80) : bodyStr;
        debugPrint('--- [DELETE TRY #$i] Status: ${res.statusCode}, Body: $preview');

        if (_isSuccessfulResponse(res)) {
          backendSuccess = true;
          serverMessage = 'Product permanently deleted';
          break;
        } else if (res.statusCode == 401 || res.statusCode == 403) {
          serverMessage = 'Unauthorized (HTTP ${res.statusCode}): Please login as admin';
        } else {
          try {
            final json = jsonDecode(bodyStr);
            if (json is Map && json['message'] != null) {
              serverMessage = json['message'].toString();
            }
          } catch (_) {}
        }
      } catch (err) {
        debugPrint('--- [DELETE TRY #$i] Exception: $err');
      }
    }

    if (backendSuccess) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final localDisabled = (prefs.getStringList(_disabledKey) ?? []).map((e) => ProductModel.normalizeId(e)).toSet();
        final localActive = (prefs.getStringList(_activeKey) ?? []).map((e) => ProductModel.normalizeId(e)).toSet();
        localDisabled.remove(cleanId);
        localActive.remove(cleanId);
        await prefs.setStringList(_disabledKey, localDisabled.toList());
        await prefs.setStringList(_activeKey, localActive.toList());
      } catch (_) {}

      // Re-fetch products from server to confirm deletion in MongoDB
      loadProducts(force: true);
      return (success: true, message: serverMessage);
    } else {
      // Revert optimistic removal
      state = previousState;
      if (lastResponse != null && (serverMessage.isEmpty || serverMessage == 'Failed to delete product from server')) {
        serverMessage = 'HTTP ${lastResponse.statusCode}: ${lastResponse.body.toString().length > 60 ? lastResponse.body.toString().substring(0, 60) : lastResponse.body}';
      }
      return (success: false, message: serverMessage);
    }
  }
}

final isProductsLoadingProvider = StateProvider<bool>((ref) => false);
final isProductsFetchingMoreProvider = StateProvider<bool>((ref) => false);

final productsProvider = StateNotifierProvider<ProductsNotifier, List<ProductModel>>((ref) {
  return ProductsNotifier(ref);
});

final totalProductsCountProvider = Provider<int>((ref) {
  // 1. Directly watch the live products fetched from the backend API
  final products = ref.watch(productsProvider);
  final notifier = ref.watch(productsProvider.notifier);
  final stats = ref.watch(dashboardStatsProvider).valueOrNull;

  int count;
  String reason;

  if (products.isNotEmpty) {
    if (notifier.serverTotalCount > products.length) {
      count = notifier.serverTotalCount;
      reason = 'notifier.serverTotalCount (${notifier.serverTotalCount}) > products.length (${products.length})';
    } else {
      count = products.length;
      reason = 'products.length (${products.length})';
    }
  } else if (notifier.serverTotalCount > 0) {
    count = notifier.serverTotalCount;
    reason = 'notifier.serverTotalCount (${notifier.serverTotalCount})';
  } else if (stats != null && stats.totalProducts > 0) {
    count = stats.totalProducts;
    reason = 'stats.totalProducts (${stats.totalProducts})';
  } else {
    count = products.isNotEmpty ? products.length : 0;
    reason = 'products.length (${products.length}) fallback';
  }

  debugPrint('📊 [TOTAL PRODUCTS PROVIDER] = $count (Reason: $reason, productsInState: ${products.length}, serverTotal: ${notifier.serverTotalCount}, statsTotal: ${stats?.totalProducts})');
  return count;
});

final totalSoldProductsCountProvider = Provider<int>((ref) {
  final notifier = ref.watch(productsProvider.notifier);
  final products = ref.watch(productsProvider);
  final stats = ref.watch(dashboardStatsProvider).valueOrNull;
  final orders = ref.watch(ordersProvider).valueOrNull ?? [];

  int calculatedSold = 0;
  for (final o in orders) {
    if (o.status != OrderStatus.cancelled && o.status != OrderStatus.failed) {
      if (o.items.isNotEmpty) {
        calculatedSold += o.items.fold<int>(0, (s, i) => s + (i.quantity > 0 ? i.quantity : 1));
      } else if (o.itemCount > 0) {
        calculatedSold += o.itemCount;
      } else {
        calculatedSold += 1;
      }
    }
  }

  int sumFromProducts = 0;
  for (final p in products) {
    if (p.soldCount > 0) {
      sumFromProducts += p.soldCount;
    }
  }

  int count;
  String reason;

  // 1. Direct server totalSold from products API metadata (as seen in /products response)
  if (notifier.serverTotalSold != null) {
    count = notifier.serverTotalSold!;
    reason = 'notifier.serverTotalSold ($count)';
  } else if (calculatedSold > 0) {
    // 2. Real calculated sold units from non-cancelled orders
    count = calculatedSold;
    reason = 'calculatedSold from orders ($calculatedSold)';
  } else if (sumFromProducts > 0) {
    // 3. Sum of sold counts from catalog products
    count = sumFromProducts;
    reason = 'sumFromProducts ($sumFromProducts)';
  } else if (stats != null && stats.totalSold > 0) {
    // 4. Total sold from dashboard stats
    count = stats.totalSold;
    reason = 'stats.totalSold (${stats.totalSold})';
  } else if (stats != null && stats.totalOrders > 0) {
    // 5. Total orders from stats
    count = stats.totalOrders;
    reason = 'stats.totalOrders (${stats.totalOrders})';
  } else if (orders.isNotEmpty) {
    count = calculatedSold;
    reason = 'orders in state ($calculatedSold)';
  } else {
    count = 0;
    reason = 'Default 0 (no sold data)';
  }

  debugPrint('💰 [TOTAL SOLD PROVIDER] = $count (Reason: $reason, notifier.serverTotalSold: ${notifier.serverTotalSold}, sumFromProducts: $sumFromProducts, ordersInState: ${orders.length}, calculatedSold: $calculatedSold, stats.totalSold: ${stats?.totalSold}, stats.totalOrders: ${stats?.totalOrders})');
  return count;
});

final outOfStockProductsCountProvider = Provider<int>((ref) {
  final products = ref.watch(productsProvider);
  return products.where((p) => p.stock <= 0).length;
});
