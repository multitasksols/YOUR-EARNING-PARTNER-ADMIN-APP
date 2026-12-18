import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/queries_provider.dart';
import '../queries/models/user_query_model.dart';
import 'widgets/query_card.dart';

class QueriesScreen extends ConsumerStatefulWidget {
  const QueriesScreen({super.key});

  @override
  ConsumerState<QueriesScreen> createState() => _QueriesScreenState();
}

class _QueriesScreenState extends ConsumerState<QueriesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatusFilter = 'All';
  String _selectedTypeFilter = 'All Types';
  bool _isRefreshing = false;

  final List<String> _statusFilters = ['All', 'Pending', 'In Progress', 'Resolved'];
  final List<String> _typeFilters = ['All Types', 'General', 'Store'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userQueriesProvider.notifier).fetchQueries();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshQueries() async {
    setState(() => _isRefreshing = true);
    await ref.read(userQueriesProvider.notifier).fetchQueries(force: true);
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  List<UserQueryModel> _filterQueries(List<UserQueryModel> queries) {
    final query = _searchController.text.toLowerCase().trim();

    return queries.where((q) {
      // 1. Search match (name, email, phone, subject, message, storeConcept)
      final matchesQuery = query.isEmpty ||
          q.userName.toLowerCase().contains(query) ||
          q.userEmail.toLowerCase().contains(query) ||
          (q.phone != null && q.phone!.toLowerCase().contains(query)) ||
          q.subject.toLowerCase().contains(query) ||
          q.message.toLowerCase().contains(query) ||
          (q.storeConcept != null && q.storeConcept!.toLowerCase().contains(query));

      // 2. Status match
      bool matchesStatus = true;
      if (_selectedStatusFilter == 'Pending') {
        matchesStatus = q.status == QueryStatus.pending;
      } else if (_selectedStatusFilter == 'In Progress') {
        matchesStatus = q.status == QueryStatus.inProgress;
      } else if (_selectedStatusFilter == 'Resolved') {
        matchesStatus = q.status == QueryStatus.resolved;
      }

      // 3. Type match
      bool matchesType = true;
      if (_selectedTypeFilter == 'General') {
        matchesType = q.type == QueryType.general;
      } else if (_selectedTypeFilter == 'Store') {
        matchesType = q.type == QueryType.storeRelated;
      }

      return matchesQuery && matchesStatus && matchesType;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final queries = ref.watch(userQueriesProvider);
    final isLoading = ref.watch(queriesLoadingProvider);
    final filteredQueries = _filterQueries(queries);

    final totalCount = ref.watch(totalQueriesCountProvider);
    final pendingCount = ref.watch(pendingQueriesCountProvider);
    final storeCount = ref.watch(storeQueriesCountProvider);
    final resolvedCount = ref.watch(resolvedQueriesCountProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: Color(0xFF0F172A), size: 24),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.contact_support_rounded,
                    color: Colors.white,
                    size: 15,
                  ),
                ),
                const SizedBox(width: 6),
                const Flexible(
                  child: Text(
                    'User Queries',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(left: 32),
              child: Text(
                'Manage general and store-related queries',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sync queries with server',
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF0F172A),
                    ),
                  )
                : const Icon(Icons.refresh_rounded,
                    color: Color(0xFF0F172A), size: 22),
            onPressed: _isRefreshing ? null : _refreshQueries,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // KPI metrics row
            _buildKpiMetrics(totalCount, pendingCount, storeCount, resolvedCount),

            // Search Bar matching website
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search by name or email...',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 20, color: Color(0xFF64748B)),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
            ),

            // Filter Tabs (Status & Type)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Column(
                children: [
                  // Type filter dropdown / row
                  Row(
                    children: [
                      const Text(
                        'Filter:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(width: 8),
                      for (final type in _typeFilters) ...[
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            onTap: () => setState(() => _selectedTypeFilter = type),
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _selectedTypeFilter == type
                                    ? const Color(0xFF0F172A)
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                type,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: _selectedTypeFilter == type
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  color: _selectedTypeFilter == type
                                      ? Colors.white
                                      : const Color(0xFF64748B),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Status Filter Tabs
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _statusFilters.map((status) {
                        final isSelected = _selectedStatusFilter == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(status),
                            selected: isSelected,
                            onSelected: (_) =>
                                setState(() => _selectedStatusFilter = status),
                            backgroundColor: Colors.white,
                            selectedColor: const Color(0xFF2563EB),
                            labelStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                              color: isSelected ? Colors.white : const Color(0xFF64748B),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isSelected
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Queries List with Pull-to-refresh
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshQueries,
                color: const Color(0xFF0F172A),
                child: isLoading && queries.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF0F172A),
                        ),
                      )
                    : filteredQueries.isEmpty
                        ? ListView(
                            children: [
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.45,
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.inbox_rounded,
                                          size: 40,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      const Text(
                                        'No user queries found',
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        _searchController.text.isNotEmpty ||
                                                _selectedStatusFilter != 'All' ||
                                                _selectedTypeFilter != 'All Types'
                                            ? 'Try clearing filters or search keywords.'
                                            : 'No contact inquiries submitted from the website yet.',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF94A3B8),
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            itemCount: filteredQueries.length,
                            itemBuilder: (context, index) {
                              final q = filteredQueries[index];
                              return QueryCard(query: q);
                            },
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiMetrics(int total, int pending, int store, int resolved) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _KpiBox(label: 'Total', value: '$total', color: const Color(0xFF2563EB)),
          const SizedBox(width: 8),
          _KpiBox(label: 'Pending', value: '$pending', color: const Color(0xFFD97706)),
          const SizedBox(width: 8),
          _KpiBox(label: 'Store', value: '$store', color: const Color(0xFF9333EA)),
          const SizedBox(width: 8),
          _KpiBox(label: 'Resolved', value: '$resolved', color: const Color(0xFF10B981)),
        ],
      ),
    );
  }
}

class _KpiBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _KpiBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.18)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
