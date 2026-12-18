import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/user_stores_provider.dart';
import 'dart:convert';
import '../utils/export_helper/export_helper.dart';
import '../utils/export_helper/pdf_generator.dart';
import 'models/user_store_model.dart';
import 'widgets/user_store_card.dart';
import 'widgets/user_store_detail_sheet.dart';

class UserStoresScreen extends ConsumerStatefulWidget {
  const UserStoresScreen({super.key});

  @override
  ConsumerState<UserStoresScreen> createState() => _UserStoresScreenState();
}

class _UserStoresScreenState extends ConsumerState<UserStoresScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All Stores';
  int _selectedMetricIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserStoreModel> _filterStores(List<UserStoreModel> stores) {
    final query = _searchController.text.trim().toLowerCase();

    return stores.where((store) {
      final matchesQuery = query.isEmpty ||
          store.storeName.toLowerCase().contains(query) ||
          store.handle.toLowerCase().contains(query) ||
          store.ownerName.toLowerCase().contains(query);

      final matchesFilter = _selectedFilter == 'All Stores' ||
          (_selectedFilter == 'With Socials' && store.socialChannels.hasAny) ||
          (_selectedFilter == 'Without Socials' && !store.socialChannels.hasAny);

      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final storesState = ref.watch(userStoresProvider);
    final stores = storesState.stores;
    final isLoading = storesState.isLoading;
    final error = storesState.error;
    final filteredStores = _filterStores(stores);
    final totalStores = ref.watch(totalStoresCountProvider);
    final activeClusters = ref.watch(activeClustersCountProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Stores',
          style: TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.w800, 
            color: Color(0xFF0F172A),
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B)),
            tooltip: 'Export',
            onSelected: (val) {
              if (val == 'CSV') {
                final buffer = StringBuffer();
                buffer.writeln('Store Name,Handle,Owner Name,Status,Products Count,Orders Count,Cluster');
                for (final store in filteredStores) {
                  buffer.writeln('"${store.storeName}","${store.handle}","${store.ownerName}",${store.status.label},${store.productsCount},${store.ordersCount},"${store.cluster}"');
                }
                downloadFile(buffer.toString(), 'stores_export.csv');
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported CSV successfully')));
              } else if (val == 'JSON') {
                final list = filteredStores.map((s) => {
                  'storeName': s.storeName,
                  'handle': s.handle,
                  'ownerName': s.ownerName,
                  'status': s.status.label,
                  'productsCount': s.productsCount,
                  'ordersCount': s.ordersCount,
                  'cluster': s.cluster,
                  'createdAt': s.createdAt.toIso8601String(),
                }).toList();
                downloadFile(jsonEncode(list), 'stores_export.json');
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported JSON successfully')));
              } else if (val == 'PDF') {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating PDF...')));
                final headers = ['Store Name', 'Owner', 'Status', 'Products', 'Orders', 'Cluster'];
                final data = filteredStores.map((s) => [
                  s.storeName, s.ownerName, s.status.label, s.productsCount.toString(), s.ordersCount.toString(), s.cluster
                ]).toList();
                
                PdfGenerator.generateTablePdf('Stores Report', headers, data).then((bytes) {
                  downloadFile(bytes, 'stores_export.pdf');
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported PDF successfully')));
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export $val not implemented')));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'CSV', child: Text('Export CSV')),
              const PopupMenuItem(value: 'PDF', child: Text('Export PDF')),
              const PopupMenuItem(value: 'JSON', child: Text('Export JSON')),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(userStoresProvider.notifier).loadStores(force: true),
          child: CustomScrollView(
            slivers: [
              // Single Interactive Metric Card (Dark Mode)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Capsule buttons
                      Container(
                        height: 40,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _buildCapsule(0, 'Total Stores'),
                            _buildCapsule(1, 'Active Clusters'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // The data for the selected metric
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _selectedMetricIndex == 0
                            ? _buildMetricContent(
                                key: const ValueKey(0),
                                icon: Icons.web_asset_rounded,
                                iconBg: const Color(0xFFEFF6FF).withOpacity(0.1),
                                iconColor: const Color(0xFF60A5FA),
                                label: 'TOTAL STORES',
                                value: '$totalStores',
                              )
                            : _buildMetricContent(
                                key: const ValueKey(1),
                                icon: Icons.trending_up_rounded,
                                iconBg: Colors.white.withOpacity(0.1),
                                iconColor: const Color(0xFF34D399),
                                label: 'ACTIVE CLUSTERS',
                                value: '$activeClusters',
                              ),
                      ),
                    ],
                  ),
                ),
              ),

              // Search & Filter
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    children: [
                      // Search Bar
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 18),
                            ),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
                                decoration: const InputDecoration(
                                  hintText: 'Identify brand or slogan...',
                                  hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Dropdown filter
                      Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedFilter,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  _selectedFilter = newValue;
                                });
                              }
                            },
                            items: <String>['All Stores', 'With Socials', 'Without Socials']
                                .map<DropdownMenuItem<String>>((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Stores List
              if (isLoading && stores.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (error != null && stores.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.cloud_off_rounded, size: 48, color: Colors.grey.shade400),
                          const SizedBox(height: 12),
                          Text(
                            'Failed to load stores',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => ref.read(userStoresProvider.notifier).loadStores(force: true),
                            icon: const Icon(Icons.refresh_rounded, size: 16),
                            label: const Text('Retry'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (filteredStores.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'No stores found',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final store = filteredStores[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: UserStoreCard(
                            store: store,
                            onTap: () {
                              UserStoreDetailSheet.show(
                                context,
                                store: store,
                                onToggleStatus: () {
                                  Navigator.pop(context);
                                  ref.read(userStoresProvider.notifier).toggleStatus(store.id);
                                },
                                onDelete: () {
                                  Navigator.pop(context);
                                  ref.read(userStoresProvider.notifier).deleteStore(store.id);
                                },
                              );
                            },
                            onDelete: () {
                              ref.read(userStoresProvider.notifier).deleteStore(store.id);
                            },
                            onToggleStatus: () {
                              ref.read(userStoresProvider.notifier).toggleStatus(store.id);
                            },
                          ),
                        );
                      },
                      childCount: filteredStores.length,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildCapsule(int index, String label) {
    final isSelected = _selectedMetricIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMetricIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isSelected ? const Color(0xFF0F172A) : Colors.white.withOpacity(0.7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricContent({
    required Key key,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      key: key,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: iconBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withOpacity(0.7),
                  letterSpacing: 1.0,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
