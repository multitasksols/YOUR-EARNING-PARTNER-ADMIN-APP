import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:yep_admin/providers/support_provider.dart';
import '../models/support_ticket_model.dart';

class TicketChatSheet extends ConsumerStatefulWidget {
  final SupportTicketModel ticket;

  const TicketChatSheet({
    super.key,
    required this.ticket,
  });

  @override
  ConsumerState<TicketChatSheet> createState() => _TicketChatSheetState();
}

class _TicketChatSheetState extends ConsumerState<TicketChatSheet> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(supportTicketsProvider.notifier).markAsRead(widget.ticket.id);
      ref.read(supportTicketsProvider.notifier).fetchThreadMessages(
            ticketId: widget.ticket.id,
            isQuery: widget.ticket.isQuery,
          );
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    final success = await ref.read(supportTicketsProvider.notifier).sendMessage(
          ticketId: widget.ticket.id,
          text: text,
          sender: MessageSender.admin,
          isQuery: widget.ticket.isQuery,
        );

    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save message to server. Please try again.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _changeStatus(TicketStatus newStatus) {
    ref.read(supportTicketsProvider.notifier).updateTicketStatus(
          widget.ticket.id,
          newStatus,
          isQuery: widget.ticket.isQuery,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ticket status updated to ${newStatus.name.toUpperCase()}'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentTicket = ref
        .watch(supportTicketsProvider)
        .firstWhere((t) => t.id == widget.ticket.id, orElse: () => widget.ticket);

    final timeFormat = DateFormat('hh:mm a');

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFF6366F1),
                  child: currentTicket.isGuest
                      ? const Icon(Icons.person_rounded,
                          color: Colors.white, size: 20)
                      : Text(
                          currentTicket.userInitials,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              currentTicket.userName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            currentTicket.id.length > 8
                                ? '#${currentTicket.id.substring(currentTicket.id.length - 6)}'
                                : currentTicket.id,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        currentTicket.subject,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Status popup menu
                PopupMenuButton<TicketStatus>(
                  initialValue: currentTicket.status,
                  onSelected: _changeStatus,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusBg(currentTicket.status),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          currentTicket.status.name.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _getStatusFg(currentTicket.status),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.arrow_drop_down,
                          size: 16,
                          color: _getStatusFg(currentTicket.status),
                        ),
                      ],
                    ),
                  ),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: TicketStatus.open,
                      child: Text('Set as OPEN'),
                    ),
                    const PopupMenuItem(
                      value: TicketStatus.pending,
                      child: Text('Set as PENDING'),
                    ),
                    const PopupMenuItem(
                      value: TicketStatus.resolved,
                      child: Text('Set as RESOLVED'),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: 'Refresh messages',
                  icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF64748B)),
                  onPressed: () {
                    ref.read(supportTicketsProvider.notifier).fetchThreadMessages(
                          ticketId: widget.ticket.id,
                          isQuery: widget.ticket.isQuery,
                        );
                  },
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.grey),
                ),
              ],
            ),
          ),
          const Divider(height: 16, color: Color(0xFFE2E8F0)),

          // Messages list
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(supportTicketsProvider.notifier).fetchThreadMessages(
                      ticketId: widget.ticket.id,
                      isQuery: widget.ticket.isQuery,
                    );
              },
              child: ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: currentTicket.messages.length,
                itemBuilder: (context, index) {
                final msg = currentTicket.messages[index];
                final isAdmin = msg.sender == MessageSender.admin;

                return Align(
                  alignment:
                      isAdmin ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isAdmin
                          ? const Color(0xFF111827)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isAdmin ? 16 : 4),
                        bottomRight: Radius.circular(isAdmin ? 4 : 16),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: isAdmin
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        if (msg.senderName != null) ...[
                          Text(
                            msg.senderName!,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isAdmin
                                  ? const Color(0xFF94A3B8)
                                  : const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          msg.text,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            color:
                                isAdmin ? Colors.white : const Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              timeFormat.format(msg.timestamp),
                              style: TextStyle(
                                fontSize: 9,
                                color: isAdmin
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade500,
                              ),
                            ),
                            if (isAdmin) ...[
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.done_all_rounded,
                                size: 14,
                                color: Color(0xFF60A5FA),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),

          // Message input bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'Type response to customer...',
                        hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sendMessage,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusBg(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return const Color(0xFFFFE4E6);
      case TicketStatus.pending:
      case TicketStatus.inProgress:
        return const Color(0xFFFEF3C7);
      case TicketStatus.resolved:
        return const Color(0xFFE8F5E9);
      case TicketStatus.closed:
        return const Color(0xFFF1F5F9);
    }
  }

  Color _getStatusFg(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return const Color(0xFFE11D48);
      case TicketStatus.pending:
      case TicketStatus.inProgress:
        return const Color(0xFFD97706);
      case TicketStatus.resolved:
        return const Color(0xFF10B981);
      case TicketStatus.closed:
        return const Color(0xFF64748B);
    }
  }
}
