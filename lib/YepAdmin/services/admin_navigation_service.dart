import 'package:flutter/material.dart';
import '../orders/orders_screen.dart';
import '../products/products_screen.dart';
import '../store_owners/store_owners_screen.dart';
import '../settings/settings_screen.dart';
import '../category_approvals/category_approvals_screen.dart';
import '../categories/categories_screen.dart';
import '../approvals/approvals_screen.dart';
import '../users/users_screen.dart';
import '../user_stores/user_stores_screen.dart';
import '../payments/payments_screen.dart';
import '../earnings/earnings_screen.dart';
import '../support/support_screen.dart';
import '../queries/queries_screen.dart';
import '../inbox/inbox_screen.dart';
import '../blogs/blogs_screen.dart';
import '../referrals/referrals_screen.dart';
import '../notifications/notifications_screen.dart';

/// Centralized navigation service for Push Notifications and Deep Linking in Yep Admin
class AdminNavigationService {
  /// Global navigator key attached to the root MaterialApp
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Cached notification payload if app was launched from a terminated state
  static Map<String, dynamic>? pendingNotificationData;

  /// Callback to switch tabs when DashboardScreen is active
  /// 0: Overview, 1: Orders, 2: Products, 3: Store Owners, 4: Settings
  static void Function(int tabIndex)? onSelectDashboardTab;

  /// Store a pending notification to be handled after initial authentication/landing
  static void setPendingNotification(Map<String, dynamic> data) {
    debugPrint('🔔 [NAV] Storing pending notification payload: $data');
    pendingNotificationData = Map<String, dynamic>.from(data);
  }

  /// Checks and dispatches pending notification if any
  static void checkAndDispatchPendingNotification() {
    if (pendingNotificationData != null) {
      debugPrint('🔔 [NAV] Consuming pending notification payload: $pendingNotificationData');
      final data = Map<String, dynamic>.from(pendingNotificationData!);
      pendingNotificationData = null;
      Future.delayed(const Duration(milliseconds: 300), () {
        navigateToNotification(data);
      });
    }
  }

  /// Navigates to the relevant screen based on push notification data payload or title/body
  static void navigateToNotification(Map<String, dynamic> rawData) {
    debugPrint('🚀 [NAV] Routing notification: $rawData');
    final navState = navigatorKey.currentState;
    if (navState == null) {
      debugPrint('⚠️ [NAV] navigatorKey.currentState is null, caching as pending');
      setPendingNotification(rawData);
      return;
    }

    final type = (rawData['type'] ??
            rawData['screen'] ??
            rawData['route'] ??
            rawData['click_action'] ??
            rawData['target'] ??
            '')
        .toString()
        .toLowerCase()
        .trim();

    final title = (rawData['title'] ??
            rawData['subject'] ??
            rawData['heading'] ??
            '')
        .toString()
        .toLowerCase()
        .trim();

    final body = (rawData['body'] ??
            rawData['message'] ??
            rawData['content'] ??
            '')
        .toString()
        .toLowerCase()
        .trim();

    // Helper to safely push a screen while popping any modal dialogs
    void pushScreen(Widget screen) {
      try {
        // Pop any overlay/dialog that might be blocking the view
        navState.popUntil((route) => route.isFirst);
      } catch (_) {}
      navState.push(MaterialPageRoute(builder: (_) => screen));
    }

    // Helper to switch dashboard tab
    void switchDashboardTab(int tabIndex, Widget fallbackScreen) {
      try {
        navState.popUntil((route) => route.isFirst);
      } catch (_) {}

      if (onSelectDashboardTab != null) {
        onSelectDashboardTab!(tabIndex);
      } else {
        navState.push(MaterialPageRoute(builder: (_) => fallbackScreen));
      }
    }

    // 1. CATEGORY APPROVALS
    // Triggered when a store owner creates a category request
    if (type == 'category_approval' ||
        type == 'categoryapproval' ||
        type == 'category_request' ||
        (type.contains('category') && (title.contains('approv') || body.contains('approv') || title.contains('request') || body.contains('request'))) ||
        title.contains('category approval') ||
        title.contains('category request') ||
        body.contains('category approval') ||
        body.contains('category request')) {
      debugPrint('👉 [NAV] Navigating to CategoryApprovalsScreen');
      pushScreen(const CategoryApprovalsScreen());
      return;
    }

    // 2. CATEGORIES (Catalog management)
    if (type == 'category' ||
        type == 'categories' ||
        (title.contains('category') && !title.contains('product')) ||
        (body.contains('category') && !body.contains('product'))) {
      debugPrint('👉 [NAV] Navigating to CategoriesScreen');
      pushScreen(const CategoriesScreen());
      return;
    }

    // 3. PRODUCT APPROVALS
    // Triggered when a vendor submits a new product for review
    if (type == 'product_approval' ||
        type == 'productapproval' ||
        type == 'approval' ||
        type == 'approvals' ||
        (type.contains('product') && (title.contains('approv') || body.contains('approv') || title.contains('review') || body.contains('review'))) ||
        title.contains('product approval') ||
        body.contains('product approval') ||
        title.contains('pending approval') ||
        body.contains('pending approval')) {
      debugPrint('👉 [NAV] Navigating to ApprovalsScreen (Product Approvals)');
      pushScreen(const ApprovalsScreen());
      return;
    }

    // 4. ORDERS
    // Triggered on new customer order, status change, cancellation
    if (type.contains('order') ||
        title.contains('order') ||
        body.contains('order')) {
      debugPrint('👉 [NAV] Navigating to OrdersScreen (Tab 1)');
      switchDashboardTab(1, const OrdersScreen());
      return;
    }

    // 5. PRODUCTS
    // Triggered on product stock update, inventory alert
    if (type.contains('product') ||
        type.contains('inventory') ||
        title.contains('product') ||
        body.contains('product')) {
      debugPrint('👉 [NAV] Navigating to ProductsScreen (Tab 2)');
      switchDashboardTab(2, const ProductsScreen());
      return;
    }

    // 6. STORE OWNERS / VENDORS
    // Triggered when a vendor registers or updates shop profile
    if (type.contains('vendor') ||
        type.contains('store_owner') ||
        type.contains('storeowner') ||
        type.contains('seller') ||
        title.contains('store owner') ||
        title.contains('vendor') ||
        body.contains('store owner') ||
        body.contains('vendor')) {
      debugPrint('👉 [NAV] Navigating to StoreOwnersScreen (Tab 3)');
      switchDashboardTab(3, const StoreOwnersScreen());
      return;
    }

    // 7. PAYMENTS / PAYOUTS / WITHDRAWALS
    // Triggered on withdrawal request, bank payout status
    if (type.contains('payment') ||
        type.contains('payout') ||
        type.contains('withdraw') ||
        title.contains('payment') ||
        title.contains('payout') ||
        title.contains('withdraw') ||
        body.contains('payment') ||
        body.contains('payout') ||
        body.contains('withdraw')) {
      debugPrint('👉 [NAV] Navigating to PaymentsScreen');
      pushScreen(const PaymentsScreen());
      return;
    }

    // 8. EARNINGS / REVENUE
    if (type.contains('earning') ||
        type.contains('revenue') ||
        title.contains('earning') ||
        body.contains('earning')) {
      debugPrint('👉 [NAV] Navigating to EarningsScreen');
      pushScreen(const EarningsScreen());
      return;
    }

    // 9. USER APPROVALS / USERS
    // Triggered on new user registration or KYC submission
    if (type.contains('user') ||
        type.contains('kyc') ||
        title.contains('kyc') ||
        title.contains('new user') ||
        body.contains('kyc') ||
        body.contains('new user')) {
      debugPrint('👉 [NAV] Navigating to UsersScreen');
      pushScreen(const UsersScreen());
      return;
    }

    // 10. USER STORES / SUB-STORES
    if (type.contains('user_store') ||
        type.contains('userstore') ||
        title.contains('user store') ||
        body.contains('user store')) {
      debugPrint('👉 [NAV] Navigating to UserStoresScreen');
      pushScreen(const UserStoresScreen());
      return;
    }

    // 11. REFERRALS / AFFILIATES
    if (type.contains('referral') ||
        type.contains('affiliate') ||
        title.contains('referral') ||
        body.contains('referral')) {
      debugPrint('👉 [NAV] Navigating to ReferralsScreen');
      pushScreen(const ReferralsScreen());
      return;
    }

    // 12. SUPPORT TICKETS
    if (type.contains('support') ||
        type.contains('ticket') ||
        title.contains('support') ||
        title.contains('ticket') ||
        body.contains('support') ||
        body.contains('ticket')) {
      debugPrint('👉 [NAV] Navigating to SupportScreen');
      pushScreen(const SupportScreen());
      return;
    }

    // 13. QUERIES / CONTACT FORM
    if (type.contains('query') ||
        type.contains('inquiry') ||
        title.contains('query') ||
        title.contains('inquiry') ||
        body.contains('query') ||
        body.contains('inquiry')) {
      debugPrint('👉 [NAV] Navigating to QueriesScreen');
      pushScreen(const QueriesScreen());
      return;
    }

    // 14. INBOX / CHAT / MESSAGES
    if (type.contains('message') ||
        type.contains('chat') ||
        type.contains('inbox') ||
        title.contains('message') ||
        title.contains('reply') ||
        body.contains('message') ||
        body.contains('chat')) {
      debugPrint('👉 [NAV] Navigating to InboxScreen');
      pushScreen(const InboxScreen());
      return;
    }

    // 15. BLOGS / ARTICLES
    if (type.contains('blog') ||
        type.contains('article') ||
        title.contains('blog') ||
        body.contains('blog')) {
      debugPrint('👉 [NAV] Navigating to BlogsScreen');
      pushScreen(const BlogsScreen());
      return;
    }

    // 16. SETTINGS
    if (type.contains('setting') ||
        title.contains('setting') ||
        body.contains('setting')) {
      debugPrint('👉 [NAV] Navigating to SettingsScreen (Tab 4)');
      switchDashboardTab(4, const SettingsScreen());
      return;
    }

    // 17. DEFAULT / SYSTEM NOTIFICATIONS
    // When no specific sub-module matched, open full Notifications list
    debugPrint('👉 [NAV] Default fallback: Navigating to NotificationsScreen');
    pushScreen(const NotificationsScreen());
  }
}
