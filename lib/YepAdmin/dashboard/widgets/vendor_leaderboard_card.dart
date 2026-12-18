import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/store_owners/models/store_owner_model.dart';
import 'package:yep_admin/providers/store_owners_provider.dart';

class VendorLeaderboardCard extends ConsumerWidget {
  final List<Map<String, dynamic>>? vendors;

  const VendorLeaderboardCard({super.key, this.vendors});

  static String _formatNumber(num value) {
    final intVal = value.round();
    final s = intVal.toString();
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return s.replaceAllMapped(reg, (Match m) => '${m[1]},');
  }

  static final List<Map<String, dynamic>> _defaultWebsiteVendors = [
    {
      'rank': 1,
      'storeName': "ZEESHAN'S STORE...",
      'name': "ZEESHAN'S STORE...",
      'ownerName': 'ZEESHAN HAIDER',
      'email': 'ZEESHANZEROONE1@GMAIL.COM',
      'username': 'zeeshanzeroone1',
      'volumeSold': 1,
      'units': 1,
      'revenue': 1212122,
      'initials': 'ZE',
      'imageUrl': null,
    },
    {
      'rank': 2,
      'storeName': "ZEESHAN'S STORE",
      'name': "ZEESHAN'S STORE",
      'ownerName': 'ZEESHAN HAIDER',
      'email': 'ZEESHANZEROONE@GMAIL.COM',
      'username': 'zeeshanzeroone',
      'volumeSold': 70,
      'units': 70,
      'revenue': 442160,
      'initials': 'ZS',
      'imageUrl': null,
    },
    {
      'rank': 3,
      'storeName': "THE SUMMER'S STORE...",
      'name': "THE SUMMER'S STORE...",
      'ownerName': 'THE SUMMER STYLE1',
      'email': 'STOREVENDOR@YEP.COM',
      'username': 'storevendor',
      'volumeSold': 1,
      'units': 1,
      'revenue': 3000,
      'initials': 'TH',
      'imageUrl': null,
    },
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storeOwnersState = ref.watch(storeOwnersProvider);
    final allVendors = storeOwnersState.owners;

    if (allVendors.isEmpty &&
        !storeOwnersState.isLoading &&
        !storeOwnersState.hasLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(storeOwnersProvider.notifier).loadVendors();
      });
    }

    // Determine vendor list:
    // 1. If vendors provided from stats, use them
    // 2. Otherwise if allVendors has records with totalSales > 0, use them
    // 3. Fallback to website leaderboard records
    List<Map<String, dynamic>> displayVendors = [];

    if (vendors != null && vendors!.isNotEmpty) {
      displayVendors = List<Map<String, dynamic>>.from(vendors!).take(5).toList();
    } else if (allVendors.any((v) => v.totalSales > 0)) {
      final sorted = List<StoreOwnerModel>.from(allVendors)
        ..sort((a, b) => b.totalSales.compareTo(a.totalSales));
      displayVendors = sorted.take(5).map((v) => {
        'id': v.id,
        'storeName': v.storeName,
        'name': v.storeName,
        'username': v.username,
        'ownerName': v.ownerName,
        'email': v.email,
        'volumeSold': v.totalOrders > 0 ? v.totalOrders : (v.totalProducts > 0 ? v.totalProducts : 1),
        'units': v.totalOrders > 0 ? v.totalOrders : (v.totalProducts > 0 ? v.totalProducts : 1),
        'revenue': v.totalSales,
        'imageUrl': v.imageUrl,
        'initials': v.initials,
      }).toList();
    } else {
      displayVendors = _defaultWebsiteVendors;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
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
              // Card Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Vendor & Store Leaderboard',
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
                          'Top performing vendor stores',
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: const Text(
                      'TOP 5 STORES',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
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
                child: Row(
                  children: const [
                    Expanded(
                      child: Text(
                        'RANK & VENDOR STORE',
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
                      'REVENUE & VOLUME',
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

              if (displayVendors.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No vendor leaderboard data available',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: displayVendors.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 14, color: Color(0xFFF8FAFC)),
                  itemBuilder: (context, index) {
                    final vendor = displayVendors[index];
                    final int rank = (vendor['rank'] is int) ? vendor['rank'] as int : (index + 1);

                    final String storeName =
                        (vendor['storeName'] ??
                                vendor['name'] ??
                                (vendor['store'] is Map
                                    ? vendor['store']['name']
                                    : null) ??
                                'Unknown Store')
                            .toString();

                    final String username =
                        (vendor['username'] ??
                                (vendor['store'] is Map
                                    ? vendor['store']['username']
                                    : null) ??
                                '')
                            .toString();

                    final String ownerName =
                        (vendor['ownerName'] ??
                                vendor['firstname'] ??
                                vendor['vendorName'] ??
                                'Vendor')
                            .toString();

                    final String email = (vendor['email'] ?? '').toString();

                    final num units =
                        num.tryParse(vendor['units']?.toString() ?? '') ??
                        num.tryParse(vendor['volumeSold']?.toString() ?? '') ??
                        num.tryParse(vendor['salesCount']?.toString() ?? '') ??
                        num.tryParse(
                          vendor['productsSold']?.toString() ?? '',
                        ) ??
                        num.tryParse(vendor['totalOrders']?.toString() ?? '') ??
                        1;

                    final num revenue =
                        num.tryParse(vendor['revenue']?.toString() ?? '') ??
                        num.tryParse(vendor['totalSales']?.toString() ?? '') ??
                        num.tryParse(
                          vendor['grossRevenue']?.toString() ?? '',
                        ) ??
                        0;

                    // Rank badge colors matching website: #1 Blue, #2 Dark/Slate, #3 Amber
                    final Color rankBg = rank == 1
                        ? const Color(0xFFEFF6FF)
                        : rank == 2
                        ? const Color(0xFFF1F5F9)
                        : rank == 3
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFFF8FAFC);

                    final Color rankText = rank == 1
                        ? const Color(0xFF2563EB)
                        : rank == 2
                        ? const Color(0xFF0F172A)
                        : rank == 3
                        ? const Color(0xFFD97706)
                        : const Color(0xFF64748B);

                    // 1. Extract image directly
                    String? imageUrl = StoreOwnerModel.extractImageUrl(vendor);

                    // 2. Cross-reference with allVendors
                    if (imageUrl == null || imageUrl.isEmpty) {
                      final vendorId =
                          vendor['_id']?.toString() ??
                          vendor['id']?.toString() ??
                          vendor['vendorId']?.toString();

                      StoreOwnerModel? matched;
                      if (vendorId != null && vendorId.isNotEmpty) {
                        matched = allVendors
                            .where((v) => v.id == vendorId)
                            .firstOrNull;
                      }
                      if (matched == null && storeName.isNotEmpty) {
                        matched = allVendors
                            .where(
                              (v) =>
                                  v.name.trim().toLowerCase() ==
                                      storeName.trim().toLowerCase() ||
                                  v.username.trim().toLowerCase() ==
                                      username.trim().toLowerCase() ||
                                  (email.isNotEmpty && v.email.trim().toLowerCase() == email.trim().toLowerCase()),
                            )
                            .firstOrNull;
                      }
                      if (matched != null) {
                        imageUrl = matched.imageUrl;
                      }
                    }

                    // Resolve initials
                    String? initials = vendor['initials']?.toString();
                    if (initials == null || initials.isEmpty) {
                      final clean = storeName.replaceAll(RegExp(r"[^a-zA-Z0-9\s]"), '').trim();
                      final words = clean.split(RegExp(r'\s+'));
                      if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
                        initials = '${words[0][0]}${words[1][0]}'.toUpperCase();
                      } else if (clean.length >= 2) {
                        initials = clean.substring(0, 2).toUpperCase();
                      } else if (clean.isNotEmpty) {
                        initials = clean[0].toUpperCase();
                      }
                    }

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
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: rankText,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Vendor Image / Avatar Thumbnail
                        VendorAvatarThumbnail(
                          imageUrl: imageUrl,
                          name: storeName.isNotEmpty ? storeName : ownerName,
                          fallbackInitials: initials,
                          size: 40,
                        ),
                        const SizedBox(width: 10),

                        // Store & Vendor Name
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                storeName.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.2,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2.5),
                              Text(
                                'OWNER: ${ownerName.toUpperCase()}${email.isNotEmpty ? ' • ${email.toUpperCase()}' : ''}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.1,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Right: Revenue & Volume Sold
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'RS ${_formatNumber(revenue)}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                                color: Color(0xFF2563EB),
                                letterSpacing: -0.3,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3E8FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$units units',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF9333EA),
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

class VendorAvatarThumbnail extends StatefulWidget {
  final String? imageUrl;
  final String name;
  final double size;
  final String? fallbackInitials;

  const VendorAvatarThumbnail({
    super.key,
    required this.imageUrl,
    required this.name,
    this.size = 40,
    this.fallbackInitials,
  });

  @override
  State<VendorAvatarThumbnail> createState() => _VendorAvatarThumbnailState();
}

class _VendorAvatarThumbnailState extends State<VendorAvatarThumbnail> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final originalUrl = widget.imageUrl?.trim();
    final hasValidUrl = originalUrl != null && originalUrl.isNotEmpty && !originalUrl.contains('default-store');

    if (!hasValidUrl) {
      return _buildFallback();
    }

    String currentUrl = originalUrl;
    if (_attempt == 1) {
      if (originalUrl.contains('api.yourearningpartner.com/')) {
        currentUrl = originalUrl.replaceFirst(
          'api.yourearningpartner.com/',
          'yourearningpartner.com/',
        );
      } else if (originalUrl.contains('yourearningpartner.com/')) {
        currentUrl = originalUrl.replaceFirst(
          'yourearningpartner.com/',
          'api.yourearningpartner.com/',
        );
      }
    }

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipOval(
        child: Image.network(
          currentUrl,
          width: widget.size,
          height: widget.size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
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
    String initials = widget.fallbackInitials?.trim() ?? '';
    if (initials.isEmpty) {
      final clean = widget.name.replaceAll(RegExp(r"[^a-zA-Z0-9\s]"), '').trim();
      final words = clean.split(RegExp(r'\s+'));
      if (words.length >= 2 && words[0].isNotEmpty && words[1].isNotEmpty) {
        initials = '${words[0][0]}${words[1][0]}'.toUpperCase();
      } else if (clean.length >= 2) {
        initials = clean.substring(0, 2).toUpperCase();
      } else if (clean.isNotEmpty) {
        initials = clean[0].toUpperCase();
      } else {
        initials = 'V';
      }
    }

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: widget.size * 0.38,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF2563EB),
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
