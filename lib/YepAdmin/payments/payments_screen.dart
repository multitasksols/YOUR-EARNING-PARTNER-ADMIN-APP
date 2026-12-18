import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/payments_provider.dart';
import 'models/payment_model.dart';
import 'widgets/bulk_payout_sheet.dart';
import 'widgets/initiate_payout_sheet.dart';
import 'widgets/link_bank_sheet.dart';
import 'widgets/payee_card.dart';
import 'widgets/payee_detail_sheet.dart';
import 'widgets/payment_filter_sheet.dart';
import 'widgets/transaction_log_card.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  // Selection states for bulk actions
  final Set<String> _selectedPayeeIds = {};

  // Filter states
  String _bankingFilter = 'All'; // 'All', 'Linked Only', 'Not Linked'
  String _sortOrder = 'Default'; // 'Default', 'Highest Available', 'Highest Total Earned'
  bool _onlyWithBalance = false;
  bool _isRefreshing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    final str = amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return 'Rs. $str';
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);

    try {
      await Future.wait([
        ref.read(payeesProvider.notifier).fetchPayees(force: true),
        ref.read(transactionLogsProvider.notifier).fetchLogs(force: true),
      ]);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Payments and transactions synchronized with backend'),
            backgroundColor: Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PaymentFilterSheet(
        bankingFilter: _bankingFilter,
        sortOrder: _sortOrder,
        onlyWithBalance: _onlyWithBalance,
        onApply: (bankingFilter, sortOrder, onlyWithBalance) {
          setState(() {
            _bankingFilter = bankingFilter;
            _sortOrder = sortOrder;
            _onlyWithBalance = onlyWithBalance;
          });
        },
      ),
    );
  }

  Future<void> _handleBulkPayout(List<PayeeAccountModel> payees) async {
    final selectedPayees = payees.where((p) => _selectedPayeeIds.contains(p.id)).toList();

    if (selectedPayees.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one payee to process a bulk payout.'),
          backgroundColor: Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BulkPayoutSheet(selectedPayees: selectedPayees),
    );

    if (result == true && mounted) {
      final eligiblePayees = selectedPayees.where((p) => p.isBankLinked && p.available > 0).toList();
      final totalAmount = eligiblePayees.fold(0.0, (sum, p) => sum + p.available);
      setState(() {
        _selectedPayeeIds.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Bulk payout of ${_formatCurrency(totalAmount)} to ${eligiblePayees.length} user(s) processed successfully!',
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final payees = ref.watch(payeesProvider);
    final logs = ref.watch(transactionLogsProvider);
    final totalEarned = ref.watch(totalEarnedProvider);
    final totalWithdrawn = ref.watch(totalWithdrawnProvider);
    final totalAvailable = ref.watch(totalAvailableProvider);
    final linkedCount = ref.watch(linkedNodesCountProvider);

    final query = _searchController.text.trim().toLowerCase();

    // 1. Filter Payees
    final List<PayeeAccountModel> filteredPayees = payees.where((p) {
      if (query.isNotEmpty) {
        final matchesQuery = p.name.toLowerCase().contains(query) ||
            p.email.toLowerCase().contains(query) ||
            p.id.toLowerCase().contains(query) ||
            (p.bankName != null && p.bankName!.toLowerCase().contains(query));
        if (!matchesQuery) return false;
      }

      if (_bankingFilter == 'Linked Only' && p.bankingStatus != BankingStatus.linked) {
        return false;
      }
      if (_bankingFilter == 'Not Linked' && p.bankingStatus == BankingStatus.linked) {
        return false;
      }
      if (_onlyWithBalance && p.available <= 0) {
        return false;
      }

      return true;
    }).toList();

    // 2. Sort Payees
    if (_sortOrder == 'Highest Available') {
      filteredPayees.sort((a, b) => b.available.compareTo(a.available));
    } else if (_sortOrder == 'Highest Total Earned') {
      filteredPayees.sort((a, b) => b.totalEarned.compareTo(a.totalEarned));
    }

    // 3. Filter Logs
    final List<TransactionLogModel> filteredLogs = logs.where((l) {
      if (query.isNotEmpty) {
        return l.payeeName.toLowerCase().contains(query) ||
            l.payeeEmail.toLowerCase().contains(query) ||
            l.id.toLowerCase().contains(query) ||
            l.bankName.toLowerCase().contains(query) ||
            l.referenceNote.toLowerCase().contains(query);
      }
      return true;
    }).toList();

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
          'Payments & Payouts',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
      ),
      bottomNavigationBar: _selectedPayeeIds.isNotEmpty
          ? _buildBulkActionBar(filteredPayees)
          : null,
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF10B981),
          onRefresh: _handleRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildKpiCards(totalEarned, totalWithdrawn, totalAvailable, linkedCount),
              ),
              SliverToBoxAdapter(child: _buildActionBar()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: _selectedTabIndex == 0
                    ? _buildPayeesTab(filteredPayees)
                    : _buildLogsTab(filteredLogs),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBulkActionBar(List<PayeeAccountModel> payees) {
    final selectedPayees = payees.where((p) => _selectedPayeeIds.contains(p.id)).toList();
    final eligiblePayees = selectedPayees.where((p) => p.isBankLinked && p.available > 0).toList();
    final totalEligibleAmount = eligiblePayees.fold(0.0, (sum, p) => sum + p.available);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_selectedPayeeIds.length} Payees Selected',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Disbursable: ${_formatCurrency(totalEligibleAmount)} (${eligiblePayees.length} ready)',
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 10.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _selectedPayeeIds.clear()),
              child: const Text('Clear', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ),
            const SizedBox(width: 4),
            ElevatedButton(
              onPressed: () => _handleBulkPayout(payees),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.send_rounded, size: 14),
                  SizedBox(width: 4),
                  Text('Disburse', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBar() {
    final hasActiveFilters = _bankingFilter != 'All' ||
        _sortOrder != 'Default' ||
        _onlyWithBalance;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        children: [
          // Row 1: Toggle Capsules
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      _buildCapsule(0, 'USERS & EARNINGS', Icons.attach_money_rounded),
                      _buildCapsule(1, 'TRANSACTION LOGS', Icons.access_time_rounded),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Row 2: Search, Filters, Refresh
          Row(
            children: [
              // Search Field
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'SEARCH PAYEES BY NAME, EMAIL OR ID...',
                      hintStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF94A3B8)),
                      prefixIcon: Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Filter Button
              InkWell(
                onTap: _openFilterSheet,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: hasActiveFilters ? const Color(0xFFE8F5E9) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasActiveFilters ? const Color(0xFF10B981) : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.filter_alt_outlined,
                        size: 16,
                        color: hasActiveFilters ? const Color(0xFF10B981) : const Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'FILTERS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: hasActiveFilters ? const Color(0xFF10B981) : const Color(0xFF64748B),
                        ),
                      ),
                      if (hasActiveFilters) ...[
                        const SizedBox(width: 4),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Refresh Button
              InkWell(
                onTap: _isRefreshing ? null : _handleRefresh,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: _isRefreshing
                      ? const Center(
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                            ),
                          ),
                        )
                      : const Icon(Icons.refresh_rounded, size: 18, color: Color(0xFF64748B)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCapsule(int index, String label, IconData icon) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF8FAFC) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: isSelected ? const Color(0xFF10B981) : const Color(0xFF94A3B8)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                    color: isSelected ? const Color(0xFF10B981) : const Color(0xFF94A3B8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPayeesTab(List<PayeeAccountModel> payees) {
    if (payees.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(color: Color(0xFFF8FAFC), shape: BoxShape.circle),
                child: const Center(child: Icon(Icons.attach_money_rounded, size: 32, color: Color(0xFFCBD5E1))),
              ),
              const SizedBox(height: 16),
              const Text('No Payees Found', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
              const SizedBox(height: 8),
              const Text('Try adjusting your search or active filters.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
            ],
          ),
        ),
      );
    }

    final allSelected = _selectedPayeeIds.length == payees.length && payees.isNotEmpty;

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index == 0) {
            // Selection header row
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: allSelected,
                      activeColor: const Color(0xFF10B981),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedPayeeIds.addAll(payees.map((p) => p.id));
                          } else {
                            _selectedPayeeIds.clear();
                          }
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      allSelected
                          ? 'ALL PAYEES SELECTED (${payees.length})'
                          : 'SELECT ALL PAYEES (${payees.length})',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF64748B),
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_selectedPayeeIds.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_selectedPayeeIds.length} chosen',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }

          final payee = payees[index - 1];
          return PayeeCard(
            payee: payee,
            isSelected: _selectedPayeeIds.contains(payee.id),
            onSelectChanged: (val) {
              setState(() {
                if (val == true) {
                  _selectedPayeeIds.add(payee.id);
                } else {
                  _selectedPayeeIds.remove(payee.id);
                }
              });
            },
          );
        },
        childCount: payees.length + 1,
      ),
    );
  }

  Widget _buildLogsTab(List<TransactionLogModel> logs) {
    if (logs.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(color: Color(0xFFF8FAFC), shape: BoxShape.circle),
                child: const Center(child: Icon(Icons.access_time_rounded, size: 32, color: Color(0xFFCBD5E1))),
              ),
              const SizedBox(height: 16),
              const Text('No Transactions Yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
              const SizedBox(height: 8),
              const Text('Logs will appear here when payouts are processed.', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
            ],
          ),
        ),
      );
    }

    return SliverList.builder(
      itemCount: logs.length,
      itemBuilder: (context, index) {
        final log = logs[index];
        return TransactionLogCard(log: log);
      },
    );
  }

  Widget _buildKpiCards(double earned, double withdrawn, double available, int linked) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
            color: const Color(0xFF0F172A).withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Title & Linked Nodes Badge
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(Icons.account_balance_wallet_rounded, color: Color(0xFF34D399), size: 15),
              ),
              const SizedBox(width: 7),
              const Expanded(
                child: Text(
                  'PAYMENTS OVERVIEW',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                    color: Color(0xFF94A3B8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$linked Linked',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 3-Metric Single-View Row
          Row(
            children: [
              Expanded(
                child: _buildMetricItem(
                  label: 'TOTAL EARNED',
                  value: _formatCurrency(earned),
                  valueColor: Colors.white,
                  icon: Icons.trending_up_rounded,
                  iconColor: const Color(0xFF60A5FA),
                ),
              ),
              Container(width: 1, height: 38, color: Colors.white.withOpacity(0.12)),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricItem(
                  label: 'WITHDRAWN',
                  value: _formatCurrency(withdrawn),
                  valueColor: const Color(0xFFE2E8F0),
                  icon: Icons.arrow_outward_rounded,
                  iconColor: const Color(0xFFF59E0B),
                ),
              ),
              Container(width: 1, height: 38, color: Colors.white.withOpacity(0.12)),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricItem(
                  label: 'AVAILABLE',
                  value: _formatCurrency(available),
                  valueColor: const Color(0xFF34D399),
                  icon: Icons.savings_outlined,
                  iconColor: const Color(0xFF34D399),
                  isHighlighted: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required Color valueColor,
    required IconData icon,
    required Color iconColor,
    bool isHighlighted = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: iconColor),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 8.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withOpacity(0.65),
                  letterSpacing: 0.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
