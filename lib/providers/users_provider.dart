import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/users/models/user_model.dart';
import 'package:yep_admin/YepAdmin/services/user_service.dart';


class UsersNotifier extends StateNotifier<List<UserModel>> {
  UsersNotifier() : super([]) {
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    final users = await UserService.fetchUsers();
    state = users;
  }

  Future<bool> addUser(UserModel user) async {
    final created = await UserService.createUser(user);
    if (created != null) {
      state = [created, ...state];
      return true;
    }
    return false;
  }

  Future<bool> updateUser(UserModel user) async {
    final success = await UserService.updateUser(user.id, user);
    if (success) {
      state = [
        for (final item in state)
          if (item.id == user.id) user else item
      ];
      return true;
    }
    return false;
  }

  Future<bool> deleteUser(String id) async {
    final success = await UserService.deleteUser(id);
    if (success) {
      state = state.where((u) => u.id != id).toList();
      return true;
    }
    return false;
  }

  Future<bool> toggleStatus(String id) async {
    final item = state.firstWhere((u) => u.id == id);
    final newStatus = item.status == UserStatus.active ? UserStatus.suspended : UserStatus.active;
    
    // Some backends have a dedicated route, but here we can try the specific status route, 
    // and if not we can just update the whole model.
    final updatedItem = item.copyWith(status: newStatus);
    final success = await UserService.updateUserStatus(id, newStatus);
    
    // Always update the full model as well to ensure all fields (like the string status) 
    // are fully synced with the backend in case the dedicated route only updates isActive.
    final finalSuccess = await UserService.updateUser(id, updatedItem) || success;
    
    if (finalSuccess) {
      state = [
        for (final user in state)
          if (user.id == id) updatedItem else user
      ];
      return true;
    }
    return false;
  }

  Future<bool> changeRole(String id, UserRole newRole) async {
    final item = state.firstWhere((u) => u.id == id);
    final updatedItem = item.copyWith(role: newRole);
    
    final success = await UserService.updateUser(id, updatedItem);
    if (success) {
      state = [
        for (final user in state)
          if (user.id == id) updatedItem else user
      ];
      return true;
    }
    return false;
  }
}

final usersProvider = StateNotifierProvider<UsersNotifier, List<UserModel>>((ref) {
  return UsersNotifier();
});

// KPI Count Providers
final totalUsersCountProvider = Provider<int>((ref) {
  return ref.watch(usersProvider).length;
});

final pendingUsersCountProvider = Provider<int>((ref) {
  return ref.watch(usersProvider).where((u) => u.status == UserStatus.unverified || u.status == UserStatus.pending).length;
});

final activeUsersCountProvider = Provider<int>((ref) {
  return ref.watch(usersProvider).where((u) => u.status == UserStatus.active).length;
});

final suspendedUsersCountProvider = Provider<int>((ref) {
  return ref.watch(usersProvider).where((u) => u.status == UserStatus.suspended).length;
});

final adminUsersCountProvider = Provider<int>((ref) {
  return ref.watch(usersProvider).where((u) => u.role == UserRole.admin).length;
});

final onlineUsersCountProvider = Provider<int>((ref) {
  return ref.watch(usersProvider).where((u) => u.isOnline).length;
});
