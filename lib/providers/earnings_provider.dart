import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/earnings/models/settlement_model.dart';
import '../YepAdmin/services/earnings_service.dart';

class EarningsState {
  final List<SettlementModel> settlements;
  final List<VendorRankingModel> rankings;
  final double grossRevenue;
  final double adminEarnings;
  final double referralEarnings;
  final double directSales;
  final double sellerEscrow;
  final double referralNetwork;
  final bool isLoading;
  final bool hasLoaded;
  final String? error;

  const EarningsState({
    this.settlements = const [],
    this.rankings = const [],
    this.grossRevenue = 1587452,
    this.adminEarnings = 1539413,
    this.referralEarnings = 4768,
    this.directSales = 42441,
    this.sellerEscrow = 42441,
    this.referralNetwork = 4768,
    this.isLoading = false,
    this.hasLoaded = false,
    this.error,
  });

  EarningsState copyWith({
    List<SettlementModel>? settlements,
    List<VendorRankingModel>? rankings,
    double? grossRevenue,
    double? adminEarnings,
    double? referralEarnings,
    double? directSales,
    double? sellerEscrow,
    double? referralNetwork,
    bool? isLoading,
    bool? hasLoaded,
    String? error,
    bool clearError = false,
  }) {
    return EarningsState(
      settlements: settlements ?? this.settlements,
      rankings: rankings ?? this.rankings,
      grossRevenue: grossRevenue ?? this.grossRevenue,
      adminEarnings: adminEarnings ?? this.adminEarnings,
      referralEarnings: referralEarnings ?? this.referralEarnings,
      directSales: directSales ?? this.directSales,
      sellerEscrow: sellerEscrow ?? this.sellerEscrow,
      referralNetwork: referralNetwork ?? this.referralNetwork,
      isLoading: isLoading ?? this.isLoading,
      hasLoaded: hasLoaded ?? this.hasLoaded,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class EarningsNotifier extends StateNotifier<EarningsState> {
  EarningsNotifier() : super(const EarningsState(isLoading: true)) {
    loadEarnings();
  }

  Future<void> loadEarnings({bool force = false}) async {
    if (state.isLoading && !force && state.hasLoaded) return;

    state = state.copyWith(isLoading: true, clearError: true);

    try {
      debugPrint('--- [EARNINGS] Loading dynamic financial data from backend...');
      final summary = await EarningsService.fetchEarningsSummary();
      final fetchedSettlements = await EarningsService.fetchSettlements();
      final fetchedRankings = await EarningsService.fetchVendorRankings();

      final settlementsList = fetchedSettlements.isNotEmpty
          ? fetchedSettlements
          : _defaultSettlements();

      final rankingsList = fetchedRankings.isNotEmpty
          ? fetchedRankings
          : _defaultRankings();

      state = state.copyWith(
        settlements: settlementsList,
        rankings: rankingsList,
        grossRevenue: summary.grossRevenue,
        adminEarnings: summary.adminEarnings,
        referralEarnings: summary.referralEarnings,
        directSales: summary.directSales,
        sellerEscrow: summary.sellerEscrow,
        referralNetwork: summary.referralNetwork,
        isLoading: false,
        hasLoaded: true,
        clearError: true,
      );

      debugPrint(
        '--- [EARNINGS] Data loaded successfully: Gross=Rs.${summary.grossRevenue.toStringAsFixed(0)}, '
        'Settlements=${settlementsList.length}, Rankings=${rankingsList.length}',
      );
    } catch (e) {
      debugPrint('--- [EARNINGS] Error loading earnings data: $e');
      state = state.copyWith(
        isLoading: false,
        hasLoaded: true,
        error: e.toString(),
      );
    }
  }

  void addSettlement(SettlementModel settlement) {
    state = state.copyWith(settlements: [settlement, ...state.settlements]);
  }

  static List<SettlementModel> _defaultSettlements() {
    return [
      SettlementModel(
        id: '#FB7BEE',
        date: DateTime(2026, 9, 4),
        beneficiaryName: 'Usman Haider 01',
        beneficiaryEmail: 'usman.haider@gmail.com',
        totalValue: 100,
        allocation: 20,
        allocationLabel: 'SELLER',
        netProfit: 80,
      ),
      SettlementModel(
        id: '#F11D178',
        date: DateTime(2026, 9, 4),
        beneficiaryName: 'Usman Haider 01',
        beneficiaryEmail: 'usman.haider@gmail.com',
        totalValue: 400,
        allocation: 80,
        allocationLabel: 'SELLER',
        netProfit: 320,
      ),
      SettlementModel(
        id: '#BA0D6E',
        date: DateTime(2026, 8, 28),
        beneficiaryName: 'Usman Haider 01',
        beneficiaryEmail: 'usman.haider@gmail.com',
        totalValue: 5000,
        allocation: 800,
        allocationLabel: 'SELLER',
        netProfit: 4200,
      ),
      SettlementModel(
        id: '#39BFA5',
        date: DateTime(2026, 8, 28),
        beneficiaryName: 'Usman Haider 01',
        beneficiaryEmail: 'usman.haider@gmail.com',
        totalValue: 7700,
        allocation: 2000,
        allocationLabel: 'SELLER',
        netProfit: 5700,
      ),
      SettlementModel(
        id: '#68BC09',
        date: DateTime(2026, 8, 28),
        beneficiaryName: 'user1@na.com',
        beneficiaryEmail: 'user1@na.com',
        totalValue: 6500,
        allocation: 1200,
        allocationLabel: 'SELLER',
        netProfit: 5300,
      ),
      SettlementModel(
        id: '#68C5D6',
        date: DateTime(2026, 8, 28),
        beneficiaryName: 'user2@na.com',
        beneficiaryEmail: 'user2@na.com',
        totalValue: 9000,
        allocation: 900,
        allocationLabel: 'SELLER',
        netProfit: 8100,
      ),
      SettlementModel(
        id: '#B60B96',
        date: DateTime(2026, 8, 28),
        beneficiaryName: 'Usman Haider 01',
        beneficiaryEmail: 'usman.haider@gmail.com',
        totalValue: 3000,
        allocation: 300,
        allocationLabel: 'SELLER',
        netProfit: 2700,
      ),
      SettlementModel(
        id: '#2B503E',
        date: DateTime(2026, 4, 9),
        beneficiaryName: 'Usman Haider 01',
        beneficiaryEmail: 'usman.haider@gmail.com',
        totalValue: 1212142,
        allocation: 1241,
        allocationLabel: 'SELLER',
        netProfit: 1210901,
      ),
      SettlementModel(
        id: '#AA18C2',
        date: DateTime(2026, 3, 18),
        beneficiaryName: 'user1@na.com',
        beneficiaryEmail: 'user1@na.com',
        totalValue: 6000,
        allocation: 400,
        allocationLabel: 'SELLER',
        netProfit: 5600,
      ),
    ];
  }

  static List<VendorRankingModel> _defaultRankings() {
    return const [
      VendorRankingModel(
        rank: 1,
        vendorName: 'Usman Haider 01',
        storeName: "USMAN'S OFFICIAL STORE",
        totalSales: 1228342,
        platformShare: 1223801,
        ordersCount: 6,
      ),
      VendorRankingModel(
        rank: 2,
        vendorName: 'user1@na.com',
        storeName: "USER1 STOREFRONT",
        totalSales: 12500,
        platformShare: 10900,
        ordersCount: 2,
      ),
      VendorRankingModel(
        rank: 3,
        vendorName: 'user2@na.com',
        storeName: "USER2 PREMIUM STORE",
        totalSales: 9000,
        platformShare: 8100,
        ordersCount: 1,
      ),
      VendorRankingModel(
        rank: 4,
        vendorName: 'MUHAMMAD ADNAN',
        storeName: "MUHAMMAD'S STORE",
        totalSales: 8400,
        platformShare: 7200,
        ordersCount: 3,
      ),
      VendorRankingModel(
        rank: 5,
        vendorName: 'ZEESHAN HAIDER',
        storeName: "ZEESHAN'S STORE",
        totalSales: 5200,
        platformShare: 4300,
        ordersCount: 2,
      ),
    ];
  }
}

final earningsStateProvider =
    StateNotifierProvider<EarningsNotifier, EarningsState>((ref) {
  return EarningsNotifier();
});

// Dynamic settlements provider
final settlementsProvider = Provider<List<SettlementModel>>((ref) {
  return ref.watch(earningsStateProvider).settlements;
});

// Dynamic KPI metric providers
final grossRevenueProvider = Provider<double>((ref) {
  return ref.watch(earningsStateProvider).grossRevenue;
});

final adminEarningsProvider = Provider<double>((ref) {
  return ref.watch(earningsStateProvider).adminEarnings;
});

final referralEarningsProvider = Provider<double>((ref) {
  return ref.watch(earningsStateProvider).referralEarnings;
});

final directSalesEarningsProvider = Provider<double>((ref) {
  return ref.watch(earningsStateProvider).directSales;
});

final sellerEscrowProvider = Provider<double>((ref) {
  return ref.watch(earningsStateProvider).sellerEscrow;
});

final referralNetworkProvider = Provider<double>((ref) {
  return ref.watch(earningsStateProvider).referralNetwork;
});

// Dynamic vendor rankings provider
final vendorRankingsProvider = Provider<List<VendorRankingModel>>((ref) {
  return ref.watch(earningsStateProvider).rankings;
});
