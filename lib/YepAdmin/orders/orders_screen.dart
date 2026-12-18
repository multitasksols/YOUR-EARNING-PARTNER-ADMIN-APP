import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:shimmer/shimmer.dart';
import 'package:yep_admin/providers/orders_provider.dart';
import 'models/order_model.dart';
import 'widgets/order_card.dart';
import 'widgets/order_details_sheet.dart';

enum OrderSortOption {
  newest('Newest First', Icons.arrow_downward_rounded),
  oldest('Oldest First', Icons.arrow_upward_rounded),
  revenueHighToLow('Highest Revenue', Icons.trending_up_rounded),
  revenueLowToHigh('Lowest Revenue', Icons.trending_down_rounded);

  final String label;
  final IconData icon;
  const OrderSortOption(this.label, this.icon);
}

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _selectedFilter = 'All';
  OrderSortOption _currentSort = OrderSortOption.newest;
  DateTime? _startDate;
  DateTime? _endDate;

  final List<String> _filterCategories = [
    'All',
    'Pending',
    'Accepted',
    'Processing',
    'Delivered',
    'Returned',
    'Exchanged',
    'Cancelled',
  ];

  int _selectedHeroMetricIndex = 0; // 0: All Orders, 1: Pending, 2: Processing, 3: Delivered
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(ordersProvider.notifier).loadOrders();
    });
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      ref.read(ordersProvider.notifier).loadMoreOrders();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<OrderModel> _processOrders(List<OrderModel> orders) {
    final query = _searchController.text.trim().toLowerCase();

    var filtered = orders.where((order) {
      final matchesQuery = query.isEmpty ||
          order.id.toLowerCase().contains(query) ||
          order.rawId.toLowerCase().contains(query) ||
          order.productName.toLowerCase().contains(query) ||
          order.customerName.toLowerCase().contains(query) ||
          order.customerEmail.toLowerCase().contains(query) ||
          order.customerPhone.toLowerCase().contains(query) ||
          order.vendorName.toLowerCase().contains(query) ||
          order.status.label.toLowerCase().contains(query);

      final f = _selectedFilter.toLowerCase();
      final matchesFilter = _selectedFilter == 'All' ||
          (f == 'pending' && order.status == OrderStatus.pending) ||
          (f == 'accepted' && order.status == OrderStatus.accepted) ||
          (f == 'processing' && order.status == OrderStatus.processing) ||
          (f == 'shipped' && order.status == OrderStatus.shipped) ||
          ((f == 'delivered' || f == 'completed') &&
              (order.status == OrderStatus.delivered || order.status == OrderStatus.completed)) ||
          (f == 'returned' && order.status == OrderStatus.returned) ||
          (f == 'exchanged' && order.status == OrderStatus.exchanged) ||
          ((f == 'cancelled' || f == 'canceled' || f == 'failed') &&
              (order.status == OrderStatus.cancelled || order.status == OrderStatus.failed));

      // Date range filter
      if (_startDate != null && order.createdAt != null) {
        final startBoundary = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
        if (order.createdAt!.isBefore(startBoundary)) return false;
      }
      if (_endDate != null && order.createdAt != null) {
        final endBoundary = DateTime(_endDate!.year, _endDate!.month, _endDate!.day, 23, 59, 59);
        if (order.createdAt!.isAfter(endBoundary)) return false;
      }

      return matchesQuery && matchesFilter;
    }).toList();

    switch (_currentSort) {
      case OrderSortOption.newest:
        break;
      case OrderSortOption.oldest:
        filtered = filtered.reversed.toList();
        break;
      case OrderSortOption.revenueHighToLow:
        filtered.sort((a, b) => b.revenue.compareTo(a.revenue));
        break;
      case OrderSortOption.revenueLowToHigh:
        filtered.sort((a, b) => a.revenue.compareTo(b.revenue));
        break;
    }

    return filtered;
  }

  void _showSortBottomSheet() {
    HapticFeedback.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: const [
                    Icon(Icons.swap_vert_rounded, color: Color(0xFF0F172A), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Sort Orders',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...OrderSortOption.values.map((option) {
                  final isSelected = _currentSort == option;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      setState(() => _currentSort = option);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF93C5FD) : const Color(0xFFF1F5F9),
                          width: isSelected ? 1.4 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            option.icon,
                            size: 20,
                            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              option.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF334155),
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(Icons.check_circle_rounded, color: Color(0xFF2563EB), size: 20),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider);
    final allOrders = ordersAsync.value ?? [];
    final filteredOrders = _processOrders(allOrders);

    final stats = ref.watch(orderStatsProvider);
    final totalCount = stats != null && stats.totalOrders > 0 ? stats.totalOrders : allOrders.length;
    final pendingCount = stats != null && stats.pending > 0 ? stats.pending : allOrders.where((o) => o.status == OrderStatus.pending).length;
    final acceptedCount = stats != null && stats.accepted > 0 ? stats.accepted : allOrders.where((o) => o.status == OrderStatus.accepted).length;
    final processingCount = stats != null && stats.processing > 0 ? stats.processing : allOrders.where((o) => o.status == OrderStatus.processing || o.status == OrderStatus.shipped).length;
    final deliveredCount = stats != null && stats.delivered > 0 ? stats.delivered : allOrders.where((o) => o.status == OrderStatus.delivered || o.status == OrderStatus.completed).length;
    final returnedCount = stats != null && stats.returned > 0 ? stats.returned : allOrders.where((o) => o.status == OrderStatus.returned).length;
    final exchangedCount = stats != null && stats.exchanged > 0 ? stats.exchanged : allOrders.where((o) => o.status == OrderStatus.exchanged).length;
    final cancelledCount = stats != null && stats.cancelled > 0 ? stats.cancelled : allOrders.where((o) => o.status == OrderStatus.cancelled || o.status == OrderStatus.failed).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF0F172A), size: 24),
            tooltip: 'Open Navigation Drawer',
            onPressed: () {
              HapticFeedback.lightImpact();
              ctx.findRootAncestorStateOfType<ScaffoldState>()?.openDrawer();
            },
          ),
        ),
        title: const Text(
          'Orders',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Filter & Sort Orders',
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.tune_rounded, color: Color(0xFF334155), size: 19),
            ),
            onPressed: _showSortBottomSheet,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF2563EB),
          backgroundColor: Colors.white,
          onRefresh: () async {
            HapticFeedback.lightImpact();
            await ref.refresh(ordersProvider.future);
          },
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              // 1. One Main Executive Hero Card with Dynamic Theme & Interactive Capsule Buttons
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                sliver: SliverToBoxAdapter(
                  child: _buildOrdersHeroCard(
                    allOrders: allOrders,
                    total: totalCount,
                    pending: pendingCount,
                    accepted: acceptedCount,
                    processing: processingCount,
                    delivered: deliveredCount,
                    returned: returnedCount,
                    exchanged: exchangedCount,
                    cancelled: cancelledCount,
                  ),
                ),
              ),

              // 2. Modern Unified Search & Date Filter Bar
              SliverToBoxAdapter(child: _buildSearchBar()),

              // 3. Status Filter Chips Slider
              SliverToBoxAdapter(
                child: _buildFilterChipsCarousel(
                  total: totalCount,
                  pending: pendingCount,
                  accepted: acceptedCount,
                  processing: processingCount,
                  delivered: deliveredCount,
                  returned: returnedCount,
                  exchanged: exchangedCount,
                  cancelled: cancelledCount,
                ),
              ),

              // 4. Results Header Summary
              SliverToBoxAdapter(
                child: _buildResultsSummaryBar(filteredOrders.length, totalCount),
              ),

              // 5. Orders List / Shimmer Lazy Loading
              if (ordersAsync.isLoading && allOrders.isEmpty)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildOrderSkeleton(),
                      childCount: 6,
                    ),
                  ),
                )
              else if (ordersAsync.hasError && allOrders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildErrorState(ordersAsync.error.toString()),
                )
              else if (filteredOrders.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _buildEmptyState(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final order = filteredOrders[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: OrderCard(
                            order: order,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              OrderDetailsSheet.show(
                                context,
                                order: order,
                                onStatusChanged: (newStatus) {
                                  _handleStatusChange(
                                    order.rawId.isNotEmpty ? order.rawId : order.id,
                                    newStatus,
                                  );
                                },
                              );
                            },
                            onStatusChanged: (newStatus) {
                              _handleStatusChange(
                                order.rawId.isNotEmpty ? order.rawId : order.id,
                                newStatus,
                              );
                            },
                          ),
                        );
                      },
                      childCount: filteredOrders.length,
                    ),
                  ),
                ),
              if (ref.watch(isOrdersFetchingMoreProvider))
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleStatusChange(String orderId, OrderStatus newStatus) async {
    HapticFeedback.selectionClick();
    final success = await ref.read(ordersProvider.notifier).updateOrderStatus(orderId, newStatus);
    if (mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF0F172A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: newStatus.color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  success
                      ? 'Order #$orderId marked as ${newStatus.label} (Synced)'
                      : 'Order #$orderId updated locally as ${newStatus.label}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  /// Executive Orders Hero Card with dynamic theme, live sync, mini stats strip and interactive capsules
  Widget _buildOrdersHeroCard({
    required List<OrderModel> allOrders,
    required int total,
    required int pending,
    required int accepted,
    required int processing,
    required int delivered,
    required int returned,
    required int exchanged,
    required int cancelled,
  }) {
    String subtitle;
    String mainValue;
    String badgeText;
    Color badgeColor;
    Color badgeBgColor;
    List<Color> cardGradient;
    Color shadowColor;

    switch (_selectedHeroMetricIndex) {
      case 1: // Pending (Amber / Sunset Theme)
        subtitle = 'ORDERS AWAITING FULFILLMENT';
        mainValue = '$pending Pending';
        badgeText = pending > 0 ? 'Requires Action' : 'All Clear';
        badgeColor = const Color(0xFFFDE68A);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF854D0E), // Amber 800
          Color(0xFFD97706), // Amber 600
          Color(0xFFF59E0B), // Amber 500
        ];
        shadowColor = const Color(0xFFD97706);
        break;
      case 2: // Accepted (Sky / Blue Theme)
        subtitle = 'CONFIRMED & QUEUED FOR FULFILLMENT';
        mainValue = '$accepted Accepted';
        badgeText = 'Confirmed';
        badgeColor = const Color(0xFFBAE6FD);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF0369A1), // Sky 700
          Color(0xFF0284C7), // Sky 600
          Color(0xFF38BDF8), // Sky 400
        ];
        shadowColor = const Color(0xFF0284C7);
        break;
      case 3: // Processing / In-Transit (Indigo / Violet Theme)
        subtitle = 'ACTIVE IN-TRANSIT & PACKING';
        mainValue = '$processing Processing';
        badgeText = 'In Dispatch';
        badgeColor = const Color(0xFFC7D2FE);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF312E81), // Indigo 900
          Color(0xFF4F46E5), // Indigo 600
          Color(0xFF6366F1), // Indigo 500
        ];
        shadowColor = const Color(0xFF4F46E5);
        break;
      case 4: // Delivered (Emerald Theme)
        subtitle = 'SUCCESSFULLY COMPLETED ORDERS';
        mainValue = '$delivered Delivered';
        badgeText = 'Fulfilled';
        badgeColor = const Color(0xFFA7F3D0);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF064E3B), // Emerald 900
          Color(0xFF059669), // Emerald 600
          Color(0xFF10B981), // Emerald 500
        ];
        shadowColor = const Color(0xFF059669);
        break;
      case 5: // Cancelled (Crimson / Rose Theme)
        subtitle = 'CANCELLED OR FAILED ORDERS';
        mainValue = '$cancelled Cancelled';
        badgeText = 'Cancelled';
        badgeColor = const Color(0xFFFECDD3);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF881337), // Rose 900
          Color(0xFFE11D48), // Rose 600
          Color(0xFFF43F5E), // Rose 500
        ];
        shadowColor = const Color(0xFFE11D48);
        break;
      case 6: // Returned (Slate Theme)
        subtitle = 'RETURNED SHIPMENTS';
        mainValue = '$returned Returned';
        badgeText = 'Returned';
        badgeColor = const Color(0xFFCBD5E1);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF1E293B),
          Color(0xFF475569),
          Color(0xFF64748B),
        ];
        shadowColor = const Color(0xFF475569);
        break;
      case 7: // Exchanged (Cyan Theme)
        subtitle = 'EXCHANGED PRODUCTS';
        mainValue = '$exchanged Exchanged';
        badgeText = 'Exchanged';
        badgeColor = const Color(0xFFA5F3FC);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF164E63),
          Color(0xFF0891B2),
          Color(0xFF06B6D4),
        ];
        shadowColor = const Color(0xFF0891B2);
        break;
      case 0: // Total (Royal Blue Theme)
      default:
        subtitle = 'TOTAL PLATFORM ORDERS';
        mainValue = '$total Orders';
        badgeText = 'Live Stream';
        badgeColor = const Color(0xFFBFDBFE);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF1E3A8A), // Blue 900
          Color(0xFF2563EB), // Blue 600
          Color(0xFF3B82F6), // Blue 500
        ];
        shadowColor = const Color(0xFF2563EB);
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cardGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.32),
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
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Positioned(
            left: 140,
            bottom: -40,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Status Header Row with Live Stream pill + Live Sync refresh button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white.withOpacity(0.25)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.fiber_manual_record, size: 8, color: Color(0xFF4ADE80)),
                          SizedBox(width: 6),
                          Text(
                            'Live Order Stream',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        ref.read(ordersProvider.notifier).refreshOrders();
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withOpacity(0.25)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.sync_rounded, size: 12, color: Colors.white),
                            SizedBox(width: 4),
                            Text(
                              'Live Sync',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Dynamic Metric Content with AnimatedSwitcher
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Column(
                    key: ValueKey<int>(_selectedHeroMetricIndex),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            mainValue,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                            decoration: BoxDecoration(
                              color: badgeBgColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: badgeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // 4 Mini Stats Summary Strip: Total, Pending, Accepted, Delivered
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.14)),
                  ),
                  child: Row(
                    children: [
                      _buildHeroMiniStat('Total', '$total', Icons.all_inbox_rounded),
                      _buildHeroDivider(),
                      _buildHeroMiniStat('Pending', '$pending', Icons.pending_actions_rounded),
                      _buildHeroDivider(),
                      _buildHeroMiniStat('Accepted', '$accepted', Icons.check_circle_outline_rounded),
                      _buildHeroDivider(),
                      _buildHeroMiniStat('Delivered', '$delivered', Icons.task_alt_rounded),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Six interactive capsule buttons (2 rows of 3)
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 0,
                            label: 'Total ($total)',
                            icon: Icons.all_inbox_rounded,
                            filterValue: 'All',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 1,
                            label: 'Pending ($pending)',
                            icon: Icons.pending_actions_rounded,
                            filterValue: 'Pending',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 2,
                            label: 'Accepted ($accepted)',
                            icon: Icons.check_circle_outline_rounded,
                            filterValue: 'Accepted',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 3,
                            label: 'In-Transit ($processing)',
                            icon: Icons.sync_rounded,
                            filterValue: 'Processing',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 4,
                            label: 'Delivered ($delivered)',
                            icon: Icons.task_alt_rounded,
                            filterValue: 'Delivered',
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 5,
                            label: 'Cancelled ($cancelled)',
                            icon: Icons.cancel_outlined,
                            filterValue: 'Cancelled',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroMiniStat(String label, String value, IconData icon) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 12, color: Colors.white.withOpacity(0.85)),
              const SizedBox(width: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: Colors.white.withOpacity(0.8),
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
      height: 22,
      width: 1,
      color: Colors.white.withOpacity(0.2),
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _buildHeroCapsule({
    required int index,
    required String label,
    required IconData icon,
    required String filterValue,
  }) {
    final isSelected = _selectedHeroMetricIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedHeroMetricIndex = index;
          _selectedFilter = filterValue;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7.5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.white.withOpacity(0.25),
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.16),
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
              size: 13,
              color: isSelected ? const Color(0xFF0F172A) : Colors.white,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? const Color(0xFF0F172A) : Colors.white,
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



  Widget _buildSearchBar() {
    final hasDateFilter = _startDate != null || _endDate != null;
    final dateStr = hasDateFilter
        ? '${DateFormat('MMM dd').format(_startDate!)} - ${_endDate != null ? DateFormat('MMM dd').format(_endDate!) : ""}'
        : 'Date';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
                decoration: InputDecoration(
                  hintText: 'Search order ID, customer or product...',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF64748B)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 17, color: Color(0xFF64748B)),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Date Filter Pill Button
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              HapticFeedback.lightImpact();
              final now = DateTime.now();
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(now.year + 5),
                initialDateRange: _startDate != null && _endDate != null
                    ? DateTimeRange(start: _startDate!, end: _endDate!)
                    : null,
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.light(
                        primary: Color(0xFF2563EB),
                        onPrimary: Colors.white,
                        onSurface: Color(0xFF0F172A),
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (picked != null) {
                setState(() {
                  _startDate = picked.start;
                  _endDate = picked.end;
                });
              }
            },
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: hasDateFilter ? const Color(0xFFEFF6FF) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: hasDateFilter ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
                  width: hasDateFilter ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0F172A).withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today_rounded,
                    size: 15,
                    color: hasDateFilter ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    dateStr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: hasDateFilter ? FontWeight.w800 : FontWeight.w600,
                      color: hasDateFilter ? const Color(0xFF1D4ED8) : const Color(0xFF475569),
                    ),
                  ),
                  if (hasDateFilter) ...[
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _startDate = null;
                          _endDate = null;
                        });
                      },
                      child: const Icon(Icons.close_rounded, size: 14, color: Color(0xFF2563EB)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChipsCarousel({
    required int total,
    required int pending,
    required int accepted,
    required int processing,
    required int delivered,
    required int returned,
    required int exchanged,
    required int cancelled,
  }) {
    int getBadgeCount(String filter) {
      final f = filter.toLowerCase();
      switch (f) {
        case 'pending':
          return pending;
        case 'accepted':
          return accepted;
        case 'processing':
          return processing;
        case 'delivered':
          return delivered;
        case 'returned':
          return returned;
        case 'exchanged':
          return exchanged;
        case 'cancelled':
          return cancelled;
        case 'all':
        default:
          return total;
      }
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _filterCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = _filterCategories[index];
          final isSelected = _selectedFilter == filter;
          final count = getBadgeCount(filter);

          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() {
                _selectedFilter = filter;
                switch (filter.toLowerCase()) {
                  case 'all':
                    _selectedHeroMetricIndex = 0;
                    break;
                  case 'pending':
                    _selectedHeroMetricIndex = 1;
                    break;
                  case 'accepted':
                    _selectedHeroMetricIndex = 2;
                    break;
                  case 'processing':
                    _selectedHeroMetricIndex = 3;
                    break;
                  case 'delivered':
                    _selectedHeroMetricIndex = 4;
                    break;
                  case 'cancelled':
                    _selectedHeroMetricIndex = 5;
                    break;
                  case 'returned':
                    _selectedHeroMetricIndex = 6;
                    break;
                  case 'exchanged':
                    _selectedHeroMetricIndex = 7;
                    break;
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF0F172A) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
                  width: 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    filter,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.2)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        color: isSelected ? Colors.white : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultsSummaryBar(int displayed, int total) {
    final isFiltered = _selectedFilter != 'All' || _searchController.text.isNotEmpty || _startDate != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing $displayed of $total orders',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
            ),
          ),
          if (isFiltered)
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _selectedFilter = 'All';
                  _searchController.clear();
                  _startDate = null;
                  _endDate = null;
                  _currentSort = OrderSortOption.newest;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.close_rounded, size: 12, color: Color(0xFFDC2626)),
                    SizedBox(width: 3),
                    Text(
                      'Reset Filters',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// YouTube-style skeleton loading card with shimmer animation
  Widget _buildOrderSkeleton() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade50,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 110,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Product info row
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 16,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 120,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Customer row
              Container(
                width: double.infinity,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 14),
              // Bottom row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 90,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Container(
                    width: 100,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 32,
                color: Color(0xFFDC2626),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Failed to Load Orders',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              error.replaceAll('Exception:', '').trim(),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                ref.refresh(ordersProvider);
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text(
                'Retry Connection',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 34,
                color: Color(0xFF2563EB),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'No Orders Found',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'We couldn\'t find any orders matching your search keywords or selected status filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _selectedFilter = 'All';
                  _searchController.clear();
                  _startDate = null;
                  _endDate = null;
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text(
                'Reset All Filters',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

