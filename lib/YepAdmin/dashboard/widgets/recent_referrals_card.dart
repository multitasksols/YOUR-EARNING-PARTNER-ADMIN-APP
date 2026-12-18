import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/referrals_provider.dart';
import 'package:yep_admin/YepAdmin/services/referral_service.dart';

class RecentReferralsCard extends ConsumerWidget {
  final VoidCallback? onViewAll;

  const RecentReferralsCard({super.key, this.onViewAll});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rawReferrals = ref.watch(referralsListProvider);
    final allReferrals = rawReferrals.isNotEmpty ? rawReferrals : ReferralService.defaultReferrals;

    final referrals = allReferrals.take(5).map((r) {
      Color statusColor = const Color(0xFF10B981);
      final statusStr = r.status.toLowerCase();
      if (statusStr.contains('pending')) {
        statusColor = const Color(0xFFD97706);
      } else if (statusStr.contains('fail') || statusStr.contains('cancel')) {
        statusColor = const Color(0xFFEF4444);
      }
      
      return _ReferralItem(
        referrer: r.userName,
        referredUser: 'Referrer: ${r.referredBy ?? 'Direct'}',
        reward: 'RS ${r.totalRewardEarned.toStringAsFixed(0)}',
        status: r.status,
        statusColor: statusColor,
        initials: r.initials,
        avatarColor: r.avatarColor,
        avatarUrl: r.avatar,
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Recent Referrals',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Affiliate and invite rewards',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: onViewAll ?? () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(50, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'View All',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF2563EB)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: referrals.length,
            separatorBuilder: (context, index) => Divider(height: 16, color: Colors.grey.shade100),
            itemBuilder: (context, index) {
              final item = referrals[index];
              return Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: item.avatarColor.withValues(alpha: 0.12),
                    backgroundImage: (item.avatarUrl != null && item.avatarUrl!.isNotEmpty)
                        ? NetworkImage(item.avatarUrl!)
                        : null,
                    child: (item.avatarUrl == null || item.avatarUrl!.isEmpty)
                        ? Text(
                            item.initials,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: item.avatarColor,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.referrer,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.referredUser,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        item.reward,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: item.statusColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          item.status,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: item.statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ReferralItem {
  final String referrer;
  final String referredUser;
  final String reward;
  final String status;
  final Color statusColor;
  final String initials;
  final Color avatarColor;
  final String? avatarUrl;

  _ReferralItem({
    required this.referrer,
    required this.referredUser,
    required this.reward,
    required this.status,
    required this.statusColor,
    required this.initials,
    required this.avatarColor,
    this.avatarUrl,
  });
}
