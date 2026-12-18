import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/services/api_service.dart';
import '../YepAdmin/approvals/models/approval_product_model.dart';

class ApprovalsNotifier extends StateNotifier<List<ApprovalProductModel>> {
  ApprovalsNotifier() : super(_initialProducts) {
    loadApprovals();
  }

  static final List<ApprovalProductModel> _initialProducts = [
    // Live catalog items
    ApprovalProductModel(
      id: 'CAT-101',
      name: 'Wireless ANC Headphones Pro',
      sku: 'SKU-ATH-902',
      storeName: 'AudioTech Official',
      vendorRole: 'STORE',
      category: 'Electronics > Audio',
      price: 14500,
      stock: 45,
      submittedDate: DateTime.now().subtract(const Duration(days: 3)),
      status: ApprovalStatus.approved,
      icon: Icons.headphones_outlined,
      iconColor: const Color(0xFF2563EB),
    ),
    ApprovalProductModel(
      id: 'CAT-102',
      name: 'Men Ultra Flex Sneakers',
      sku: 'SKU-SNK-441',
      storeName: 'Urban Wear Co.',
      vendorRole: 'SELLER',
      category: 'Fashion > Footwear',
      price: 6800,
      stock: 120,
      submittedDate: DateTime.now().subtract(const Duration(days: 5)),
      status: ApprovalStatus.approved,
      icon: Icons.snowshoeing_outlined,
      iconColor: const Color(0xFF10B981),
    ),
    ApprovalProductModel(
      id: 'CAT-103',
      name: 'Smart OLED Fitness Watch 4',
      sku: 'SKU-FIT-882',
      storeName: 'Zeeshan Electronics',
      vendorRole: 'STORE',
      category: 'Gadgets > Wearables',
      price: 8500,
      stock: 30,
      submittedDate: DateTime.now().subtract(const Duration(days: 7)),
      status: ApprovalStatus.approved,
      icon: Icons.watch_outlined,
      iconColor: const Color(0xFF8B5CF6),
    ),
  ];

  static bool _isSuccessfulResponse(dynamic res) {
    if (res == null) return false;
    final statusCode = res.statusCode as int;
    if (statusCode < 200 || statusCode >= 300) return false;
    final body = (res.body as String).trim();
    if (body.isEmpty) return true;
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

  static List<ApprovalProductModel> _extractProductList(dynamic res) {
    if (!_isSuccessfulResponse(res)) return [];
    try {
      final decoded = jsonDecode(res.body);
      List<dynamic> rawList = [];
      if (decoded is List) {
        rawList = decoded;
      } else if (decoded is Map) {
        if (decoded['data'] is List) {
          rawList = decoded['data'];
        } else if (decoded['products'] is List) {
          rawList = decoded['products'];
        } else if (decoded['items'] is List) {
          rawList = decoded['items'];
        } else if (decoded['docs'] is List) {
          rawList = decoded['docs'];
        }
      }

      return rawList
          .whereType<Map>()
          .map((e) => ApprovalProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      debugPrint('--- [APPROVALS] Error parsing product list: $e');
      return [];
    }
  }

  Future<void> loadApprovals({bool force = false}) async {
    try {
      debugPrint('--- [APPROVALS] Loading products for review & catalog from backend...');

      // 1. Fetch pending approvals (Official doc line 558: GET /api/admin/products/pending)
      var pendingRes = await ApiService.get('/admin/products/pending');
      if (!_isSuccessfulResponse(pendingRes)) {
        pendingRes = await ApiService.get('/products?approvalStatus=pending&limit=100');
      }

      // 2. Fetch approved / live catalog (Official doc line 559: GET /api/admin/products/approved)
      var approvedRes = await ApiService.get('/admin/products/approved');
      if (!_isSuccessfulResponse(approvedRes)) {
        approvedRes = await ApiService.get('/products?approvalStatus=approved&limit=100');
      }
      if (!_isSuccessfulResponse(approvedRes)) {
        approvedRes = await ApiService.get('/products?limit=100');
      }

      final pendingProducts = _extractProductList(pendingRes);
      final approvedProducts = _extractProductList(approvedRes);

      final Map<String, ApprovalProductModel> map = {};

      // 1. Add real live approved products from backend
      for (final p in approvedProducts) {
        map[p.id] = p.copyWith(status: ApprovalStatus.approved);
      }

      // 2. Add real live pending products from backend
      for (final p in pendingProducts) {
        map[p.id] = p.copyWith(status: ApprovalStatus.pending);
      }

      // 3. Only fall back to seed if backend returned no products and state is empty
      if (map.isEmpty && state.isEmpty) {
        for (final p in _initialProducts) {
          map[p.id] = p;
        }
      }

      state = map.values.toList();
      debugPrint(
        '--- [APPROVALS] Loaded ${state.length} total products '
        '(${pendingProducts.length} pending, ${approvedProducts.length} approved)',
      );
    } catch (e) {
      debugPrint('--- [APPROVALS] Error loading approvals: $e');
    }
  }

  Future<({bool success, String message})> approveProduct(String id) async {
    final cleanId = ApprovalProductModel.normalizeId(id);
    final previousState = state;

    // Optimistic UI update
    state = [
      for (final p in state)
        if (ApprovalProductModel.normalizeId(p.id) == cleanId)
          p.copyWith(status: ApprovalStatus.approved, rejectionReason: null)
        else
          p,
    ];

    try {
      // Official doc line 560: PATCH /api/admin/products/:id/approve
      var response = await ApiService.patch('/admin/products/$cleanId/approve');
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/products/$cleanId/approve');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/products/$cleanId/approve');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/products/$cleanId', body: {'approvalStatus': 'approved'});
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/products/$cleanId', body: {'approvalStatus': 'approved'});
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint('--- [APPROVALS] Product $cleanId approved successfully on backend!');
        return (success: true, message: 'Product approved and published to live catalog');
      } else {
        state = previousState;
        final preview = response.body.length > 80 ? response.body.substring(0, 80) : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [APPROVALS APPROVE FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('--- [APPROVALS] Error approving product: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> rejectProduct(String id, String reason) async {
    final cleanId = ApprovalProductModel.normalizeId(id);
    final previousState = state;

    // Optimistic UI update
    state = [
      for (final p in state)
        if (ApprovalProductModel.normalizeId(p.id) == cleanId)
          p.copyWith(status: ApprovalStatus.rejected, rejectionReason: reason)
        else
          p,
    ];

    try {
      // Official doc line 561: PATCH /api/admin/products/:id/reject
      var response = await ApiService.patch('/admin/products/$cleanId/reject', body: {
        'reason': reason,
        'rejectionReason': reason,
      });
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/products/$cleanId/reject', body: {
          'reason': reason,
          'rejectionReason': reason,
        });
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/products/$cleanId/reject', body: {
          'reason': reason,
          'rejectionReason': reason,
        });
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/products/$cleanId', body: {
          'approvalStatus': 'rejected',
          'rejectionReason': reason,
        });
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint('--- [APPROVALS] Product $cleanId rejected successfully on backend!');
        return (success: true, message: 'Product rejected');
      } else {
        state = previousState;
        final preview = response.body.length > 80 ? response.body.substring(0, 80) : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [APPROVALS REJECT FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('--- [APPROVALS] Error rejecting product: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> toggleStatus(String id) async {
    final cleanId = ApprovalProductModel.normalizeId(id);
    final previousState = state;

    final targetIndex = state.indexWhere((p) => ApprovalProductModel.normalizeId(p.id) == cleanId);
    if (targetIndex == -1) {
      return (success: false, message: 'Product not found');
    }

    final targetProduct = state[targetIndex];
    final newActive = !targetProduct.isActive;

    // Optimistic UI update
    state = [
      for (final p in state)
        if (ApprovalProductModel.normalizeId(p.id) == cleanId)
          p.copyWith(isActive: newActive)
        else
          p,
    ];

    try {
      // Official doc line 564: PATCH /api/admin/products/:id/toggle-status
      var response = await ApiService.patch('/admin/products/$cleanId/toggle-status');
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/products/$cleanId/toggle-status');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/products/$cleanId', body: {'isActive': newActive});
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/products/$cleanId', body: {'isActive': newActive});
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint('--- [APPROVALS] Product $cleanId toggled to active=$newActive successfully!');
        return (
          success: true,
          message: newActive ? 'Product activated and live in catalog' : 'Product deactivated / delisted',
        );
      } else {
        state = previousState;
        final preview = response.body.length > 80 ? response.body.substring(0, 80) : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [APPROVALS TOGGLE STATUS FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('--- [APPROVALS] Error toggling product status: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> deleteProduct(String id) async {
    final cleanId = ApprovalProductModel.normalizeId(id);
    final previousState = state;

    // Optimistic UI update
    state = state.where((p) => ApprovalProductModel.normalizeId(p.id) != cleanId).toList();

    try {
      // Official doc line 563: DELETE /api/admin/products/:id
      var response = await ApiService.delete('/admin/products/$cleanId');
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.delete('/products/$cleanId');
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint('--- [APPROVALS] Product $cleanId deleted successfully on backend!');
        return (success: true, message: 'Product permanently deleted from catalog');
      } else {
        state = previousState;
        final preview = response.body.length > 80 ? response.body.substring(0, 80) : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [APPROVALS DELETE FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('--- [APPROVALS] Error deleting product: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> delistProduct(String id) async {
    return toggleStatus(id);
  }

  void addPendingProduct(ApprovalProductModel product) {
    state = [product, ...state];
  }

  void resetToDemoPending() {
    final sample = ApprovalProductModel(
      id: 'APP-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
      name: 'Leather Minimalist Chrono Watch',
      sku: 'SKU-WCH-771',
      storeName: 'The Summer Style 1',
      vendorRole: 'SELLER',
      category: 'Accessories > Watches',
      price: 5500,
      stock: 25,
      submittedDate: DateTime.now(),
      status: ApprovalStatus.pending,
      icon: Icons.watch_outlined,
      iconColor: const Color(0xFFF59E0B),
      description: 'Handcrafted genuine leather strap wrist watch with Japanese quartz movement.',
      specifications: const {
        'Water Resistance': '30m / 3ATM',
        'Strap Material': 'Genuine Italian Leather',
        'Dial Diameter': '42mm',
      },
    );
    state = [sample, ...state];
  }

  void clearPending() {
    state = state.where((p) => p.status != ApprovalStatus.pending).toList();
  }
}

final approvalsProvider = StateNotifierProvider<ApprovalsNotifier, List<ApprovalProductModel>>((ref) {
  return ApprovalsNotifier();
});

final pendingApprovalsProvider = Provider<List<ApprovalProductModel>>((ref) {
  final list = ref.watch(approvalsProvider);
  return list.where((p) => p.status == ApprovalStatus.pending).toList();
});

final liveCatalogProvider = Provider<List<ApprovalProductModel>>((ref) {
  final list = ref.watch(approvalsProvider);
  return list.where((p) => p.status == ApprovalStatus.approved).toList();
});

final pendingCountProvider = Provider<int>((ref) {
  return ref.watch(pendingApprovalsProvider).length;
});

final liveCatalogCountProvider = Provider<int>((ref) {
  return ref.watch(liveCatalogProvider).length;
});
