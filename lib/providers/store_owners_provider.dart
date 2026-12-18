import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:yep_admin/YepAdmin/services/api_service.dart';
import 'package:yep_admin/YepAdmin/store_owners/models/store_owner_model.dart';

class StoreOwnersState {
  final List<StoreOwnerModel> owners;
  final bool isLoading;
  final bool hasLoaded;
  final String? error;

  const StoreOwnersState({
    this.owners = const [],
    this.isLoading = false,
    this.hasLoaded = false,
    this.error,
  });

  StoreOwnersState copyWith({
    List<StoreOwnerModel>? owners,
    bool? isLoading,
    bool? hasLoaded,
    String? error,
    bool clearError = false,
  }) {
    return StoreOwnersState(
      owners: owners ?? this.owners,
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class StoreOwnersNotifier extends StateNotifier<StoreOwnersState> {
  StoreOwnersNotifier() : super(const StoreOwnersState()) {
    loadVendors();
  }

  static bool _isSuccessfulResponse(dynamic res) {
    if (res == null) return false;
    final statusCode = res.statusCode as int;
    if (statusCode < 200 || statusCode >= 300) return false;
    final body = (res.body as String).trim();
    if (body.isEmpty) return true;
    if (body.startsWith('<') ||
        body.contains('<!DOCTYPE') ||
        body.contains('<html')) {
      return false;
    }
    try {
      final json = jsonDecode(body);
      if (json is Map) {
        if (json['success'] == false) return false;
        if (json.containsKey('error') && json['error'] != null) return false;
        final msg = json['message']?.toString().toLowerCase() ?? '';
        if (msg.contains('unauthorized') ||
            msg.contains('forbidden') ||
            msg.contains('token expired')) {
          return false;
        }
      }
    } catch (_) {}
    return true;
  }

  Future<void> loadVendors({bool force = false}) async {
    if (state.isLoading && !force) return;

    state = state.copyWith(
      isLoading: true,
      hasLoaded: state.hasLoaded,
      error: null,
      clearError: true,
    );

    final endpoints = [
      '/admin/vendors?limit=200',
      '/admin/vendors',
      '/users?role=store_owner&limit=200',
      '/users?role=store_owner',
      '/users?limit=200',
      '/users',
      '/stores?limit=200',
      '/stores',
      '/admin/stores?limit=200',
      '/admin/stores',
    ];

    http.Response? lastResponse;
    String? lastError;

    try {
      for (final endpoint in endpoints) {
        final response = await ApiService.get(endpoint);
        lastResponse = response;

        if (!_isSuccessfulResponse(response)) {
          lastError = _responseMessage(response);
          continue;
        }

        final parsedOwners = _parseOwnersResponse(response.body);
        if (parsedOwners != null) {
          state = state.copyWith(
            owners: parsedOwners,
            isLoading: false,
            hasLoaded: true,
            error: null,
            clearError: true,
          );
          debugPrint(
            '--- [STORE OWNERS] Loaded ${parsedOwners.length} owners from $endpoint',
          );
          return;
        }

        lastError = 'The $endpoint response did not contain owner records.';
      }

      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        error: lastError ?? _responseMessage(lastResponse),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        error: e.toString(),
      );
      debugPrint('--- [STORE OWNERS] Error fetching stores: $e');
    }
  }

  List<StoreOwnerModel>? _parseOwnersResponse(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return const [];

    if (trimmed.startsWith('<') ||
        trimmed.contains('<!DOCTYPE') ||
        trimmed.contains('<html')) {
      return null;
    }

    late final dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } catch (_) {
      return null;
    }

    final rawData = _extractOwnerRecords(decoded);
    final owners = rawData
        .whereType<Map>()
        .map(
          (record) =>
              StoreOwnerModel.fromJson(Map<String, dynamic>.from(record)),
        )
        .toList();

    return owners;
  }

  List<dynamic> _extractOwnerRecords(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is! Map) return const [];

    final map = decoded;
    const collectionKeys = [
      'vendors',
      'stores',
      'users',
      'data',
      'docs',
      'items',
      'results',
      'records',
    ];

    for (final key in collectionKeys) {
      final value = map[key];
      if (value is List) return value;
      if (value is Map) {
        final nested = _extractOwnerRecords(value);
        if (nested.isNotEmpty) return nested;
      }
    }

    final looksLikeOwner =
        map.containsKey('_id') ||
        map.containsKey('id') ||
        map.containsKey('storeName') ||
        map.containsKey('name') ||
        map.containsKey('user') ||
        map.containsKey('store') ||
        map.containsKey('vendor');
    return looksLikeOwner ? [map] : const [];
  }

  String _responseMessage(http.Response? response) {
    if (response == null) return 'Unable to connect to the backend.';

    final trimmed = response.body.trim();
    if (trimmed.isEmpty) {
      return 'Backend returned an empty response (HTTP ${response.statusCode}).';
    }

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is Map) {
        final message = decoded['message'] ?? decoded['error'];
        if (message != null) return message.toString();
      }
    } catch (_) {}

    final preview = trimmed.length > 160 ? trimmed.substring(0, 160) : trimmed;
    return 'HTTP ${response.statusCode}: $preview';
  }

  void reset() {
    loadVendors(force: true);
  }

  Future<({bool success, String message})> addVendor(
    StoreOwnerModel newOwner, {
    String? password,
  }) async {
    final previousState = state;
    state = state.copyWith(owners: [newOwner, ...state.owners]);

    try {
      final body = newOwner.toJson();
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      } else {
        body['password'] = '12345678';
      }

      // Candidates: POST /admin/vendors (line 679) or POST /users (line 457)
      var response = await ApiService.post('/admin/vendors', body: body);
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.post('/users', body: body);
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.post('/stores', body: body);
      }

      if (_isSuccessfulResponse(response)) {
        try {
          final decoded = jsonDecode(response.body);
          Map<String, dynamic>? createdJson;
          if (decoded is Map<String, dynamic>) {
            if (decoded['vendor'] is Map<String, dynamic>) {
              createdJson = decoded['vendor'];
            } else if (decoded['user'] is Map<String, dynamic>) {
              createdJson = decoded['user'];
            } else if (decoded['store'] is Map<String, dynamic>) {
              createdJson = decoded['store'];
            } else if (decoded['data'] is Map<String, dynamic>) {
              createdJson = decoded['data'];
            }
          }
          if (createdJson != null) {
            final serverModel = StoreOwnerModel.fromJson(createdJson);
            state = state.copyWith(
              owners: [
                for (final o in state.owners)
                  if (o.id == newOwner.id) serverModel else o,
              ],
            );
          }
        } catch (_) {}
        debugPrint('--- [VENDOR ADD SUCCESS] ${newOwner.name}');
        return (success: true, message: 'Vendor added successfully');
      } else {
        state = previousState;
        final preview = response.body.length > 80
            ? response.body.substring(0, 80)
            : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [VENDOR ADD FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('Error adding vendor to backend: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> addOwner(
    StoreOwnerModel newOwner, {
    String? password,
  }) => addVendor(newOwner, password: password);

  Future<({bool success, String message})> updateVendor(
    StoreOwnerModel updatedOwner,
  ) async {
    final cleanId = StoreOwnerModel.normalizeId(updatedOwner.id);
    final previousState = state;
    state = state.copyWith(
      owners: [
        for (final o in state.owners)
          if (StoreOwnerModel.normalizeId(o.id) == cleanId) updatedOwner else o,
      ],
    );

    try {
      final body = updatedOwner.toJson();
      // Candidates: PUT /admin/vendors/:id (line 681) or PUT /users/:id (line 458)
      var response = await ApiService.put(
        '/admin/vendors/$cleanId',
        body: body,
      );
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/users/$cleanId', body: body);
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/stores/$cleanId', body: body);
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch(
          '/admin/vendors/$cleanId',
          body: body,
        );
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/users/$cleanId', body: body);
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint('--- [VENDOR UPDATE SUCCESS] $cleanId');
        return (success: true, message: 'Vendor updated successfully');
      } else {
        state = previousState;
        final preview = response.body.length > 80
            ? response.body.substring(0, 80)
            : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [VENDOR UPDATE FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('Error updating vendor on backend: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> updateOwner(
    StoreOwnerModel updatedOwner,
  ) => updateVendor(updatedOwner);

  Future<({bool success, String message})> toggleSuspend(String id) async {
    final cleanId = StoreOwnerModel.normalizeId(id);
    final index = state.owners.indexWhere(
      (o) => StoreOwnerModel.normalizeId(o.id) == cleanId,
    );
    if (index == -1) return (success: false, message: 'Vendor not found');

    final current = state.owners[index];
    final targetStatus = current.status == OwnerStatus.suspended
        ? OwnerStatus.active
        : OwnerStatus.suspended;

    return _changeVendorStatus(cleanId, current, targetStatus);
  }

  Future<({bool success, String message})> toggleBlock(String id) async {
    final cleanId = StoreOwnerModel.normalizeId(id);
    final index = state.owners.indexWhere(
      (o) => StoreOwnerModel.normalizeId(o.id) == cleanId,
    );
    if (index == -1) return (success: false, message: 'Vendor not found');

    final current = state.owners[index];
    final targetStatus = current.status == OwnerStatus.blocked
        ? OwnerStatus.active
        : OwnerStatus.blocked;

    return _changeVendorStatus(cleanId, current, targetStatus);
  }

  Future<({bool success, String message})> _changeVendorStatus(
    String cleanId,
    StoreOwnerModel current,
    OwnerStatus targetStatus,
  ) async {
    final previousState = state;
    state = state.copyWith(
      owners: [
        for (final o in state.owners)
          if (StoreOwnerModel.normalizeId(o.id) == cleanId)
            o.copyWith(status: targetStatus)
          else
            o,
      ],
    );

    try {
      final statusString = targetStatus == OwnerStatus.active
          ? 'active'
          : (targetStatus == OwnerStatus.suspended
                ? 'suspended'
                : 'deactivated');
      final isActive = targetStatus == OwnerStatus.active;

      final body = {
        'accountStatus': statusString,
        'status': statusString,
        'isActive': isActive,
      };

      // Candidates based on yep_flutter_docs (1).md:
      // Line 463: PATCH /api/users/:id/account-status
      // Line 462: PATCH /api/users/:id/toggle-status
      // Line 578: PATCH /api/stores/:storeId/toggle
      // Line 681: PUT /api/admin/vendors/:id
      var response = await ApiService.patch(
        '/users/$cleanId/account-status',
        body: body,
      );
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/users/$cleanId/toggle-status');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch('/stores/$cleanId/toggle');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.put('/admin/vendors/$cleanId', body: body);
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.patch(
          '/admin/vendors/$cleanId/status',
          body: body,
        );
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint(
          '--- [VENDOR STATUS SUCCESS] $cleanId is now ${targetStatus.label}',
        );
        return (
          success: true,
          message: 'Status changed to ${targetStatus.label}',
        );
      } else {
        state = previousState;
        final preview = response.body.length > 80
            ? response.body.substring(0, 80)
            : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [VENDOR STATUS FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('Error updating vendor status on backend: $e');
      return (success: false, message: e.toString());
    }
  }

  Future<({bool success, String message})> deleteOwner(String id) async {
    final cleanId = StoreOwnerModel.normalizeId(id);
    final previousState = state;
    state = state.copyWith(
      owners: state.owners
          .where((o) => StoreOwnerModel.normalizeId(o.id) != cleanId)
          .toList(),
    );

    try {
      // Candidates based on yep_flutter_docs (1).md:
      // Line 682: DELETE /api/admin/vendors/:id
      // Line 459: DELETE /api/users/:id
      // Line 460: DELETE /api/users/:id/permanent
      // Line 578: DELETE /api/stores/:id
      var response = await ApiService.delete('/admin/vendors/$cleanId');
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.delete('/users/$cleanId');
      }
      if (!_isSuccessfulResponse(response)) {
        response = await ApiService.delete('/stores/$cleanId');
      }

      if (_isSuccessfulResponse(response)) {
        debugPrint('--- [VENDOR DELETE SUCCESS] $cleanId');
        return (success: true, message: 'Vendor removed from platform');
      } else {
        state = previousState;
        final preview = response.body.length > 80
            ? response.body.substring(0, 80)
            : response.body;
        final msg = 'HTTP ${response.statusCode}: $preview';
        debugPrint('--- [VENDOR DELETE FAILED] $msg');
        return (success: false, message: msg);
      }
    } catch (e) {
      state = previousState;
      debugPrint('Error deleting vendor on backend: $e');
      return (success: false, message: e.toString());
    }
  }
}

final storeOwnersProvider =
    StateNotifierProvider<StoreOwnersNotifier, StoreOwnersState>((ref) {
      return StoreOwnersNotifier();
    });

List<StoreOwnerModel> _ownersFrom(StoreOwnersState state) => state.owners;

final totalOwnersCountProvider = Provider<int>((ref) {
  return _ownersFrom(ref.watch(storeOwnersProvider)).length;
});

final activeOwnersCountProvider = Provider<int>((ref) {
  return _ownersFrom(
    ref.watch(storeOwnersProvider),
  ).where((o) => o.status == OwnerStatus.active).length;
});

final suspendedOwnersCountProvider = Provider<int>((ref) {
  return _ownersFrom(
    ref.watch(storeOwnersProvider),
  ).where((o) => o.status == OwnerStatus.suspended).length;
});

final blockedOwnersCountProvider = Provider<int>((ref) {
  return _ownersFrom(
    ref.watch(storeOwnersProvider),
  ).where((o) => o.status == OwnerStatus.blocked).length;
});

final pendingOwnersCountProvider = Provider<int>((ref) {
  return _ownersFrom(
    ref.watch(storeOwnersProvider),
  ).where((o) => o.status == OwnerStatus.pending).length;
});
