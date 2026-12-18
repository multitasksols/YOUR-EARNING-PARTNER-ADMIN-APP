import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/inbox/models/inbox_model.dart';
import 'package:yep_admin/YepAdmin/services/inbox_service.dart';

final userApprovalsLoadingProvider = StateProvider<bool>((ref) => false);
final inboxNotificationsLoadingProvider = StateProvider<bool>((ref) => false);

class UserApprovalsNotifier extends StateNotifier<List<UserApprovalModel>> {
  final Ref _ref;

  UserApprovalsNotifier(this._ref) : super([]) {
    Future.microtask(() => fetchApprovals());
  }

  Future<void> fetchApprovals({bool force = false}) async {
    _ref.read(userApprovalsLoadingProvider.notifier).state = true;
    try {
      final approvals = await InboxService.fetchPendingApprovals();
      state = approvals;
    } catch (e) {
      debugPrint('Error loading approvals from backend: $e');
    } finally {
      _ref.read(userApprovalsLoadingProvider.notifier).state = false;
    }
  }

  Future<bool> approveUser(String id) async {
    // Optimistic state update
    state = [
      for (final app in state)
        if (app.id == id)
          app.copyWith(status: UserApplicationStatus.approved)
        else
          app
    ];

    // Backend sync
    final success = await InboxService.approveUserApplication(id);
    return success;
  }

  Future<bool> rejectUser(String id, String reason) async {
    // Optimistic state update
    state = [
      for (final app in state)
        if (app.id == id)
          app.copyWith(
            status: UserApplicationStatus.rejected,
            rejectionReason: reason,
          )
        else
          app
    ];

    // Backend sync
    final success = await InboxService.rejectUserApplication(id, reason);
    return success;
  }

  void clearPending() {
    state = state
        .where((app) => app.status != UserApplicationStatus.pending)
        .toList();
  }
}

class InboxNotificationsNotifier
    extends StateNotifier<List<InboxNotificationModel>> {
  final Ref _ref;

  InboxNotificationsNotifier(this._ref) : super(InboxService.defaultNotifications) {
    Future.microtask(() => fetchNotifications());
  }

  Future<void> fetchNotifications({bool force = false}) async {
    _ref.read(inboxNotificationsLoadingProvider.notifier).state = true;
    try {
      final notifs = await InboxService.fetchNotifications();
      if (notifs.isNotEmpty) {
        state = notifs;
      } else if (state.isEmpty) {
        state = InboxService.defaultNotifications;
      }
    } catch (e) {
      debugPrint('Error loading notifications from backend: $e');
      if (state.isEmpty) {
        state = InboxService.defaultNotifications;
      }
    } finally {
      _ref.read(inboxNotificationsLoadingProvider.notifier).state = false;
    }
  }

  Future<void> markAsRead(String id) async {
    state = [
      for (final notif in state)
        if (notif.id == id) notif.copyWith(isRead: true) else notif
    ];
    await InboxService.markNotificationAsRead(id);
  }

  Future<void> markAllAsRead() async {
    final unreadList = state.where((n) => !n.isRead).toList();
    state = [for (final notif in state) notif.copyWith(isRead: true)];
    await InboxService.markAllNotificationsAsRead();
    // Also trigger individual mark as read for each unread notification to ensure backend sync
    for (final notif in unreadList) {
      InboxService.markNotificationAsRead(notif.id).catchError((_) => false);
    }
  }

  Future<void> removeNotification(String id) async {
    state = state.where((n) => n.id != id).toList();
    await InboxService.deleteNotification(id);
  }

  void addNotification(InboxNotificationModel notif) {
    if (state.any((n) => n.id == notif.id)) return;
    state = [notif, ...state];
  }
}

final userApprovalsProvider =
    StateNotifierProvider<UserApprovalsNotifier, List<UserApprovalModel>>(
        (ref) {
  return UserApprovalsNotifier(ref);
});

final inboxNotificationsProvider = StateNotifierProvider<
    InboxNotificationsNotifier, List<InboxNotificationModel>>((ref) {
  return InboxNotificationsNotifier(ref);
});

final pendingApprovalsCountProvider = Provider<int>((ref) {
  final approvals = ref.watch(userApprovalsProvider);
  return approvals
      .where((a) => a.status == UserApplicationStatus.pending)
      .length;
});

final unreadNotificationsCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(inboxNotificationsProvider);
  return notifs.where((n) => !n.isRead).length;
});
