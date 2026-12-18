import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/products_provider.dart';
import 'package:yep_admin/providers/dashboard_stats_provider.dart';
import 'package:yep_admin/providers/orders_provider.dart';
import '../login/login_screen.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'models/product_model.dart';
import 'widgets/product_card.dart';
import 'widgets/add_product_sheet.dart';

enum ProductSortOption {
  nameAZ('Name (A to Z)', Icons.sort_by_alpha_rounded),
  nameZA('Name (Z to A)', Icons.sort_by_alpha_rounded),
  priceHighToLow('Price: High to Low', Icons.trending_down_rounded),
  priceLowToHigh('Price: Low to High', Icons.trending_up_rounded),
  stockHighToLow('Stock: High to Low', Icons.inventory_2_rounded),
  stockLowToHigh('Stock: Low to High', Icons.warning_amber_rounded);

  final String label;
  final IconData icon;
  const ProductSortOption(this.label, this.icon);
}

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  String _selectedFilter = 'All';
  ProductSortOption _currentSort = ProductSortOption.nameAZ;
  int _selectedHeroMetricIndex = 0; // 0: All, 1: Active, 2: In Stock, 3: Out of Stock

  final List<String> _filterCategories = [
    'All',
    'Active',
    'Disabled',
    'Inactive',
    'In Stock',
    'Out of Stock',
    'handsfree',
    'Dummy',
    'New Testing',
    'New Vendor',
    'Women > Earrings',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('📱 [PRODUCTS SCREEN] Triggering full catalog, orders, and stats refresh...');
      ref.read(productsProvider.notifier).loadProducts(force: true);
      ref.read(ordersProvider.notifier).refreshOrders();
      ref.refresh(dashboardStatsProvider.future);
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 250) {
      ref.read(productsProvider.notifier).loadMoreProducts();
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

  List<ProductModel> _processProducts(List<ProductModel> products) {
    final query = _searchController.text.trim().toLowerCase();

    var filtered = products.where((product) {
      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.sku.toLowerCase().contains(query) ||
          product.categoryPath.toLowerCase().contains(query);

      final isOutOfStock = product.stock <= 0;

      final matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Active' && product.isActive) ||
          ((_selectedFilter == 'Inactive' || _selectedFilter == 'Disabled') && !product.isActive) ||
          (_selectedFilter == 'In Stock' && product.stock > 0) ||
          (_selectedFilter == 'Out of Stock' && isOutOfStock) ||
          product.categoryPath.toLowerCase().contains(_selectedFilter.toLowerCase());

      return matchesQuery && matchesFilter;
    }).toList();

    switch (_currentSort) {
      case ProductSortOption.nameAZ:
        filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case ProductSortOption.nameZA:
        filtered.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case ProductSortOption.priceHighToLow:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case ProductSortOption.priceLowToHigh:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case ProductSortOption.stockHighToLow:
        filtered.sort((a, b) => b.stock.compareTo(a.stock));
        break;
      case ProductSortOption.stockLowToHigh:
        filtered.sort((a, b) => a.stock.compareTo(b.stock));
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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: const [
                    Icon(Icons.sort_rounded, color: Color(0xFF0F172A), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Sort Products By',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...ProductSortOption.values.map((option) {
                  final isSelected = _currentSort == option;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() => _currentSort = option);
                      Navigator.pop(ctx);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? const Color(0xFFBFDBFE) : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            option.icon,
                            size: 18,
                            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              option.label,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? const Color(0xFF1E3A8A) : const Color(0xFF334155),
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(Icons.check_circle_rounded, color: Color(0xFF2563EB), size: 18),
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

  void _openAddProductSheet({ProductModel? product}) {
    HapticFeedback.mediumImpact();
    AddProductSheet.show(
      context,
      product: product,
      onSave: (savedProduct) {
        if (product != null) {
          ref.read(productsProvider.notifier).updateProduct(savedProduct);
          _showFeedbackSnackBar('Updated product "${savedProduct.name}"', Icons.check_circle_rounded, const Color(0xFF10B981));
        } else {
          ref.read(productsProvider.notifier).addProduct(savedProduct);
          _showFeedbackSnackBar('Added product "${savedProduct.name}"', Icons.add_circle_outline_rounded, const Color(0xFF2563EB));
        }
      },
    );
  }

  void _showFeedbackSnackBar(String message, IconData icon, Color iconColor) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF0F172A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _confirmToggleVisibility(ProductModel product) {
    HapticFeedback.mediumImpact();
    final targetVisibility = product.isActive ? 'HIDDEN' : 'VISIBLE';
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.55),
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: Colors.white,
        elevation: 16,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Circular amber icon matching screenshot
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF7ED), // Orange 50
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFF95700), // Orange 600
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Title matching screenshot: "VISIBILITY TOGGLE"
              const Text(
                'VISIBILITY TOGGLE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 10),

              // Subtitle matching screenshot: "Change product visibility to HIDDEN?"
              Text(
                'Change product visibility to $targetVisibility?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 26),

              // Buttons matching screenshot: CANCEL (grey text) + PROCEED (orange solid)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF95700), // Solid Orange
                      foregroundColor: Colors.white,
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      Navigator.pop(ctx);
                      final newActive = !product.isActive;
                      final result = await ref.read(productsProvider.notifier).toggleProductActive(product.id);
                      if (result.success) {
                        _showFeedbackSnackBar(
                          'Product "${product.name}" is now ${newActive ? "Active" : "Disabled"}',
                          newActive ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                          newActive ? const Color(0xFF10B981) : const Color(0xFF64748B),
                        );
                      } else {
                        final isAuthError = result.message.contains('401') ||
                            result.message.toLowerCase().contains('unauthorized') ||
                            result.message.toLowerCase().contains('token expired');
                        if (isAuthError) {
                          _showSessionExpiredDialog();
                        } else {
                          _showFeedbackSnackBar(
                            'Failed: ${result.message}',
                            Icons.error_outline_rounded,
                            const Color(0xFFEF4444),
                          );
                        }
                      }
                    },
                    child: const Text(
                      'PROCEED',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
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

  void _showSessionExpiredDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.lock_clock_rounded, color: Color(0xFFEF4444), size: 24),
            SizedBox(width: 10),
            Text('Session Expired', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ],
        ),
        content: const Text(
          'Your admin token has expired. Please log in again to enable/disable or delete products on the website.',
          style: TextStyle(fontSize: 13.5, color: Color(0xFF475569), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(authProvider.notifier).logout();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Log In Again', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteProduct(ProductModel product) {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 24),
            SizedBox(width: 10),
            Text(
              'Delete Product',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${product.name}" (${product.sku}) from your inventory?',
          style: const TextStyle(fontSize: 13.5, color: Color(0xFF475569), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await ref.read(productsProvider.notifier).deleteProduct(product.id);
              if (result.success) {
                _showFeedbackSnackBar('Deleted "${product.name}"', Icons.delete_forever_rounded, const Color(0xFFEF4444));
              } else {
                final isAuthError = result.message.contains('401') ||
                    result.message.toLowerCase().contains('unauthorized') ||
                    result.message.toLowerCase().contains('token expired');
                if (isAuthError) {
                  _showSessionExpiredDialog();
                } else {
                  _showFeedbackSnackBar(result.message, Icons.error_outline_rounded, const Color(0xFFEF4444));
                }
              }
            },
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final isLoading = ref.watch(isProductsLoadingProvider);
    final isFetchingMore = ref.watch(isProductsFetchingMoreProvider);
    final filteredProducts = _processProducts(products);

    // Auto-fetch if products are empty and not currently loading
    if (products.isEmpty && !isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(productsProvider.notifier).loadProducts();
        }
      });
    }

    final totalProducts = ref.watch(totalProductsCountProvider);
    final totalSold = ref.watch(totalSoldProductsCountProvider);

    debugPrint('📱 [PRODUCTS SCREEN UI BUILD] products: ${products.length} (filtered: ${filteredProducts.length}, isLoading: $isLoading) | totalProducts Hero: $totalProducts | totalSold Hero: $totalSold');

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
          'Products',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.4,
            color: Color(0xFF0F172A),
          ),
        ),
        actions: [
          // Add Product button
          IconButton(
            tooltip: 'Add Product',
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add_rounded, color: Color(0xFF2563EB), size: 20),
            ),
            onPressed: () => _openAddProductSheet(),
          ),
          // Sort button
          IconButton(
            tooltip: 'Sort Options',
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.swap_vert_rounded, color: Color(0xFF334155), size: 19),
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
            await Future.wait([
              ref.read(productsProvider.notifier).loadProducts(force: true),
              ref.refresh(dashboardStatsProvider.future),
              ref.read(ordersProvider.notifier).refreshOrders(),
            ]);
          },
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            slivers: [
              // 1. One Main Executive Hero Card with Dynamic Theme & Interactive Capsule Buttons
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                sliver: SliverToBoxAdapter(
                  child: _buildProductsHeroCard(
                    products: products,
                    totalProducts: totalProducts,
                    totalSold: totalSold,
                  ),
                ),
              ),

              // 2. Search Bar
              SliverToBoxAdapter(
                child: _buildSearchBar(),
              ),

              // 4. Filter Chips Carousel
              SliverToBoxAdapter(
                child: _buildFilterChipsCarousel(products, totalProducts: totalProducts),
              ),

              // 5. Results summary indicator
              SliverToBoxAdapter(
                child: _buildResultsSummaryBar(filteredProducts.length, totalProducts),
              ),

              // 6. Products List
              filteredProducts.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: isLoading
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: CircularProgressIndicator(color: Color(0xFF2563EB)),
                              ),
                            )
                          : _buildEmptyState(),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final product = filteredProducts[index];
                            return ProductCard(
                              product: product,
                              onTap: () => _openAddProductSheet(product: product),
                              onEdit: () => _openAddProductSheet(product: product),
                              onToggleActive: (_) => _confirmToggleVisibility(product),
                              onDelete: () => _confirmDeleteProduct(product),
                            );
                          },
                          childCount: filteredProducts.length,
                        ),
                      ),
                    ),

              // 7. Bottom Lazy Loading Indicator
              if (isFetchingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 90),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Loading more products...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                const SliverToBoxAdapter(
                  child: SizedBox(height: 80),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// One Main Executive Hero Card with dynamic background colors based on selected capsule
  Widget _buildProductsHeroCard({
    required List<ProductModel> products,
    required int totalProducts,
    required int totalSold,
  }) {
    final activeCount = products.where((p) => p.isActive).length;
    final inStockCount = products.where((p) => p.stock > 0).length;
    final outOfStockCount = products.where((p) => p.stock <= 0).length;

    String subtitle;
    String mainValue;
    String badgeText;
    Color badgeColor;
    Color badgeBgColor;
    List<Color> cardGradient;
    Color shadowColor;

    switch (_selectedHeroMetricIndex) {
      case 1: // Total Sold (Violet / Purple Theme)
        subtitle = 'TOTAL PRODUCTS SOLD';
        mainValue = '$totalSold Sold';
        badgeText = 'Units Sold: $totalSold';
        badgeColor = const Color(0xFFE9D5FF);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF581C87), // Purple 900
          Color(0xFF7E22CE), // Purple 700
          Color(0xFF9333EA), // Purple 600
        ];
        shadowColor = const Color(0xFF7E22CE);
        break;
      case 2: // Active (Emerald Green Theme)
        subtitle = 'ACTIVE CATALOG INVENTORY';
        mainValue = '$activeCount Active';
        badgeText = 'Published';
        badgeColor = const Color(0xFFA7F3D0);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF064E3B), // Emerald 900
          Color(0xFF059669), // Emerald 600
          Color(0xFF10B981), // Emerald 500
        ];
        shadowColor = const Color(0xFF059669);
        break;
      case 3: // In Stock (Indigo / Violet Theme)
        subtitle = 'PRODUCTS IN STOCK';
        mainValue = '$inStockCount In Stock';
        badgeText = 'Ready to Ship';
        badgeColor = const Color(0xFFC7D2FE);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF312E81), // Indigo 900
          Color(0xFF4F46E5), // Indigo 600
          Color(0xFF6366F1), // Indigo 500
        ];
        shadowColor = const Color(0xFF4F46E5);
        break;
      case 4: // Out of Stock (Rose / Crimson Theme)
        subtitle = 'DEPLETED / OUT OF STOCK';
        mainValue = '$outOfStockCount Out of Stock';
        badgeText = outOfStockCount > 0 ? 'Restock Needed' : 'All Stocked';
        badgeColor = const Color(0xFFFECDD3);
        badgeBgColor = Colors.white.withOpacity(0.18);
        cardGradient = const [
          Color(0xFF881337), // Rose 900
          Color(0xFFE11D48), // Rose 600
          Color(0xFFF43F5E), // Rose 500
        ];
        shadowColor = const Color(0xFFE11D48);
        break;
      case 0: // Total Products (Royal Blue Theme)
      default:
        subtitle = 'TOTAL STORE INVENTORY';
        mainValue = '$totalProducts Products';
        badgeText = 'Live Catalog';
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
                // Top Status Header Row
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
                            'Live Product Catalog',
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
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _selectedHeroMetricIndex = 1;
                          _selectedFilter = 'All';
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
                        decoration: BoxDecoration(
                          color: _selectedHeroMetricIndex == 1
                              ? Colors.white.withOpacity(0.32)
                              : Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _selectedHeroMetricIndex == 1
                                ? Colors.white
                                : Colors.white.withOpacity(0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.shopping_bag_rounded, size: 12, color: Colors.white),
                            const SizedBox(width: 5),
                            Text(
                              'Total Sold: $totalSold',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.2,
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

                const SizedBox(height: 18),

                // Interactive capsule buttons
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 0,
                            label: 'Total ($totalProducts)',
                            icon: Icons.inventory_2_rounded,
                            filterValue: 'All',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 1,
                            label: 'Total Sold ($totalSold)',
                            icon: Icons.shopping_bag_rounded,
                            filterValue: 'All',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 2,
                            label: 'Active ($activeCount)',
                            icon: Icons.check_circle_outline_rounded,
                            filterValue: 'Active',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 3,
                            label: 'In Stock ($inStockCount)',
                            icon: Icons.storefront_outlined,
                            filterValue: 'In Stock',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildHeroCapsule(
                            index: 4,
                            label: 'Out ($outOfStockCount)',
                            icon: Icons.warning_amber_rounded,
                            filterValue: 'Out of Stock',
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8.5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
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
              size: 14,
              color: isSelected ? const Color(0xFF0F172A) : Colors.white,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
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
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(fontSize: 13.5, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: 'Search products...',
          hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
          prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF64748B)),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF64748B)),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        ),
      ),
    );
  }

  Widget _buildFilterChipsCarousel(List<ProductModel> allProducts, {required int totalProducts}) {
    int getCount(String filter) {
      if (filter == 'All') return totalProducts;
      if (filter == 'Active') return allProducts.where((p) => p.isActive).length;
      if (filter == 'Inactive') return allProducts.where((p) => !p.isActive).length;
      if (filter == 'In Stock') return allProducts.where((p) => p.stock > 0).length;
      if (filter == 'Out of Stock') return allProducts.where((p) => p.stock <= 0).length;
      return allProducts.where((p) => p.categoryPath.toLowerCase().contains(filter.toLowerCase())).length;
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
          final count = getCount(filter);

          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _selectedFilter = filter);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                          color: const Color(0xFF0F172A).withValues(alpha: 0.2),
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
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white.withValues(alpha: 0.2) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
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

  Widget _buildResultsSummaryBar(int count, int total) {
    final isFiltered = _selectedFilter != 'All' || _searchController.text.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'Showing $count products',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF334155),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isFiltered) ...[
                  const SizedBox(width: 6),
                  Text(
                    '(of $total)',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: _showSortBottomSheet,
                child: Row(
                  children: [
                    Icon(_currentSort.icon, size: 14, color: const Color(0xFF2563EB)),
                    const SizedBox(width: 4),
                    Text(
                      _currentSort.label,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
              if (isFiltered) ...[
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    setState(() {
                      _selectedFilter = 'All';
                      _searchController.clear();
                      _currentSort = ProductSortOption.nameAZ;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Clear',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFEF4444),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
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
              'No Products Found',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'We couldn\'t find any products matching your search keywords or selected filter.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _selectedFilter = 'All';
                  _searchController.clear();
                });
              },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset Filters', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
