import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/queries/models/user_query_model.dart';
import '../YepAdmin/services/query_service.dart';

final queriesLoadingProvider = StateProvider<bool>((ref) => false);

class UserQueriesNotifier extends StateNotifier<List<UserQueryModel>> {
  final Ref _ref;

  UserQueriesNotifier(this._ref) : super([]) {
    Future.microtask(() => fetchQueries());
  }

  /// Fetches all queries dynamically from the backend
  Future<void> fetchQueries({bool force = false}) async {
    Future.microtask(() {
      _ref.read(queriesLoadingProvider.notifier).state = true;
    });
    try {
      final queries = await QueryService.fetchQueries();
      state = queries;
    } catch (e) {
      debugPrint('Error loading queries from backend: $e');
    } finally {
      Future.microtask(() {
        _ref.read(queriesLoadingProvider.notifier).state = false;
      });
    }
  }

  /// Submits an admin reply to a query on the backend
  Future<bool> replyToQuery(String queryId, String replyText) async {
    // 1. Optimistic update
    state = [
      for (final q in state)
        if (q.id == queryId)
          q.copyWith(
            reply: replyText,
            repliedAt: DateTime.now(),
            status: QueryStatus.inProgress,
          )
        else
          q
    ];

    // 2. Backend sync
    final success = await QueryService.replyQuery(queryId, replyText);

    // 3. Re-sync in background
    fetchQueries();

    return success;
  }

  /// Marks a query as resolved on the backend
  Future<bool> markResolved(String queryId) async {
    // 1. Optimistic update
    state = [
      for (final q in state)
        if (q.id == queryId)
          q.copyWith(status: QueryStatus.resolved)
        else
          q
    ];

    // 2. Backend sync
    final success = await QueryService.resolveQuery(queryId);

    // 3. Re-sync in background
    fetchQueries();

    return success;
  }

  /// Deletes a query from the backend
  Future<bool> deleteQuery(String queryId) async {
    // 1. Optimistic update
    final backup = state;
    state = state.where((q) => q.id != queryId).toList();

    // 2. Backend sync
    final success = await QueryService.deleteQuery(queryId);
    if (!success) {
      // Revert if failed
      state = backup;
    }

    return success;
  }

  void clearAllQueries() {
    state = [];
  }
}

final userQueriesProvider =
    StateNotifierProvider<UserQueriesNotifier, List<UserQueryModel>>((ref) {
  return UserQueriesNotifier(ref);
});

final totalQueriesCountProvider = Provider<int>((ref) {
  return ref.watch(userQueriesProvider).length;
});

final pendingQueriesCountProvider = Provider<int>((ref) {
  final queries = ref.watch(userQueriesProvider);
  return queries.where((q) => q.status == QueryStatus.pending).length;
});

// Backward compatibility alias
final newQueriesCountProvider = Provider<int>((ref) {
  final queries = ref.watch(userQueriesProvider);
  return queries.where((q) => q.status == QueryStatus.pending).length;
});

final storeQueriesCountProvider = Provider<int>((ref) {
  final queries = ref.watch(userQueriesProvider);
  return queries.where((q) => q.type == QueryType.storeRelated).length;
});

final storeRelatedCountProvider = Provider<int>((ref) {
  final queries = ref.watch(userQueriesProvider);
  return queries.where((q) => q.type == QueryType.storeRelated).length;
});

final resolvedQueriesCountProvider = Provider<int>((ref) {
  final queries = ref.watch(userQueriesProvider);
  return queries.where((q) => q.status == QueryStatus.resolved).length;
});
