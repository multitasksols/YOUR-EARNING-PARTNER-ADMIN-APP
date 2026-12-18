import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../providers/orders_provider.dart';
import '../../../../providers/approvals_provider.dart';
import '../../../../providers/category_approvals_provider.dart';
import '../../../../providers/inbox_provider.dart';
import '../../../../providers/support_provider.dart';
import '../../../../providers/queries_provider.dart';

import '../../approvals/approvals_screen.dart';
import '../../categories/categories_screen.dart';
import '../../category_approvals/category_approvals_screen.dart';
import '../../blogs/blogs_screen.dart';
import '../../users/users_screen.dart';
import '../../user_stores/user_stores_screen.dart';
import '../../referrals/referrals_screen.dart';
import '../../earnings/earnings_screen.dart';
import '../../payments/payments_screen.dart';
import '../../inbox/inbox_screen.dart';
import '../../support/support_screen.dart';
import '../../queries/queries_screen.dart';
import '../../login/login_screen.dart';
import '../../providers/auth_provider.dart';
import 'admin_profile_avatar.dart';

class AppDrawer extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int>? onSelectTab;

  const AppDrawer({
    super.key,
    this.currentIndex = 0,
    this.onSelectTab,
  });

  void _handleTabSelect(BuildContext context, int tabIndex) {
    Navigator.of(context).pop(); // Close drawer
    if (onSelectTab != null) {
      onSelectTab!(tabIndex);
    }
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.of(context).pop(); // Close drawer
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFEF4444),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Sign Out',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to sign out of the Yep Admin control center?',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ref.read(authProvider.notifier).logout();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dynamic Badges from Riverpod
    final pendingOrders = ref.watch(pendingOrdersCountProvider);
    final pendingProductApprovals = ref.watch(pendingCountProvider);
    final pendingCatApprovals = ref.watch(pendingCategoryApprovalsCountProvider);
    final pendingUserApprovals = ref.watch(pendingApprovalsCountProvider);
    final unreadNotifs = ref.watch(unreadNotificationsCountProvider);
    final totalInboxBadge = pendingUserApprovals + unreadNotifs;
    final urgentTickets = ref.watch(urgentTicketsCountProvider);
    final newQueries = ref.watch(newQueriesCountProvider);

    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // 1. Clean Modern Brand Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1.5),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Yep Admin',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                            letterSpacing: 0.3,
                          ),
                        ),
                        Text(
                          'Control Center',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // 2. Clear, Uncomplicated Scrollable Tabs List
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildDrawerItem(
                    icon: Icons.dashboard_outlined,
                    title: 'Dashboard',
                    isSelected: currentIndex == 0,
                    onTap: () => _handleTabSelect(context, 0),
                  ),
                  _buildDrawerItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Orders',
                    isSelected: currentIndex == 1,
                    badge: pendingOrders > 0 ? '$pendingOrders' : null,
                    badgeColor: const Color(0xFFEF4444),
                    onTap: () => _handleTabSelect(context, 1),
                  ),
                  _buildDrawerItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Products',
                    isSelected: currentIndex == 2,
                    onTap: () => _handleTabSelect(context, 2),
                  ),
                  _buildDrawerItem(
                    icon: Icons.verified_outlined,
                    title: 'Approvals',
                    badge: pendingProductApprovals > 0 ? '$pendingProductApprovals' : null,
                    badgeColor: const Color(0xFFF59E0B),
                    onTap: () => _navigateTo(context, const ApprovalsScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.category_outlined,
                    title: 'Categories',
                    onTap: () => _navigateTo(context, const CategoriesScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.rule_folder_outlined,
                    title: 'Category Approvals',
                    badge: pendingCatApprovals > 0 ? '$pendingCatApprovals' : null,
                    badgeColor: const Color(0xFFF59E0B),
                    onTap: () => _navigateTo(context, const CategoryApprovalsScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.article_outlined,
                    title: 'Blogs',
                    onTap: () => _navigateTo(context, const BlogsScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.group_outlined,
                    title: 'Users',
                    onTap: () => _navigateTo(context, const UsersScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.badge_outlined,
                    title: 'Store Owners',
                    isSelected: currentIndex == 3,
                    onTap: () => _handleTabSelect(context, 3),
                  ),
                  _buildDrawerItem(
                    icon: Icons.storefront_outlined,
                    title: 'User Stores',
                    onTap: () => _navigateTo(context, const UserStoresScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.share_outlined,
                    title: 'Referrals',
                    onTap: () => _navigateTo(context, const ReferralsScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.paid_outlined,
                    title: 'Earnings',
                    onTap: () => _navigateTo(context, const EarningsScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.payment_outlined,
                    title: 'Payments',
                    onTap: () => _navigateTo(context, const PaymentsScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.mail_outline_rounded,
                    title: 'Inbox',
                    badge: totalInboxBadge > 0 ? '$totalInboxBadge' : null,
                    badgeColor: const Color(0xFF2563EB),
                    onTap: () => _navigateTo(context, const InboxScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.support_agent_outlined,
                    title: 'Support',
                    badge: urgentTickets > 0 ? '$urgentTickets' : null,
                    badgeColor: const Color(0xFFF43F5E),
                    onTap: () => _navigateTo(context, const SupportScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Queries',
                    badge: newQueries > 0 ? '$newQueries' : null,
                    badgeColor: const Color(0xFF8B5CF6),
                    onTap: () => _navigateTo(context, const QueriesScreen()),
                  ),
                  _buildDrawerItem(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    isSelected: currentIndex == 4,
                    onTap: () => _handleTabSelect(context, 4),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),

            // 3. Clean Footer Profile with Single Logout Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  const AdminProfileAvatar(
                    radius: 17,
                    showOnlineIndicator: true,
                    isInteractive: false,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Builder(builder: (context) {
                      final authUser = ref.watch(authProvider).user;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            authUser?.fullName ?? 'Administrator',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            authUser?.roleFormatted ?? 'Super Administrator',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      );
                    }),
                  ),
                  // Single, Clean Sign Out Button
                  IconButton(
                    tooltip: 'Sign Out',
                    icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 20),
                    onPressed: () => _confirmLogout(context, ref),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Color(0xFF94A3B8),
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    bool isSelected = false,
    String? badge,
    Color badgeColor = const Color(0xFFEF4444),
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 1.5),
      child: Material(
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
          leading: Icon(
            icon,
            size: 20,
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF334155),
            ),
          ),
          trailing: badge != null
              ? Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: badgeColor.withOpacity(0.35),
                        blurRadius: 4,
                        offset: const Offset(0, 1.5),
                      ),
                    ],
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                )
              : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          onTap: onTap,
        ),
      ),
    );
  }
}
