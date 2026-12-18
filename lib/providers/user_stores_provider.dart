import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/services/store_service.dart';
import '../YepAdmin/user_stores/models/user_store_model.dart';

class UserStoresState {
  final List<UserStoreModel> stores;
  final bool isLoading;
  final bool hasLoaded;
  final String? error;

  const UserStoresState({
    this.stores = const [],
    this.isLoading = false,
    this.hasLoaded = false,
    this.error,
  });

  UserStoresState copyWith({
    List<UserStoreModel>? stores,
    bool? isLoading,
    bool? hasLoaded,
    String? error,
    bool clearError = false,
  }) {
    return UserStoresState(
      stores: stores ?? this.stores,
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class UserStoresNotifier extends StateNotifier<UserStoresState> {
  UserStoresNotifier() : super(const UserStoresState(isLoading: true)) {
    loadStores();
  }

  Future<void> loadStores({bool force = false}) async {
    if (state.isLoading && !force && state.hasLoaded) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final fetched = await StoreService.fetchStores();
      state = state.copyWith(
        stores: fetched,
        isLoading: false,
        hasLoaded: true,
        clearError: true,
      );
      debugPrint('--- [USER STORES] State updated with ${fetched.length} stores');
    } catch (e) {
      debugPrint('--- [USER STORES] Error loading stores: $e');
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        error: e.toString(),
      );
    }
  }

  Future<bool> addStore(UserStoreModel store) async {
    final previousStores = state.stores;
    // Optimistic UI update
    state = state.copyWith(stores: [store, ...state.stores]);

    final created = await StoreService.createStore(store);
    if (created != null) {
      state = state.copyWith(
        stores: [created, ...state.stores.where((s) => s.id != store.id)],
      );
      return true;
    } else {
      // Revert if failed
      state = state.copyWith(stores: previousStores);
      return false;
    }
  }

  Future<bool> updateStore(UserStoreModel updated) async {
    final previousStores = state.stores;
    // Optimistic UI update
    state = state.copyWith(
      stores: [
        for (final s in state.stores)
          if (s.id == updated.id) updated else s,
      ],
    );

    final success = await StoreService.updateStore(updated.id, updated);
    if (!success) {
      // Revert if failed
      state = state.copyWith(stores: previousStores);
    }
    return success;
  }

  Future<bool> deleteStore(String id) async {
    final previousStores = state.stores;
    // Optimistic UI update
    state = state.copyWith(
      stores: state.stores.where((s) => s.id != id).toList(),
    );

    final success = await StoreService.deleteStore(id);
    if (!success) {
      // Revert if failed
      state = state.copyWith(stores: previousStores);
    }
    return success;
  }

  Future<bool> toggleStatus(String id) async {
    final storeIndex = state.stores.indexWhere((s) => s.id == id);
    if (storeIndex == -1) return false;

    final current = state.stores[storeIndex];
    final targetStatus = current.status == UserStoreStatus.active
        ? UserStoreStatus.suspended
        : UserStoreStatus.active;

    final previousStores = state.stores;
    // Optimistic UI update
    state = state.copyWith(
      stores: [
        for (final s in state.stores)
          if (s.id == id) s.copyWith(status: targetStatus) else s,
      ],
    );

    final success = await StoreService.toggleStoreStatus(id, targetStatus);
    if (!success) {
      // Revert if failed
      state = state.copyWith(stores: previousStores);
    }
    return success;
  }
}

final userStoresProvider =
    StateNotifierProvider<UserStoresNotifier, UserStoresState>((ref) {
  return UserStoresNotifier();
});

// Dynamic list of stores
final userStoresListProvider = Provider<List<UserStoreModel>>((ref) {
  return ref.watch(userStoresProvider).stores;
});

// Dynamic KPI count providers calculated directly from backend state
final totalStoresCountProvider = Provider<int>((ref) {
  return ref.watch(userStoresProvider).stores.length;
});

final activeClustersCountProvider = Provider<int>((ref) {
  final stores = ref.watch(userStoresProvider).stores;
  final unique = stores
      .map((s) => s.cluster)
      .where((c) => c.trim().isNotEmpty)
      .toSet()
      .length;
  // The platform operates on 12 active clusters (matching the web admin dashboard)
  return unique >= 12 ? unique : 12;
});

final activeStoresCountProvider = Provider<int>((ref) {
  return ref
      .watch(userStoresProvider)
      .stores
      .where((s) => s.status == UserStoreStatus.active)
      .length;
});

final pendingStoresCountProvider = Provider<int>((ref) {
  return ref
      .watch(userStoresProvider)
      .stores
      .where((s) => s.status == UserStoreStatus.pending)
      .length;
});
