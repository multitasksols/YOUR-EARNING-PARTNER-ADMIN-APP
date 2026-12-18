import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yep_admin/providers/store_owners_provider.dart';
import 'package:yep_admin/YepAdmin/store_owners/models/store_owner_model.dart';
import 'widgets/store_owner_card.dart';
import 'widgets/store_owner_detail_sheet.dart';
import 'widgets/onboard_owner_sheet.dart';

enum OwnerSortOption {
  nameAZ('Name (A-Z)', Icons.sort_by_alpha_rounded),
  nameZA('Name (Z-A)', Icons.sort_by_alpha_rounded),
  handle('Handle (@)', Icons.alternate_email_rounded),
  status('Status', Icons.filter_alt_outlined);

  final String label;
  final IconData icon;
  const OwnerSortOption(this.label, this.icon);
}

class StoreOwnersScreen extends ConsumerStatefulWidget {
  const StoreOwnersScreen({super.key});

  @override
  ConsumerState<StoreOwnersScreen> createState() => _StoreOwnersScreenState();
}

class _StoreOwnersScreenState extends ConsumerState<StoreOwnersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  OwnerSortOption _currentSort = OwnerSortOption.nameAZ;
  int _selectedHeroIndex = 0; // 0: All, 1: Active, 2: Suspended, 3: Blocked

  final List<String> _filters = [
    'All',
    'Active',
    'Pending',
    'Suspended',
    'Blocked',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(storeOwnersProvider.notifier).loadVendors();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<StoreOwnerModel> _getFilteredAndSortedOwners(
    List<StoreOwnerModel> owners,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    final isAll =
        _selectedFilter == 'All' ||
        _selectedFilter == 'All Owners' ||
        _selectedFilter.isEmpty;

    final filtered = owners.where((owner) {
      final matchesQuery =
          query.isEmpty ||
          owner.name.toLowerCase().contains(query) ||
          owner.email.toLowerCase().contains(query) ||
          owner.username.toLowerCase().contains(query) ||
          owner.phone.toLowerCase().contains(query);

      final matchesFilter =
          isAll ||
          (_selectedFilter.toLowerCase() == 'active' &&
              owner.status == OwnerStatus.active) ||
          (_selectedFilter.toLowerCase() == 'pending' &&
              owner.status == OwnerStatus.pending) ||
          (_selectedFilter.toLowerCase() == 'suspended' &&
              owner.status == OwnerStatus.suspended) ||
          (_selectedFilter.toLowerCase() == 'blocked' &&
              owner.status == OwnerStatus.blocked);

      return matchesQuery && matchesFilter;
    }).toList();

    switch (_currentSort) {
      case OwnerSortOption.nameAZ:
        filtered.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case OwnerSortOption.nameZA:
        filtered.sort(
          (a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()),
        );
        break;
      case OwnerSortOption.handle:
        filtered.sort(
          (a, b) =>
              a.username.toLowerCase().compareTo(b.username.toLowerCase()),
        );
        break;
      case OwnerSortOption.status:
        filtered.sort((a, b) => a.status.index.compareTo(b.status.index));
        break;
    }

    return filtered;
  }

  void _showOnboardOwnerSheet({StoreOwnerModel? owner}) {
    OnboardOwnerSheet.show(
      context,
      owner: owner,
      onSave: (savedOwner) async {
        if (owner == null) {
          final result = await ref
              .read(storeOwnersProvider.notifier)
              .addVendor(savedOwner);
          if (result.success) {
            _showToast(
              'Store owner onboarded successfully',
              const Color(0xFF10B981),
            );
          } else {
            _showToast('Failed: ${result.message}', const Color(0xFFEF4444));
          }
        } else {
          final result = await ref
              .read(storeOwnersProvider.notifier)
              .updateVendor(savedOwner);
          if (result.success) {
            _showToast('Store owner profile updated', const Color(0xFF10B981));
          } else {
            _showToast('Failed: ${result.message}', const Color(0xFFEF4444));
          }
        }
      },
    );
  }

  void _showDetailSheet(StoreOwnerModel owner) {
    StoreOwnerDetailSheet.show(
      context,
      owner: owner,
      onEdit: () {
        Navigator.pop(context);
        _showOnboardOwnerSheet(owner: owner);
      },
      onToggleStatus: () async {
        final result = await ref
            .read(storeOwnersProvider.notifier)
            .toggleSuspend(owner.id);
        if (result.success) {
          _showToast(result.message, const Color(0xFF10B981));
        } else {
          _showToast('Failed: ${result.message}', const Color(0xFFEF4444));
        }
      },
      onDelete: () async {
        final result = await ref
            .read(storeOwnersProvider.notifier)
            .deleteOwner(owner.id);
        if (result.success) {
          _showToast('Owner deleted from platform', const Color(0xFFEF4444));
        } else {
          _showToast('Failed: ${result.message}', const Color(0xFFEF4444));
        }
      },
    );
  }

  void _showToast(String message, Color color) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSortBottomSheet() {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sort Vendors By',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 16),
              ...OwnerSortOption.values.map((option) {
                final isSelected = _currentSort == option;
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    option.icon,
                    color: isSelected
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF64748B),
                  ),
                  title: Text(
                    option.label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : const Color(0xFF334155),
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF2563EB),
                          size: 20,
                        )
                      : null,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _currentSort = option);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final storeOwnersState = ref.watch(storeOwnersProvider);
    final owners = storeOwnersState.owners;
    final isLoading = storeOwnersState.isLoading;
    final hasLoaded = storeOwnersState.hasLoaded;
    final errorMessage = storeOwnersState.error;
    final filteredOwners = _getFilteredAndSortedOwners(owners);

    final totalOwners = ref.watch(totalOwnersCountProvider);
    final activeOwners = ref.watch(activeOwnersCountProvider);
    final suspendedOwners = ref.watch(suspendedOwnersCountProvider);
    final blockedOwners = ref.watch(blockedOwnersCountProvider);
    final pendingOwners = ref.watch(pendingOwnersCountProvider);

    final Widget body;
    if (isLoading && owners.isEmpty) {
      body = _buildLoadingState();
    } else if (errorMessage != null && owners.isEmpty) {
      body = _buildErrorState(errorMessage);
    } else if (hasLoaded && owners.isEmpty) {
      body = _buildEmptyState(
        message:
            _searchController.text.trim().isEmpty && _selectedFilter == 'All'
            ? 'No store owners have been added yet.'
            : 'Try adjusting your search or filters.',
      );
    } else {
      body = SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF2563EB),
          backgroundColor: Colors.white,
          onRefresh: () async {
            HapticFeedback.lightImpact();
            await ref
                .read(storeOwnersProvider.notifier)
                .loadVendors(force: true);
            setState(() {
              _selectedFilter = 'All';
            });
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              if (errorMessage != null)
                SliverToBoxAdapter(child: _buildErrorBanner(errorMessage)),
              SliverToBoxAdapter(
                child: _buildVendorsHeroCard(
                  total: totalOwners,
                  active: activeOwners,
                  suspended: suspendedOwners,
                  blocked: blockedOwners,
                ),
              ),
              SliverToBoxAdapter(child: _buildSectionHeader()),
              SliverToBoxAdapter(child: _buildSearchBar()),
              SliverToBoxAdapter(
                child: _buildFilterChipsCarousel(
                  totalOwners,
                  activeOwners,
                  suspendedOwners,
                  blockedOwners,
                  pendingOwners,
                ),
              ),
              filteredOwners.isEmpty
                  ? SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(
                        message: 'Try adjusting your search or filters.',
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final owner = filteredOwners[index];
                          return StoreOwnerCard(
                            key: ValueKey(owner.id),
                            owner: owner,
                            onTap: () => _showDetailSheet(owner),
                            onEdit: () => _showOnboardOwnerSheet(owner: owner),
                            onToggleStatus: () async {
                              final result = await ref
                                  .read(storeOwnersProvider.notifier)
                                  .toggleSuspend(owner.id);
                              if (result.success) {
                                _showToast(
                                  result.message,
                                  const Color(0xFF10B981),
                                );
                              } else {
                                _showToast(
                                  'Failed: ${result.message}',
                                  const Color(0xFFEF4444),
                                );
                              }
                            },
                            onDelete: () async {
                              final result = await ref
                                  .read(storeOwnersProvider.notifier)
                                  .deleteOwner(owner.id);
                              if (result.success) {
                                _showToast(
                                  'Owner deleted from platform',
                                  const Color(0xFFEF4444),
                                );
                              } else {
                                _showToast(
                                  'Failed: ${result.message}',
                                  const Color(0xFFEF4444),
                                );
                              }
                            },
                            onToggleBlock: () async {
                              final result = await ref
                                  .read(storeOwnersProvider.notifier)
                                  .toggleBlock(owner.id);
                              if (result.success) {
                                _showToast(
                                  result.message,
                                  const Color(0xFF10B981),
                                );
                              } else {
                                _showToast(
                                  'Failed: ${result.message}',
                                  const Color(0xFFEF4444),
                                );
                              }
                            },
                          );
                        }, childCount: filteredOwners.length),
                      ),
                    ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        titleSpacing: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(
              Icons.menu_rounded,
              color: Color(0xFF0F172A),
              size: 24,
            ),
            tooltip: 'Open Navigation Drawer',
            onPressed: () {
              HapticFeedback.lightImpact();
              ctx.findRootAncestorStateOfType<ScaffoldState>()?.openDrawer();
            },
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'STORE OWNERS',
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
              'MANAGE PLATFORM VENDORS',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                color: Colors.grey,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sort Options',
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.swap_vert_rounded,
                  color: Color(0xFF334155),
                  size: 23,
                ),
                if (_currentSort != OwnerSortOption.nameAZ)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2563EB),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showSortBottomSheet,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: body,
    );
  }

  Widget _buildVendorsHeroCard({
    required int total,
    required int active,
    required int suspended,
    required int blocked,
  }) {
    String subtitle;
    String mainValue;
    String badgeText;
    Color badgeColor;
    List<Color> cardGradient;
    Color shadowColor;

    final activeRate = total > 0 ? ((active / total) * 100).round() : 0;

    switch (_selectedHeroIndex) {
      case 1: // Active Vendors (Emerald Green)
        subtitle = 'ACTIVE COMMERCE SELLERS';
        mainValue = '$active Active';
        badgeText = '$activeRate% Active';
        badgeColor = const Color(0xFF34D399);
        cardGradient = const [
          Color(0xFF064E3B), // Emerald 900
          Color(0xFF059669), // Emerald 600
          Color(0xFF10B981), // Emerald 500
        ];
        shadowColor = const Color(0xFF059669);
        break;
      case 2: // Suspended (Amber)
        subtitle = 'SUSPENDED STORE OPERATIONS';
        mainValue = '$suspended Suspended';
        badgeText = 'Needs Review';
        badgeColor = const Color(0xFFFBBF24);
        cardGradient = const [
          Color(0xFF78350F), // Amber 900
          Color(0xFFD97706), // Amber 600
          Color(0xFFF59E0B), // Amber 500
        ];
        shadowColor = const Color(0xFFD97706);
        break;
      case 3: // Blocked (Rose / Crimson)
        subtitle = 'BLOCKED / RESTRICTED SELLERS';
        mainValue = '$blocked Blocked';
        badgeText = 'Access Revoked';
        badgeColor = const Color(0xFFFB7185);
        cardGradient = const [
          Color(0xFF881337), // Rose 900
          Color(0xFFE11D48), // Rose 600
          Color(0xFFF43F5E), // Rose 500
        ];
        shadowColor = const Color(0xFFE11D48);
        break;
      case 0: // Total Vendors (Royal Blue / Indigo)
      default:
        subtitle = 'PLATFORM VENDOR DIRECTORY';
        mainValue = '$total Vendors';
        badgeText = 'Live Stores';
        badgeColor = const Color(0xFF60A5FA);
        cardGradient = const [
          Color(0xFF1E3A8A), // Blue 900
          Color(0xFF2563EB), // Blue 600
          Color(0xFF3B82F6), // Blue 500
        ];
        shadowColor = const Color(0xFF2563EB);
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cardGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.32),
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
            left: 140,
            bottom: -40,
            child: Container(
              width: 110,
              height: 110,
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
                // Top Status Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.fiber_manual_record,
                            size: 8,
                            color: Color(0xFF4ADE80),
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Platform Operations',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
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
                        ref
                            .read(storeOwnersProvider.notifier)
                            .loadVendors(force: true);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.sync_rounded,
                              size: 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Live Sync',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Selected Metric Display
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Column(
                    key: ValueKey<int>(_selectedHeroIndex),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 10.5,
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: badgeColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: badgeColor.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.arrow_upward_rounded,
                                  size: 11,
                                  color: badgeColor,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  badgeText,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: badgeColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 3 Mini Stats Row
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildHeroMiniStat(
                        'Total Stores',
                        '$total',
                        Icons.storefront_rounded,
                      ),
                      _buildHeroDivider(),
                      _buildHeroMiniStat(
                        'Active',
                        '$active',
                        Icons.check_circle_outline_rounded,
                      ),
                      _buildHeroDivider(),
                      _buildHeroMiniStat(
                        'Suspended',
                        '$suspended',
                        Icons.pause_circle_outline_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Interactive Capsule Selector Row
                Row(
                  children: [
                    _buildCapsuleButton(0, 'All', total, 'All'),
                    const SizedBox(width: 6),
                    _buildCapsuleButton(1, 'Active', active, 'Active'),
                    const SizedBox(width: 6),
                    _buildCapsuleButton(2, 'Suspended', suspended, 'Suspended'),
                    const SizedBox(width: 6),
                    _buildCapsuleButton(3, 'Blocked', blocked, 'Blocked'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCapsuleButton(
    int index,
    String label,
    int count,
    String filterKey,
  ) {
    final isSelected = _selectedHeroIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() {
            _selectedHeroIndex = index;
            _selectedFilter = filterKey;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.22),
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
          alignment: Alignment.center,
          child: Text(
            '$label ($count)',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? const Color(0xFF0F172A) : Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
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
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 9.5,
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
              fontSize: 13,
              fontWeight: FontWeight.w800,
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

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Vendors & Owners',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2),
                Text(
                  'Manage platform sellers',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            onPressed: () => _showOnboardOwnerSheet(),
            icon: const Icon(Icons.person_add_rounded, size: 16),
            label: const Text(
              'Add Owner',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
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
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 14, right: 8),
            child: Icon(
              Icons.search_rounded,
              size: 20,
              color: Color(0xFF94A3B8),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                hintText: 'Search vendors by name, handle...',
                hintStyle: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.close_rounded,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
              onPressed: () {
                _searchController.clear();
                setState(() {});
              },
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChipsCarousel(
    int total,
    int active,
    int suspended,
    int blocked,
    int pending,
  ) {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;

          int count = 0;
          switch (filter) {
            case 'All':
              count = total;
              break;
            case 'Active':
              count = active;
              break;
            case 'Suspended':
              count = suspended;
              break;
            case 'Blocked':
              count = blocked;
              break;
            case 'Pending':
              count = pending;
              break;
          }

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _selectedFilter = filter;
                    if (filter == 'All') _selectedHeroIndex = 0;
                    if (filter == 'Active') _selectedHeroIndex = 1;
                    if (filter == 'Suspended') _selectedHeroIndex = 2;
                    if (filter == 'Blocked') _selectedHeroIndex = 3;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF2563EB) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE2E8F0),
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFF2563EB,
                              ).withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    children: [
                      Text(
                        filter,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.2)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Shimmer.fromColors(
                baseColor: const Color(0xFFE2E8F0),
                highlightColor: const Color(0xFFF8FAFC),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE2E8F0),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Shimmer.fromColors(
                baseColor: const Color(0xFFE2E8F0),
                highlightColor: const Color(0xFFF8FAFC),
                child: Container(
                  width: 190,
                  height: 16,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Shimmer.fromColors(
                baseColor: const Color(0xFFE2E8F0),
                highlightColor: const Color(0xFFF8FAFC),
                child: Container(
                  width: 260,
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Loading store owners...',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_outlined,
                  size: 30,
                  color: Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Unable to load store owners',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => ref
                    .read(storeOwnersProvider.notifier)
                    .loadVendors(force: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Retry'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: Color(0xFFEF4444),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF991B1B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: () =>
                ref.read(storeOwnersProvider.notifier).loadVendors(force: true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFEF4444),
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({String message = 'No vendors found'}) {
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
                color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.storefront_outlined,
                  size: 32,
                  color: Color(0xFF6366F1),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message == 'No vendors found' ? 'No vendors found' : message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try adjusting your search or filters.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
          ],
        ),
      ),
    );
  }
}
