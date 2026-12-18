import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/earnings_provider.dart';
import 'dart:convert';
import '../utils/export_helper/export_helper.dart';
import '../utils/export_helper/pdf_generator.dart';
import '../earnings/models/settlement_model.dart';
import 'widgets/settlement_card.dart';
import 'widgets/settlement_detail_sheet.dart';

class EarningsScreen extends ConsumerStatefulWidget {
  const EarningsScreen({super.key});

  @override
  ConsumerState<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends ConsumerState<EarningsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedMetricIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    final str = amount.toStringAsFixed(0);
    return 'Rs. ${str.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  }

  void _exportCsv(List<SettlementModel> settlements) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Date,Beneficiary Name,Beneficiary Email,Total Value,Allocation,Allocation Label,Net Profit,Status');
    for (final s in settlements) {
      buffer.writeln('"${s.id}","${s.formattedDate}","${s.beneficiaryName}","${s.beneficiaryEmail}",${s.totalValue},${s.allocation},"${s.allocationLabel}",${s.netProfit},"${s.status}"');
    }
    downloadFile(buffer.toString(), 'earnings_export.csv');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported CSV successfully')));
  }

  void _exportPdf(List<SettlementModel> settlements) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating PDF...')));
    final headers = ['Date', 'Beneficiary', 'Total Value', 'Allocation', 'Net Profit'];
    final data = settlements.map((s) => [
      s.formattedDate, s.beneficiaryName, s.totalValue.toString(), s.allocationLabel, s.netProfit.toString()
    ]).toList();
    PdfGenerator.generateTablePdf('Earnings Report', headers, data).then((bytes) {
      downloadFile(bytes, 'earnings_export.pdf');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported PDF successfully')));
    });
  }

  void _exportJson(List<SettlementModel> settlements) {
    final list = settlements.map((s) => {
      'id': s.id,
      'date': s.date.toIso8601String(),
      'beneficiaryName': s.beneficiaryName,
      'beneficiaryEmail': s.beneficiaryEmail,
      'totalValue': s.totalValue,
      'allocation': s.allocation,
      'allocationLabel': s.allocationLabel,
      'netProfit': s.netProfit,
      'status': s.status,
    }).toList();
    downloadFile(jsonEncode(list), 'earnings_export.json');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported JSON successfully')));
  }

  @override
  Widget build(BuildContext context) {
    final earningsState = ref.watch(earningsStateProvider);
    final settlements = earningsState.settlements;
    final grossRevenue = earningsState.grossRevenue;
    final adminEarnings = earningsState.adminEarnings;
    final referralEarnings = earningsState.referralEarnings;
    final directSales = earningsState.directSales;
    final sellerEscrow = earningsState.sellerEscrow;
    final referralNetwork = earningsState.referralNetwork;
    final rankings = earningsState.rankings;
    final isLoading = earningsState.isLoading;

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
          'Earnings & Revenue',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.download_rounded, color: Color(0xFF0F172A)),
            tooltip: 'Export Report',
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (val) {
              if (val == 'CSV') {
                _exportCsv(settlements);
              } else if (val == 'PDF') {
                _exportPdf(settlements);
              } else if (val == 'JSON') {
                _exportJson(settlements);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'CSV',
                child: Row(
                  children: [
                    Icon(Icons.table_chart_outlined, size: 18, color: Color(0xFF10B981)),
                    SizedBox(width: 10),
                    Text('Export CSV', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'PDF',
                child: Row(
                  children: [
                    Icon(Icons.picture_as_pdf_outlined, size: 18, color: Color(0xFFEF4444)),
                    SizedBox(width: 10),
                    Text('Export PDF', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'JSON',
                child: Row(
                  children: [
                    Icon(Icons.code_rounded, size: 18, color: Color(0xFF2563EB)),
                    SizedBox(width: 10),
                    Text('Export JSON', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(earningsStateProvider.notifier).loadEarnings(force: true),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _buildKpiCards(grossRevenue, adminEarnings, referralEarnings, directSales),
              ),
              SliverToBoxAdapter(
                child: _buildPayoutInfrastructure(sellerEscrow, referralNetwork),
              ),
              SliverToBoxAdapter(
                child: _buildActionBar(),
              ),
              SliverToBoxAdapter(
                child: TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF2563EB),
                  unselectedLabelColor: const Color(0xFF64748B),
                  indicatorColor: const Color(0xFF2563EB),
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  tabs: const [
                    Tab(text: 'Settlements'),
                    Tab(text: 'Rankings'),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 100),
                sliver: isLoading && settlements.isEmpty
                    ? const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: CircularProgressIndicator(color: Color(0xFF2563EB)),
                        ),
                      )
                    : _tabController.index == 0
                        ? _buildSettlementsTab(settlements)
                        : _buildRankingsTab(rankings),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKpiCards(double gross, double admin, double referral, double direct) {
    return Container(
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
          // 4 Capsule buttons
          Container(
            height: 40,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildCapsule(0, 'Gross'),
                _buildCapsule(1, 'Admin'),
                _buildCapsule(2, 'Referral'),
                _buildCapsule(3, 'Direct'),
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
                    icon: Icons.attach_money_rounded,
                    iconBg: const Color(0xFF10B981).withOpacity(0.15),
                    iconColor: const Color(0xFF34D399),
                    label: 'GROSS REVENUE (TOTAL SALES)',
                    value: _formatCurrency(gross),
                  )
                : _selectedMetricIndex == 1
                    ? _buildMetricContent(
                        key: const ValueKey(1),
                        icon: Icons.trending_up_rounded,
                        iconBg: const Color(0xFF3B82F6).withOpacity(0.15),
                        iconColor: const Color(0xFF60A5FA),
                        label: 'ADMIN EARNINGS (NET PROFIT)',
                        value: _formatCurrency(admin),
                      )
                    : _selectedMetricIndex == 2
                        ? _buildMetricContent(
                            key: const ValueKey(2),
                            icon: Icons.people_alt_rounded,
                            iconBg: const Color(0xFF8B5CF6).withOpacity(0.15),
                            iconColor: const Color(0xFFA78BFA),
                            label: 'REFERRAL EARNINGS (REF PAYOUTS)',
                            value: _formatCurrency(referral),
                          )
                        : _buildMetricContent(
                            key: const ValueKey(3),
                            icon: Icons.storefront_rounded,
                            iconBg: const Color(0xFFF59E0B).withOpacity(0.15),
                            iconColor: const Color(0xFFFBBF24),
                            label: 'DIRECT SALES EARNINGS',
                            value: _formatCurrency(direct),
                          ),
          ),
        ],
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
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Colors.white.withOpacity(0.7),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPayoutInfrastructure(double sellerEscrow, double referralNetwork) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PAYOUT INFRASTRUCTURE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Color(0xFF94A3B8),
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('SELLER ESCROW', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
              Text(_formatCurrency(sellerEscrow), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('REFERRAL NETWORK', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
              Text(_formatCurrency(referralNetwork), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          // Start Date
          _buildActionDropdown(Icons.calendar_today_rounded, 'mm/dd/yyyy'),
          const SizedBox(width: 8),
          // End Date
          _buildActionDropdown(Icons.calendar_today_rounded, 'mm/dd/yyyy'),
          const SizedBox(width: 8),
          // Revenue Streams
          _buildActionDropdown(null, 'All Revenue Streams', showDownArrow: true),
        ],
      ),
    );
  }

  Widget _buildActionDropdown(IconData? icon, String text, {bool showDownArrow = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: const Color(0xFF64748B)),
            const SizedBox(width: 6),
          ],
          Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
          if (showDownArrow) ...[
            const SizedBox(width: 6),
            const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Color(0xFF64748B)),
          ],
        ],
      ),
    );
  }

  Widget _buildSettlementsTab(List<SettlementModel> settlements) {
    if (settlements.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text('No financial movements detected in the manifest.',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade500)),
        ),
      );
    }
    return SliverList.builder(
      itemCount: settlements.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SettlementCard(
            settlement: settlements[index],
            onTap: () => SettlementDetailSheet.show(context, settlement: settlements[index]),
          ),
        );
      },
    );
  }

  Widget _buildRankingsTab(List<VendorRankingModel> rankings) {
    return SliverList.builder(
      itemCount: rankings.length,
      itemBuilder: (context, index) {
        final r = rankings[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _rankColor(r.rank).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      '#${r.rank}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _rankColor(r.rank),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.vendorName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
                      Text(r.storeName, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatCurrency(r.totalSales),
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    Text(
                      '${r.ordersCount} orders',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _rankColor(int rank) {
    if (rank == 1) return const Color(0xFFD97706);
    if (rank == 2) return const Color(0xFF64748B);
    if (rank == 3) return const Color(0xFFB45309);
    return const Color(0xFF475569);
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
