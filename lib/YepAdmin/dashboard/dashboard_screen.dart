import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yep_admin/providers/orders_provider.dart';
import 'package:yep_admin/providers/dashboard_stats_provider.dart';
import 'package:yep_admin/YepAdmin/orders/models/order_model.dart';
import 'package:yep_admin/core/formatters.dart';
import 'widgets/trend_chart.dart';
import 'widgets/donut_chart.dart';
import 'widgets/domain_revenue_chart.dart';
import 'widgets/user_acquisition_card.dart';
import 'widgets/top_products_card.dart';
import 'widgets/vendor_leaderboard_card.dart';
import 'widgets/latest_orders_card.dart';
import 'widgets/recent_users_card.dart';
import 'widgets/recent_referrals_card.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/app_drawer.dart';
import 'widgets/admin_profile_avatar.dart';

import '../utils/export_helper/export_helper.dart';
import '../utils/export_helper/pdf_generator.dart';

import '../orders/orders_screen.dart';
import '../products/products_screen.dart';
import '../store_owners/store_owners_screen.dart';
import '../settings/settings_screen.dart';
import '../users/users_screen.dart';
import '../referrals/referrals_screen.dart';
import '../notifications/notifications_screen.dart';
import '../providers/auth_provider.dart';
import '../../providers/inbox_provider.dart';
import '../../providers/products_provider.dart';
import '../services/websocket_notification_service.dart';
import '../services/admin_navigation_service.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _currentIndex = 0;
  String _selectedFilter = 'This Month';
  int _selectedMetricIndex = 0; // 0: Total Revenue, 1: Platform Profit, 2: User Base Level, 3: Total Orders
  int _selectedAnalyticsTab = 0; // 0: Trends, 1: Status, 2: Domains
  int _selectedOperationsTab = 0; // 0: Orders, 1: Products, 2: Vendors, 3: Users
  final TextEditingController _searchController = TextEditingController();

  final List<String> _filters = ['Today', 'This Week', 'This Month', 'This Year'];

  @override
  void initState() {
    super.initState();

    // Register tab switcher with AdminNavigationService
    AdminNavigationService.onSelectDashboardTab = (tabIndex) {
      if (!mounted) return;
      setState(() {
        _currentIndex = tabIndex;
      });
      if (tabIndex == 1) {
        ref.read(ordersProvider.notifier).loadOrders();
      } else if (tabIndex == 2) {
        ref.read(productsProvider.notifier).loadProducts();
      }
    };

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Check if there was any pending push notification that launched the app
      AdminNavigationService.checkAndDispatchPendingNotification();

      // Fetch latest admin profile (including avatar photo) from backend
      ref.read(authProvider.notifier).refreshProfile();

      // Initialize WebSocket connection for dynamic notifications
      ref.read(webSocketNotificationServiceProvider).connect();

      // Listen for real-time notification arrivals to display in-app banner
      WebSocketNotificationService.onNotificationReceived = (notif) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notif.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        notif.message,
                        style: const TextStyle(fontSize: 11, color: Color(0xFFCBD5E1)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF0F172A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'VIEW',
              textColor: const Color(0xFF38BDF8),
              onPressed: () {
                AdminNavigationService.navigateToNotification({
                  'id': notif.id,
                  'title': notif.title,
                  'message': notif.message,
                  'type': notif.type.name,
                });
              },
            ),
          ),
        );
      };
    });
  }

  @override
  void dispose() {
    AdminNavigationService.onSelectDashboardTab = null;
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);
    final orders = ordersAsync.valueOrNull ?? [];
    final pendingCount = orders.where((o) => o.status == OrderStatus.pending).length;

    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          setState(() {
            _currentIndex = 0;
          });
          return false; // Prevent popping, we handled it
        }
        return true; // Allow popping (app exit) since we are on the first tab
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      resizeToAvoidBottomInset: false,
      appBar: _currentIndex == 0 ? _buildDashboardAppBar() : null,
      drawer: AppDrawer(
        currentIndex: _currentIndex,
        onSelectTab: (index) {
          setState(() {
            _currentIndex = index;
          });
          if (index == 1) {
            ref.read(ordersProvider.notifier).loadOrders();
          } else if (index == 2) {
            ref.read(productsProvider.notifier).loadProducts();
          }
        },
      ),
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: [
              _buildOverviewBody(),
              const OrdersScreen(),
              const ProductsScreen(),
              const StoreOwnersScreen(),
              const SettingsScreen(),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DashboardBottomNavBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
                if (index == 1) {
                  ref.read(ordersProvider.notifier).loadOrders();
                } else if (index == 2) {
                  ref.read(productsProvider.notifier).loadProducts();
                }
              },
            ),
          ),
        ],
      ),
      ),
    );
  }

  PreferredSizeWidget _buildDashboardAppBar() {
    final unreadNotifsCount = ref.watch(unreadNotificationsCountProvider);
    final isWsConnected = ref.watch(webSocketConnectedProvider);

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.white,
      iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'DASHBOARD OVERVIEW',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
              color: Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            'EXECUTIVE COMMERCE METRICS',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: Colors.grey.shade500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              tooltip: 'Notifications',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                );
              },
              icon: Icon(
                unreadNotifsCount > 0
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                size: 23,
                color: unreadNotifsCount > 0 ? const Color(0xFF2563EB) : const Color(0xFF475569),
              ),
            ),
            if (unreadNotifsCount > 0)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                  alignment: Alignment.center,
                  child: Text(
                    unreadNotifsCount > 9 ? '9+' : '$unreadNotifsCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 6),
        const Padding(
          padding: EdgeInsets.only(right: 16),
          child: AdminProfileAvatar(
            radius: 16,
            showOnlineIndicator: true,
            isInteractive: true,
          ),
        ),
      ],
    );
  }

  Widget _buildOverviewBody() {
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;

    try {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusScope.of(context).unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(14, 14, 14, 110 + keyboardInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildExecutiveHeroCard(),
                const SizedBox(height: 16),
                _buildSearchBar(),
                const SizedBox(height: 20),
                _buildAnalyticsHub(),
                const SizedBox(height: 20),
                _buildOperationsHub(),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      );
    } catch (e, stack) {
      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Crash in _buildOverviewBody:\n$e\n$stack',
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
        ),
      );
    }
  }

  Widget _buildExecutiveHeroCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decorative glow shapes
          Positioned(
            right: -25,
            top: -25,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            left: 120,
            bottom: -40,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: timeframe filter switcher on the left, export buttons on the right
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(child: _buildTimeFilterMenu()),
                    const SizedBox(width: 8),
                    _buildExportPillButton(),
                  ],
                ),
                const SizedBox(height: 16),

                // Dynamically displayed content based on selected capsule button
                _buildSelectedMetricContent(),

                const SizedBox(height: 16),

                // Four interactive capsule buttons at the bottom of the card (non-scrollable 2x2 grid)
                _buildMetricCapsules(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCapsules() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSingleCapsule(
                index: 0,
                label: 'Total Revenue',
                icon: Icons.payments_outlined,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSingleCapsule(
                index: 1,
                label: 'Platform Profit',
                icon: Icons.trending_up_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildSingleCapsule(
                index: 2,
                label: 'User Base Level',
                icon: Icons.people_alt_outlined,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSingleCapsule(
                index: 3,
                label: 'Total Orders',
                icon: Icons.shopping_bag_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSingleCapsule({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedMetricIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMetricIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.22),
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: isSelected ? const Color(0xFF1E3A8A) : Colors.white,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? const Color(0xFF1E3A8A) : Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedMetricContent() {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return statsAsync.when(
      loading: () => SizedBox(
        height: 110,
        child: Shimmer.fromColors(
          baseColor: Colors.white.withValues(alpha: 0.1),
          highlightColor: Colors.white.withValues(alpha: 0.3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 100,
                height: 14,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              ),
              const SizedBox(height: 12),
              Container(
                width: 180,
                height: 32,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 24,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      error: (err, stack) => SizedBox(
        height: 100,
        child: Center(child: Text('Error: $err', style: const TextStyle(color: Colors.white))),
      ),
      data: (stats) {
        final currentFilter = stats.timeframe;
        final numFmt = NumberFormat('#,##0');
        String subtitle;
        String mainValue;
        String growth;
        List<Widget> miniStats;

        switch (_selectedMetricIndex) {
          case 1:
            subtitle = '$currentFilter PLATFORM PROFIT'.toUpperCase();
            mainValue = 'RS ${numFmt.format(stats.filteredProfit)}';
            growth = stats.profitGrowth;
            miniStats = [
              _buildHeroMiniStat('Commission', 'Rs ${numFmt.format((stats.filteredProfit * 0.15).round())}', Icons.percent_rounded),
              _buildHeroDivider(),
              _buildHeroMiniStat('Payouts', 'Rs ${numFmt.format((stats.filteredProfit * 0.65).round())}', Icons.send_rounded),
              _buildHeroDivider(),
              _buildHeroMiniStat('Available', 'Rs ${numFmt.format((stats.filteredProfit * 0.20).round())}', Icons.account_balance_rounded),
            ];
            break;
          case 2:
            subtitle = '$currentFilter USER BASE'.toUpperCase();
            mainValue = '${numFmt.format(stats.filteredUsers)} Users';
            growth = stats.usersGrowth;
            miniStats = [
              _buildHeroMiniStat('New (7d)', '${stats.newUsers7Days}', Icons.person_add_alt_1_outlined),
              _buildHeroDivider(),
              _buildHeroMiniStat('New (30d)', '${stats.newUsers30Days}', Icons.trending_up_rounded),
              _buildHeroDivider(),
              _buildHeroMiniStat('Vendors', '${stats.activeStores}', Icons.storefront_outlined),
            ];
            break;
          case 3:
            subtitle = '$currentFilter ORDERS RECEIVED'.toUpperCase();
            mainValue = '${numFmt.format(stats.filteredOrders)} Orders';
            growth = stats.ordersGrowth;
            final isTodayOrders = currentFilter.toLowerCase().contains('today');
            miniStats = [
              _buildHeroMiniStat('Pending', '${isTodayOrders ? 0 : stats.pendingApprovals}', Icons.pending_actions_rounded),
              _buildHeroDivider(),
              _buildHeroMiniStat('Processing', '${stats.filteredOrders > 0 ? (stats.filteredOrders * 0.15).clamp(1, 999).ceil() : 0}', Icons.sync_rounded),
              _buildHeroDivider(),
              _buildHeroMiniStat('Total Products', '${stats.totalProducts}', Icons.inventory_2_outlined),
            ];
            break;
          case 0:
          default:
            subtitle = '$currentFilter GROSS REVENUE'.toUpperCase();
            mainValue = 'RS ${numFmt.format(stats.filteredRevenue)}';
            growth = stats.revenueGrowth;
            miniStats = [];
            break;
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Column(
            key: ValueKey<String>('${_selectedMetricIndex}_$currentFilter'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                mainValue,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFF34D399).withValues(alpha: 0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_upward_rounded, size: 12, color: Color(0xFF34D399)),
                    const SizedBox(width: 2),
                    Text(
                      growth,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF34D399),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (miniStats.isNotEmpty) ...[
            const SizedBox(height: 16),
            // Divider
            Container(
              height: 1,
              color: Colors.white.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 12),
            // Mini stats in hero
            Row(
              children: miniStats,
            ),
          ],
        ],
      ),
    );
      },
    );
  }

  Widget _buildHeroMiniStat(String label, String val, IconData icon) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: Colors.white.withValues(alpha: 0.75)),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.75),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            val,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildHeroDivider() {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      color: Colors.white.withValues(alpha: 0.15),
    );
  }

  Widget _buildTimeFilterMenu() {
    final currentFilter = ref.watch(dashboardTimeFilterProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentFilter,
          isDense: true,
          dropdownColor: const Color(0xFF1E293B),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white, size: 16),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          items: _filters.map((filter) {
            return DropdownMenuItem<String>(
              value: filter,
              child: Text(filter),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              ref.read(dashboardTimeFilterProvider.notifier).state = val;
              setState(() => _selectedFilter = val);
            }
          },
        ),
      ),
    );
  }

  Widget _buildExportPillButton() {
    return Container(
      height: 30,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // CSV Download Button
            InkWell(
              onTap: _exportDashboardCsv,
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
              splashColor: Colors.white.withValues(alpha: 0.15),
              highlightColor: Colors.white.withValues(alpha: 0.08),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.file_download_outlined,
                      size: 14,
                      color: Colors.white,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'CSV',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Vertical Divider
            Container(
              width: 1,
              height: 14,
              color: Colors.white.withValues(alpha: 0.2),
            ),

            // PDF Download Button
            InkWell(
              onTap: _exportDashboardPdf,
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
              splashColor: Colors.white.withValues(alpha: 0.15),
              highlightColor: Colors.white.withValues(alpha: 0.08),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.file_download_outlined,
                      size: 14,
                      color: Colors.white,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'PDF',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _exportDashboardCsv() {
    final stats = ref.read(dashboardStatsProvider).valueOrNull;
    final allOrders = ref.read(ordersProvider).valueOrNull ?? [];
    final timeframe = ref.read(dashboardTimeFilterProvider);
    final filteredOrders = _filterOrdersByTimeframe(allOrders, timeframe);
    final numFmt = NumberFormat('#,##0');
    final now = DateTime.now();
    final dateStr = DateFormat('MMM dd, yyyy • hh:mm a').format(now);

    final buffer = StringBuffer();
    buffer.writeln('YEP PLATFORM - EXECUTIVE DASHBOARD REPORT');
    buffer.writeln('Timeframe,$timeframe');
    buffer.writeln('Exported At,$dateStr');
    buffer.writeln('');

    buffer.writeln('--- EXECUTIVE KPI SUMMARY ---');
    buffer.writeln('Metric,Value');
    if (stats != null) {
      buffer.writeln('Gross Revenue,Rs. ${numFmt.format(stats.filteredRevenue)}');
      buffer.writeln('Platform Profit,Rs. ${numFmt.format(stats.filteredProfit)}');
      buffer.writeln('Orders Count,${numFmt.format(stats.filteredOrders)}');
      buffer.writeln('Active Users,${numFmt.format(stats.filteredUsers)}');
      buffer.writeln('Total Products,${numFmt.format(stats.totalProducts)}');
      buffer.writeln('Active Stores,${numFmt.format(stats.activeStores)}');
      buffer.writeln('Pending Approvals,${numFmt.format(stats.pendingApprovals)}');
    } else {
      buffer.writeln('Gross Revenue,Rs. 0');
      buffer.writeln('Orders Count,${filteredOrders.length}');
    }
    buffer.writeln('');

    if (stats != null && stats.statusDistribution.isNotEmpty) {
      buffer.writeln('--- ORDER STATUS BREAKDOWN ---');
      buffer.writeln('Status,Count,Percentage');
      for (final item in stats.statusDistribution) {
        final label = item['status'] ?? item['label'] ?? '';
        final count = item['count'] ?? 0;
        final pct = item['percentage'] ?? 0;
        buffer.writeln('"$label",$count,$pct%');
      }
      buffer.writeln('');
    }

    if (stats != null && stats.domainStats.isNotEmpty) {
      buffer.writeln('--- REVENUE BY DOMAIN ---');
      buffer.writeln('Domain,Revenue (Rs),Orders,Share');
      for (final item in stats.domainStats) {
        final domain = item['domain'] ?? '';
        final rev = item['revenue'] ?? 0;
        final ord = item['orders'] ?? 0;
        final pct = item['percentage'] ?? 0;
        buffer.writeln('"$domain",$rev,$ord,$pct%');
      }
      buffer.writeln('');
    }

    if (filteredOrders.isNotEmpty) {
      buffer.writeln('--- ORDERS IN $timeframe ---');
      buffer.writeln('Order ID,Customer Name,Date,Status,Total Amount,Payment Method');
      for (final o in filteredOrders) {
        buffer.writeln('"${o.id}","${o.customerName}","${o.timeline}","${o.status.label}",${o.revenue},"${o.paymentMethod}"');
      }
    }

    final safeTimeframe = timeframe.toLowerCase().replaceAll(' ', '_');
    downloadFile(buffer.toString(), 'dashboard_report_$safeTimeframe.csv');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text('Dashboard CSV exported ($timeframe)')),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _exportDashboardPdf() async {
    final stats = ref.read(dashboardStatsProvider).valueOrNull;
    final allOrders = ref.read(ordersProvider).valueOrNull ?? [];
    final timeframe = ref.read(dashboardTimeFilterProvider);
    final filteredOrders = _filterOrdersByTimeframe(allOrders, timeframe);
    final numFmt = NumberFormat('#,##0');
    final now = DateTime.now();
    final dateStr = DateFormat('MMM dd, yyyy • hh:mm a').format(now);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            ),
            SizedBox(width: 10),
            Text('Generating Dashboard PDF report...'),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    try {
      final kpiData = <List<String>>[];
      if (stats != null) {
        kpiData.add(['Gross Revenue', 'Rs. ${numFmt.format(stats.filteredRevenue)}']);
        kpiData.add(['Platform Profit', 'Rs. ${numFmt.format(stats.filteredProfit)}']);
        kpiData.add(['Orders Count', numFmt.format(stats.filteredOrders)]);
        kpiData.add(['Active Users', numFmt.format(stats.filteredUsers)]);
        kpiData.add(['Catalog Products', numFmt.format(stats.totalProducts)]);
        kpiData.add(['Active Stores', numFmt.format(stats.activeStores)]);
        kpiData.add(['Pending Approvals', numFmt.format(stats.pendingApprovals)]);
      } else {
        kpiData.add(['Total Orders', '${filteredOrders.length}']);
      }

      final statusData = <List<String>>[];
      if (stats != null && stats.statusDistribution.isNotEmpty) {
        for (final item in stats.statusDistribution) {
          statusData.add([
            (item['status'] ?? item['label'] ?? '').toString(),
            (item['count'] ?? 0).toString(),
            '${item['percentage'] ?? 0}%',
          ]);
        }
      }

      final domainData = <List<String>>[];
      if (stats != null && stats.domainStats.isNotEmpty) {
        for (final item in stats.domainStats) {
          domainData.add([
            (item['domain'] ?? '').toString(),
            'Rs. ${numFmt.format(item['revenue'] ?? 0)}',
            (item['orders'] ?? 0).toString(),
            '${item['percentage'] ?? 0}%',
          ]);
        }
      }

      final ordersData = <List<String>>[];
      for (final o in filteredOrders.take(20)) {
        ordersData.add([
          o.id,
          o.customerName,
          o.timeline.contains('•') ? o.timeline.split('•')[0].trim() : o.timeline,
          o.status.label,
          'Rs. ${numFmt.format(o.revenue)}',
        ]);
      }

      final pdfBytes = await PdfGenerator.generateDashboardPdf(
        timeframe: timeframe,
        generatedAt: dateStr,
        kpiData: kpiData,
        statusData: statusData,
        domainData: domainData,
        ordersData: ordersData,
      );

      final safeTimeframe = timeframe.toLowerCase().replaceAll(' ', '_');
      await downloadFile(pdfBytes, 'dashboard_report_$safeTimeframe.pdf');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF34D399), size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text('Dashboard PDF exported successfully ($timeframe)')),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate PDF: $e'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
        decoration: const InputDecoration(
          hintText: 'Search orders, products, stores...',
          hintStyle: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
          prefixIcon: Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildAnalyticsHub() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.insights_rounded, size: 18, color: Color(0xFF2563EB)),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Analytics & Intelligence',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Segmented Tab Selector
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _buildSegmentTab('Revenue Trend', 0, _selectedAnalyticsTab, (idx) {
                setState(() => _selectedAnalyticsTab = idx);
              }),
              _buildSegmentTab('Order Status', 1, _selectedAnalyticsTab, (idx) {
                setState(() => _selectedAnalyticsTab = idx);
              }),
              _buildSegmentTab('Domains', 2, _selectedAnalyticsTab, (idx) {
                setState(() => _selectedAnalyticsTab = idx);
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _buildSelectedAnalyticsCard(),
        ),
      ],
    );
  }

  Widget _buildSelectedAnalyticsCard() {
    final stats = ref.watch(dashboardStatsProvider).valueOrNull;
    final allOrders = ref.watch(ordersProvider).valueOrNull ?? [];
    final selectedFilter = ref.watch(dashboardTimeFilterProvider);
    final filteredOrders = _filterOrdersByTimeframe(allOrders, selectedFilter);
    
    switch (_selectedAnalyticsTab) {
      case 1:
        return OrderStatusBreakdownCard(
          key: ValueKey('order_status_card_$selectedFilter'), 
          data: stats?.statusDistribution ?? [],
          orders: filteredOrders,
          timeframe: selectedFilter,
        );
      case 2:
        return RevenueByDomainCard(
          key: const ValueKey('revenue_domain_card'), 
          data: stats?.domainStats ?? [],
        );
      case 0:
      default:
        return TrendChartCard(
          key: ValueKey('trend_chart_card_$selectedFilter'),
          orders: allOrders,
          timeframe: selectedFilter,
        );
    }
  }

  Widget _buildOperationsHub() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.bolt_rounded, size: 18, color: Color(0xFF059669)),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Live Activity Hub',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: () {
                // Quick jump based on active operations tab
                if (_selectedOperationsTab == 0) {
                  setState(() => _currentIndex = 1); // Orders
                } else if (_selectedOperationsTab == 1) {
                  setState(() => _currentIndex = 2); // Products
                } else if (_selectedOperationsTab == 2) {
                  setState(() => _currentIndex = 3); // Store Owners
                }
              },
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.arrow_forward_ios_rounded, size: 10, color: Color(0xFF2563EB)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Segmented Tab Selector
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              _buildSegmentTab('Orders', 0, _selectedOperationsTab, (idx) {
                setState(() => _selectedOperationsTab = idx);
              }),
              _buildSegmentTab('Products', 1, _selectedOperationsTab, (idx) {
                setState(() => _selectedOperationsTab = idx);
              }),
              _buildSegmentTab('Vendors', 2, _selectedOperationsTab, (idx) {
                setState(() => _selectedOperationsTab = idx);
              }),
              _buildSegmentTab('Users', 3, _selectedOperationsTab, (idx) {
                setState(() => _selectedOperationsTab = idx);
              }),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _buildSelectedOperationsCard(),
        ),
      ],
    );
  }

  Widget _buildSelectedOperationsCard() {
    final stats = ref.watch(dashboardStatsProvider).valueOrNull;
    
    switch (_selectedOperationsTab) {
      case 1:
        return TopProductsCard(
          key: const ValueKey('top_products_card'),
          products: stats?.topProducts ?? [],
        );
      case 2:
        return VendorLeaderboardCard(
          key: const ValueKey('vendor_leaderboard_card'),
          vendors: stats?.topVendors,
        );
      case 3:
        return Column(
          key: const ValueKey('users_and_referrals_column'),
          children: [
            UserAcquisitionCard(
              onActionDetails: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UsersScreen()),
                );
              },
            ),
            const SizedBox(height: 14),
            RecentUsersCard(
              onViewAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const UsersScreen()),
                );
              },
            ),
            const SizedBox(height: 14),
            RecentReferralsCard(
              onViewAll: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReferralsScreen()),
                );
              },
            ),
          ],
        );
      case 0:
      default:
        final allOrders = ref.watch(ordersProvider).valueOrNull ?? [];
        final selectedFilter = ref.watch(dashboardTimeFilterProvider);
        final filteredOrders = _filterOrdersByTimeframe(allOrders, selectedFilter);
        return LatestOrdersCard(
          key: ValueKey('latest_orders_card_$selectedFilter'),
          orders: filteredOrders,
          onViewAll: () {
            setState(() => _currentIndex = 1);
          },
          onStatusChanged: (orderId, newStatus) {
            ref.read(ordersProvider.notifier).updateOrderStatus(orderId, newStatus);
          },
        );
    }
  }

  DateTime? _parseOrderDate(String timeline) {
    if (timeline.isEmpty) return null;
    try {
      if (timeline.contains('•')) {
        final dateStr = timeline.split('•')[0].trim();
        final parts = dateStr.split(' ');
        if (parts.length >= 3) {
          final monthStr = parts[0];
          final dayStr = parts[1].replaceAll(',', '');
          final yearStr = parts[2];
          const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
          final mIdx = months.indexOf(monthStr.toLowerCase());
          if (mIdx != -1) {
            return DateTime(int.parse(yearStr), mIdx + 1, int.parse(dayStr));
          }
        }
      }
      return DateTime.tryParse(timeline);
    } catch (_) {
      return null;
    }
  }

  List<OrderModel> _filterOrdersByTimeframe(List<OrderModel> orders, String filter) {
    if (orders.isEmpty) return orders;
    final now = DateTime.now();
    final lower = filter.toLowerCase().trim();

    return orders.where((order) {
      final dt = _parseOrderDate(order.timeline);
      if (dt == null) return false;

      final localDt = dt.isUtc ? dt.toLocal() : dt;

      if (lower == 'today' || lower == 'day') {
        return localDt.year == now.year && localDt.month == now.month && localDt.day == now.day;
      } else if (lower.contains('week')) {
        final diff = now.difference(localDt).inDays;
        return diff >= 0 && diff <= 7;
      } else if (lower.contains('month')) {
        return localDt.year == now.year && localDt.month == now.month;
      } else if (lower.contains('year')) {
        return localDt.year == now.year;
      }
      return true;
    }).toList();
  }

  Widget _buildSegmentTab(
    String title,
    int index,
    int activeIndex,
    ValueChanged<int> onSelect,
  ) {
    final isSelected = index == activeIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSelect(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
