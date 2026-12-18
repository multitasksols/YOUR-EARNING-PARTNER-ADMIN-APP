import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/category_approvals/models/category_approval_model.dart';
import '../YepAdmin/services/category_service.dart';
import 'categories_provider.dart';

class CategoryApprovalsNotifier extends StateNotifier<List<CategoryApprovalModel>> {
  final Ref _ref;

  CategoryApprovalsNotifier(this._ref) : super([]) {
    fetchPendingApprovals();
  }

  Future<void> fetchPendingApprovals() async {
    final approvals = await CategoryService.fetchPendingCategoryApprovals();
    state = approvals;
  }

  Future<bool> approveRequest(String id) async {
    final success = await CategoryService.approveCategoryRequest(id);
    
    if (success) {
      final target = state.firstWhere((r) => r.id == id, orElse: () => state.first);

      // Inject the newly approved category into categoriesProvider
      _ref.read(categoriesProvider.notifier).addCategory(
            name: target.requestedCategoryName,
            domain: target.proposedDomain,
            icon: target.icon,
            iconColor: target.iconColor,
          );

      // Remove from pending review queue
      state = state.where((r) => r.id != id).toList();
      return true;
    }
    return false;
  }

  Future<bool> rejectRequest(String id, String reason) async {
    final success = await CategoryService.rejectCategoryRequest(id, reason);
    if (success) {
      state = state.where((r) => r.id != id).toList();
      return true;
    }
    return false;
  }

  void clearAll() {
    state = [];
  }
}

final categoryApprovalsProvider =
    StateNotifierProvider<CategoryApprovalsNotifier, List<CategoryApprovalModel>>((ref) {
  return CategoryApprovalsNotifier(ref);
});

final pendingCategoryApprovalsCountProvider = Provider<int>((ref) {
  final list = ref.watch(categoryApprovalsProvider);
  return list.where((r) => r.status == CategoryApprovalStatus.pending).length;
});
