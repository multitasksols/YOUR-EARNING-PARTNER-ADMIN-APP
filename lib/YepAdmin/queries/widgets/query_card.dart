import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:yep_admin/providers/queries_provider.dart';
import '../models/user_query_model.dart';
import 'query_detail_sheet.dart';

class QueryCard extends ConsumerWidget {
  final UserQueryModel query;

  const QueryCard({
    super.key,
    required this.query,
  });

  void _openDetailSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => QueryDetailSheet(query: query),
    );
  }

  void _markResolved(BuildContext context, WidgetRef ref) async {
    final success =
        await ref.read(userQueriesProvider.notifier).markResolved(query.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Query marked as RESOLVED'
                : 'Failed to update query status',
          ),
          backgroundColor:
              success ? const Color(0xFF10B981) : Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Query'),
        content: Text(
          'Delete query from "${query.userName}"? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final success =
          await ref.read(userQueriesProvider.notifier).deleteQuery(query.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success ? 'Query deleted' : 'Failed to delete query from server',
            ),
            backgroundColor:
                success ? const Color(0xFF0F172A) : Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormat = DateFormat('MMM dd • hh:mm a');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openDetailSheet(context),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: User Avatar, Name, Email, Phone + Type & Status Badges
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF6366F1),
                    child: Text(
                      query.userInitials,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          query.userName,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          query.userEmail,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (query.phone != null && query.phone!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.phone_rounded,
                                  size: 11, color: Color(0xFF10B981)),
                              const SizedBox(width: 3),
                              Text(
                                query.phone!,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF334155),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Badges Column
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Type Pill (General or Store)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: query.type.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: query.type.color.withOpacity(0.2)),
                        ),
                        child: Text(
                          query.type.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: query.type.color,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Status Pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: query.status.backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: query.status.color.withOpacity(0.25)),
                        ),
                        child: Text(
                          query.status.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: query.status.color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 10),

              // Subject & Concept
              Text(
                query.subject,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              if (query.storeConcept != null &&
                  query.storeConcept!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  'Concept: ${query.storeConcept}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF9333EA),
                  ),
                ),
              ],

              const SizedBox(height: 4),
              // Message preview
              Text(
                query.message,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  height: 1.35,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 10),

              // Bottom Action Bar: Timestamp on left, 3 Website Action buttons on right
              Row(
                children: [
                  Text(
                    dateFormat.format(query.createdAt),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),

                  // 1. View / Reply Icon Button (Blue Eye)
                  IconButton(
                    tooltip: 'View & Reply',
                    icon: const Icon(Icons.visibility_outlined,
                        size: 18, color: Color(0xFF2563EB)),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    onPressed: () => _openDetailSheet(context),
                  ),
                  const SizedBox(width: 8),

                  // 2. Mark Resolved Button (Green Checkmark)
                  if (query.status != QueryStatus.resolved) ...[
                    IconButton(
                      tooltip: 'Mark Resolved',
                      icon: const Icon(Icons.check_circle_outline_rounded,
                          size: 18, color: Color(0xFF10B981)),
                      padding: const EdgeInsets.all(6),
                      constraints: const BoxConstraints(),
                      onPressed: () => _markResolved(context, ref),
                    ),
                    const SizedBox(width: 8),
                  ],

                  // 3. Delete Button (Red Trash)
                  IconButton(
                    tooltip: 'Delete Query',
                    icon: const Icon(Icons.delete_outline_rounded,
                        size: 18, color: Color(0xFFEF4444)),
                    padding: const EdgeInsets.all(6),
                    constraints: const BoxConstraints(),
                    onPressed: () => _confirmDelete(context, ref),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
