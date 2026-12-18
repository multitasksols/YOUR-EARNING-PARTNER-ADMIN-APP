import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../YepAdmin/payments/models/payment_model.dart';
import '../YepAdmin/services/payment_service.dart';

class PayeesNotifier extends StateNotifier<List<PayeeAccountModel>> {
  final Ref _ref;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  PayeesNotifier(this._ref) : super(PaymentService.defaultPayees) {
    fetchPayees();
  }

  /// Fetches payees dynamically from the backend
  Future<void> fetchPayees({bool force = false}) async {
    _isLoading = true;
    try {
      debugPrint('--- [PAYEES PROVIDER] Fetching dynamic payees...');
      final items = await PaymentService.fetchPayees();
      if (items.isNotEmpty) {
        state = items;
      }
    } catch (e) {
      debugPrint('--- [PAYEES PROVIDER] Error fetching payees: $e');
    } finally {
      _isLoading = false;
    }
  }

  /// Processes payout with backend recording and local state updates
  Future<bool> processPayout(String payeeId, double amount, {String? note}) async {
    final index = state.indexWhere((p) => p.id == payeeId);
    if (index == -1) return false;

    final payee = state[index];
    if (amount <= 0 || amount > payee.available) return false;

    try {
      final success = await PaymentService.initiatePayout(
        payeeId: payeeId,
        amount: amount,
        note: note,
      );

      if (success) {
        final updated = payee.copyWith(
          withdrawn: payee.withdrawn + amount,
          available: payee.available - amount,
        );

        state = [
          for (int i = 0; i < state.length; i++)
            if (i == index) updated else state[i]
        ];

        // Also record a dynamic transaction log
        final trxId = 'TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
        _ref.read(transactionLogsProvider.notifier).addLog(
              TransactionLogModel(
                id: trxId,
                payeeId: payee.id,
                payeeName: payee.name,
                payeeEmail: payee.email,
                amount: amount,
                bankName: payee.bankName ?? 'Bank Transfer',
                accountNumber: payee.accountNumber ?? 'N/A',
                date: DateTime.now(),
                status: PayoutStatus.completed,
                referenceNote: note != null && note.trim().isNotEmpty
                    ? note.trim()
                    : 'Manual admin disbursement',
              ),
            );

        return true;
      }
    } catch (e) {
      debugPrint('--- [PAYEES PROVIDER] Process payout error: $e');
    }

    return false;
  }

  /// Bulk process payouts for a list of payee IDs
  Future<bool> bulkProcessPayouts(
    List<String> payeeIds, {
    String? note,
    bool oneStep = true,
    String? proofPath,
  }) async {
    if (payeeIds.isEmpty) return false;
    try {
      final success = await PaymentService.bulkProcessWithdrawals(
        payeeIds,
        note: note,
        oneStep: oneStep,
        proofPath: proofPath,
      );
      if (success) {
        state = [
          for (final p in state)
            if (payeeIds.contains(p.id) && p.available > 0)
              p.copyWith(
                withdrawn: p.withdrawn + p.available,
                available: 0,
              )
            else
              p
        ];

        for (final p in state.where((item) => payeeIds.contains(item.id))) {
          final trxId = 'TRX-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}';
          _ref.read(transactionLogsProvider.notifier).addLog(
                TransactionLogModel(
                  id: trxId,
                  payeeId: p.id,
                  payeeName: p.name,
                  payeeEmail: p.email,
                  amount: p.totalEarned - p.withdrawn,
                  bankName: p.bankName ?? 'Bank Transfer',
                  accountNumber: p.accountNumber ?? 'N/A',
                  date: DateTime.now(),
                  status: oneStep ? PayoutStatus.completed : PayoutStatus.processing,
                  referenceNote: note != null && note.isNotEmpty
                      ? note
                      : 'Bulk batch payout disbursement',
                ),
              );
        }
        return true;
      }
    } catch (e) {
      debugPrint('--- [PAYEES PROVIDER] Bulk payout error: $e');
    }
    return false;
  }

  /// Links a bank node in backend and updates state
  Future<bool> linkBankNode({
    required String payeeId,
    required String bankName,
    required String accountNumber,
    required String accountTitle,
  }) async {
    final index = state.indexWhere((p) => p.id == payeeId);
    if (index == -1) return false;

    try {
      final success = await PaymentService.linkBankNode(
        payeeId: payeeId,
        bankName: bankName,
        accountNumber: accountNumber,
        accountTitle: accountTitle,
      );

      if (success) {
        final payee = state[index];
        final masked = accountNumber.length > 4
            ? '...${accountNumber.substring(accountNumber.length - 4)}'
            : accountNumber;

        final updated = payee.copyWith(
          bankingStatus: BankingStatus.linked,
          bankName: bankName,
          accountNumber: masked,
          accountTitle: accountTitle,
        );

        state = [
          for (int i = 0; i < state.length; i++)
            if (i == index) updated else state[i]
        ];
        return true;
      }
    } catch (e) {
      debugPrint('--- [PAYEES PROVIDER] Link bank error: $e');
    }

    return false;
  }
}

class TransactionLogsNotifier extends StateNotifier<List<TransactionLogModel>> {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  TransactionLogsNotifier() : super([]) {
    fetchLogs();
  }

  /// Fetches transaction logs dynamically from the backend
  Future<void> fetchLogs({bool force = false}) async {
    _isLoading = true;
    try {
      debugPrint('--- [LOGS PROVIDER] Fetching dynamic transaction logs...');
      final items = await PaymentService.fetchTransactionLogs();
      if (items.isNotEmpty) {
        state = items;
      }
    } catch (e) {
      debugPrint('--- [LOGS PROVIDER] Error fetching logs: $e');
    } finally {
      _isLoading = false;
    }
  }

  void addLog(TransactionLogModel log) {
    state = [log, ...state];
  }
}

final payeesProvider =
    StateNotifierProvider<PayeesNotifier, List<PayeeAccountModel>>((ref) {
  return PayeesNotifier(ref);
});

final transactionLogsProvider =
    StateNotifierProvider<TransactionLogsNotifier, List<TransactionLogModel>>(
        (ref) {
  return TransactionLogsNotifier();
});

// KPI summary providers
final totalPayeesCountProvider = Provider<int>((ref) {
  return ref.watch(payeesProvider).length;
});

final totalEarnedProvider = Provider<double>((ref) {
  final payees = ref.watch(payeesProvider);
  return payees.fold(0.0, (sum, p) => sum + p.totalEarned);
});

final totalWithdrawnProvider = Provider<double>((ref) {
  final payees = ref.watch(payeesProvider);
  return payees.fold(0.0, (sum, p) => sum + p.withdrawn);
});

final totalAvailableProvider = Provider<double>((ref) {
  final payees = ref.watch(payeesProvider);
  return payees.fold(0.0, (sum, p) => sum + p.available);
});

final linkedNodesCountProvider = Provider<int>((ref) {
  final payees = ref.watch(payeesProvider);
  return payees.where((p) => p.bankingStatus == BankingStatus.linked).length;
});
