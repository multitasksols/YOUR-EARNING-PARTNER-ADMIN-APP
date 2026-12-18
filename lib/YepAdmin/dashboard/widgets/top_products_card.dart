import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/products/models/product_model.dart';
import 'package:yep_admin/providers/products_provider.dart';

class TopProductsCard extends ConsumerWidget {
  final List<Map<String, dynamic>> products;
  
  const TopProductsCard({super.key, required this.products});

  static String _formatNumber(num value) {
    final intVal = value.round();
    final s = intVal.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return s.replaceAllMapped(reg, (Match m) => '${m[1]},');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allProducts = ref.watch(productsProvider);
    if (allProducts.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(productsProvider.notifier).loadProducts();
      });
    }

    // Show only up to 5 top products
    final displayProducts = products.take(5).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth > 520;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row matching website exactly
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Top Performing Products',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                            letterSpacing: -0.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Best selling items ranked by total revenue',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: const Text(
                      'TOP 5 LEADERBOARD',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF059669),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Table Column Headers
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: isWide
                    ? Row(
                        children: const [
                          Expanded(
                            flex: 5,
                            child: Text(
                              'RANK & PRODUCT',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF94A3B8),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Center(
                              child: Text(
                                'UNITS SOLD',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF94A3B8),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'TOTAL REVENUE',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF94A3B8),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: const [
                          Expanded(
                            child: Text(
                              'RANK & PRODUCT',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF94A3B8),
                                letterSpacing: 0.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'REVENUE & UNITS',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF94A3B8),
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 8),
              const Divider(height: 1, color: Color(0xFFF1F5F9)),
              const SizedBox(height: 6),

              if (displayProducts.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No top performing products data available',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayProducts.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 16, color: Color(0xFFF8FAFC)),
                  itemBuilder: (context, index) {
                    final item = displayProducts[index];
                    final int rank = index + 1;
                    final String name = (item['name'] ??
                            (item['product'] is Map ? item['product']['name'] : null) ??
                            'Unknown Product')
                        .toString();

                    final int unitsSold = int.tryParse(
                      (item['salesCount'] ??
                              item['unitsSold'] ??
                              item['count'] ??
                              item['quantity'] ??
                              '0')
                          .toString(),
                    ) ?? 0;

                    final double rev = double.tryParse(
                      (item['revenue'] ??
                              item['totalRevenue'] ??
                              item['sales'] ??
                              item['amount'] ??
                              '0')
                          .toString(),
                    ) ?? 0.0;

                    // Rank badge colors matching website
                    final Color rankBg = rank == 1
                        ? const Color(0xFFFEF3C7)
                        : rank == 2
                            ? const Color(0xFFEFF6FF)
                            : rank == 3
                                ? const Color(0xFFFFF7ED)
                                : const Color(0xFFF1F5F9);

                    final Color rankText = rank == 1
                        ? const Color(0xFFD97706)
                        : rank == 2
                            ? const Color(0xFF2563EB)
                            : rank == 3
                                ? const Color(0xFFEA580C)
                                : const Color(0xFF64748B);

                    // 1. Extract image, SKU, price from item
                    String? imageUrl = ProductModel.extractImageUrl(item);
                    String sku = (item['sku'] ??
                            (item['product'] is Map ? item['product']['sku'] : null) ??
                            '')
                        .toString();
                    double price = double.tryParse(
                      (item['price'] ??
                              (item['product'] is Map ? item['product']['price'] : null) ??
                              '0')
                          .toString(),
                    ) ?? 0.0;

                    // 2. Cross-reference with allProducts catalog
                    final productId = item['_id']?.toString() ??
                        item['id']?.toString() ??
                        item['productId']?.toString() ??
                        (item['product'] is Map ? item['product']['_id']?.toString() : null);

                    ProductModel? matchedProduct;
                    if (productId != null && productId.isNotEmpty) {
                      matchedProduct = allProducts.where((p) => p.id == productId).firstOrNull;
                    }
                    if (matchedProduct == null && name.isNotEmpty && name != 'Unknown Product') {
                      matchedProduct = allProducts.where((p) =>
                          p.name.trim().toLowerCase() == name.trim().toLowerCase()).firstOrNull;
                    }

                    if (matchedProduct != null) {
                      if (imageUrl == null || imageUrl.isEmpty) {
                        imageUrl = matchedProduct.imageUrl;
                      }
                      if (sku.isEmpty) {
                        sku = matchedProduct.sku;
                      }
                      if (price <= 0) {
                        price = matchedProduct.price;
                      }
                    }

                    // Subtitle formatting
                    String subtitle = '';
                    if (sku.isNotEmpty && price > 0) {
                      subtitle = 'SKU: $sku • RS ${_formatNumber(price)}';
                    } else if (sku.isNotEmpty) {
                      subtitle = 'SKU: $sku';
                    } else if (price > 0) {
                      subtitle = 'RS ${_formatNumber(price)}';
                    } else {
                      subtitle = item['category']?.toString() ?? 'Product';
                    }

                    if (isWide) {
                      // Desktop / Tablet wide table row
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Rank & Product Column
                          Expanded(
                            flex: 5,
                            child: Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: rankBg,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '#$rank',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: rankText,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ProductImageThumbnail(
                                  imageUrl: imageUrl,
                                  fallbackColor: rankText,
                                  size: 42,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF0F172A),
                                          height: 1.25,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitle,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF64748B),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Units Sold Column
                          Expanded(
                            flex: 3,
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEEF2FF),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '$unitsSold items',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Total Revenue Column
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                'RS ${_formatNumber(rev)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic,
                                  color: Color(0xFF059669),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    // Mobile Screen Optimized Row (Prevents any text truncation!)
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Rank badge
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: rankBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '#$rank',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: rankText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Product Image
                        ProductImageThumbnail(
                          imageUrl: imageUrl,
                          fallbackColor: rankText,
                          size: 42,
                        ),
                        const SizedBox(width: 10),

                        // Product Title & Subtitle with MAXIMUM room
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Right Side: Revenue and Units Sold
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'RS ${_formatNumber(rev)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                fontStyle: FontStyle.italic,
                                color: Color(0xFF059669),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$unitsSold items',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4F46E5),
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
      },
    );
  }
}

class ProductImageThumbnail extends StatefulWidget {
  final String? imageUrl;
  final Color fallbackColor;
  final double size;

  const ProductImageThumbnail({
    super.key,
    required this.imageUrl,
    required this.fallbackColor,
    this.size = 44,
  });

  @override
  State<ProductImageThumbnail> createState() => _ProductImageThumbnailState();
}

class _ProductImageThumbnailState extends State<ProductImageThumbnail> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final originalUrl = widget.imageUrl?.trim();
    if (originalUrl == null || originalUrl.isEmpty) {
      return _buildFallback();
    }

    String currentUrl = originalUrl;
    if (_attempt == 1) {
      if (originalUrl.contains('api.yourearningpartner.com/')) {
        currentUrl = originalUrl.replaceFirst('api.yourearningpartner.com/', 'yourearningpartner.com/');
      } else if (originalUrl.contains('yourearningpartner.com/')) {
        currentUrl = originalUrl.replaceFirst('yourearningpartner.com/', 'api.yourearningpartner.com/');
      }
    }

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Image.network(
          currentUrl,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            debugPrint('Failed to load product image: $currentUrl, error: $error');
            if (_attempt < 1) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _attempt++);
              });
            }
            return _buildFallback();
          },
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: widget.fallbackColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Icon(
          Icons.inventory_2_rounded,
          size: widget.size * 0.45,
          color: widget.fallbackColor,
        ),
      ),
    );
  }
}
