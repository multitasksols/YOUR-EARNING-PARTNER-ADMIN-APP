import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/services/support_service.dart';
import '../YepAdmin/support/models/support_ticket_model.dart';

final supportLoadingProvider = StateProvider<bool>((ref) => false);

class SupportTicketsNotifier extends StateNotifier<List<SupportTicketModel>> {
  final Ref _ref;

  SupportTicketsNotifier(this._ref) : super([]) {
    fetchTickets();
  }

  Future<void> fetchTickets({bool force = false}) async {
    _ref.read(supportLoadingProvider.notifier).state = true;
    try {
      final tickets = await SupportService.fetchTickets();
      // Merge with current state to preserve already fetched thread message histories!
      final existingMap = {for (final t in state) t.id: t};
      final mergedTickets = tickets.map((newT) {
        final existing = existingMap[newT.id];
        if (existing != null && existing.messages.length > newT.messages.length) {
          return newT.copyWith(messages: existing.messages);
        }
        return newT;
      }).toList();
      state = mergedTickets;
    } catch (e) {
      debugPrint('Error loading support tickets from backend: $e');
    } finally {
      _ref.read(supportLoadingProvider.notifier).state = false;
    }
  }

  /// Fetches the live messages array for a specific ticket / thread from backend
  Future<void> fetchThreadMessages({
    required String ticketId,
    bool isQuery = false,
  }) async {
    try {
      final updatedTicket = await SupportService.fetchTicketDetails(
        ticketId,
        isQuery: isQuery,
      );
      if (updatedTicket != null) {
        state = [
          for (final ticket in state)
            if (ticket.id == ticketId)
              ticket.copyWith(
                messages: updatedTicket.messages.isNotEmpty
                    ? updatedTicket.messages
                    : ticket.messages,
                status: updatedTicket.status,
                unreadCount: updatedTicket.unreadCount,
                subtitlePreview: updatedTicket.subtitlePreview,
                lastMessageAt: updatedTicket.lastMessageAt,
              )
            else
              ticket
        ];
      }
    } catch (e) {
      debugPrint('Error loading thread messages for $ticketId: $e');
    }
  }

  Future<bool> sendMessage({
    required String ticketId,
    required String text,
    required MessageSender sender,
    bool isQuery = false,
  }) async {
    // 1. Optimistic state update
    final tempMsg = SupportMessage(
      id: 'MSG-${DateTime.now().millisecondsSinceEpoch}',
      sender: sender,
      text: text,
      timestamp: DateTime.now(),
      senderName: sender == MessageSender.admin ? 'Admin Desk' : 'User',
    );

    state = [
      for (final ticket in state)
        if (ticket.id == ticketId)
          ticket.copyWith(
            lastMessageAt: DateTime.now(),
            subtitlePreview: text,
            messages: [
              ...ticket.messages,
              tempMsg,
            ],
          )
        else
          ticket
    ];

    // 2. Backend sync
    final success = await SupportService.sendReply(
      ticketId: ticketId,
      text: text,
      isQuery: isQuery,
    );

    // 3. Immediately re-fetch thread from server so real database messages & IDs are in sync
    await fetchThreadMessages(ticketId: ticketId, isQuery: isQuery);

    return success;
  }

  Future<void> updateTicketStatus(
    String ticketId,
    TicketStatus newStatus, {
    bool isQuery = false,
  }) async {
    // 1. Optimistic state update
    state = [
      for (final ticket in state)
        if (ticket.id == ticketId)
          ticket.copyWith(status: newStatus)
        else
          ticket
    ];

    // 2. Backend sync
    await SupportService.updateTicketStatus(
      ticketId: ticketId,
      status: newStatus,
      isQuery: isQuery,
    );
  }

  Future<void> markAsRead(String ticketId) async {
    // 1. Optimistic state update
    state = [
      for (final ticket in state)
        if (ticket.id == ticketId)
          ticket.copyWith(isUnread: false)
        else
          ticket
    ];

    // 2. Backend sync
    await SupportService.markAsRead(ticketId);
  }

  void clearAllTickets() {
    state = [];
  }
}

final supportTicketsProvider =
    StateNotifierProvider<SupportTicketsNotifier, List<SupportTicketModel>>(
        (ref) {
  return SupportTicketsNotifier(ref);
});

final openTicketsCountProvider = Provider<int>((ref) {
  final tickets = ref.watch(supportTicketsProvider);
  return tickets
      .where((t) => t.status == TicketStatus.open || t.status == TicketStatus.pending)
      .length;
});

final urgentTicketsCountProvider = Provider<int>((ref) {
  final tickets = ref.watch(supportTicketsProvider);
  return tickets
      .where((t) => t.priority == TicketPriority.urgent && t.status != TicketStatus.resolved)
      .length;
});
