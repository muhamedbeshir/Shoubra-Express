import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../core/services/payment_service.dart';
import '../data/models/payment_transaction_model.dart';
import '../data/models/payment_method_model.dart';
import '../data/repositories/payment_repository.dart';

// ──────────────────────────────────────────────
// Payment State
// ──────────────────────────────────────────────

class PaymentState {
  final double wallet;
  final List<PaymentTransactionModel> transactions;
  final List<PaymentMethodModel> paymentMethods;
  final bool isLoading;
  final String? error;
  final bool isLoadingTransactions;
  final bool isProcessing;
  final String? lastTransaction;

  const PaymentState({
    this.wallet = 0.0,
    this.transactions = const [],
    this.paymentMethods = const [],
    this.isLoading = false,
    this.error,
    this.isLoadingTransactions = false,
    this.isProcessing = false,
    this.lastTransaction,
  });

  const PaymentState.initial()
      : wallet = 0.0,
        transactions = const [],
        paymentMethods = const [],
        isLoading = false,
        error = null,
        isLoadingTransactions = false,
        isProcessing = false,
        lastTransaction = null;

  PaymentState copyWith({
    double? wallet,
    List<PaymentTransactionModel>? transactions,
    List<PaymentMethodModel>? paymentMethods,
    bool? isLoading,
    String? error,
    bool? isLoadingTransactions,
    bool? isProcessing,
    String? lastTransaction,
    bool clearError = false,
  }) {
    return PaymentState(
      wallet: wallet ?? this.wallet,
      transactions: transactions ?? this.transactions,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      isLoadingTransactions:
          isLoadingTransactions ?? this.isLoadingTransactions,
      isProcessing: isProcessing ?? this.isProcessing,
      lastTransaction: lastTransaction ?? this.lastTransaction,
    );
  }

  double get walletBalance => wallet;

  @override
  String toString() =>
      'PaymentState(balance: $walletBalance, transactions: ${transactions.length}, methods: ${paymentMethods.length})';
}

// ──────────────────────────────────────────────
// Payment Notifier
// ──────────────────────────────────────────────

class PaymentNotifier extends StateNotifier<PaymentState> {
  final PaymentRepository _repository;

  PaymentNotifier(this._repository) : super(const PaymentState.initial());

  /// Fetch the wallet info.
  Future<void> getWallet() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final wallet = await _repository.getWallet();
      state = state.copyWith(
        wallet: wallet,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Deposit funds into the wallet.
  Future<bool> deposit({
    required double amount,
    String? paymentMethodId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.deposit(
        amount: amount,
        paymentMethodId: paymentMethodId,
      );
      // Update balance from response
      final newBalance = (result['balance'] as num?)?.toDouble();
      if (newBalance != null) {
        state = state.copyWith(
          wallet: newBalance,
          isLoading: false,
          error: null,
        );
      } else {
        // Refresh wallet to get updated balance
        await getWallet();
      }
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Withdraw funds from the wallet.
  Future<bool> withdraw({
    required double amount,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final result = await _repository.withdraw(amount: amount);
      final newBalance = (result['balance'] as num?)?.toDouble();
      if (newBalance != null) {
        state = state.copyWith(
          wallet: newBalance,
          isLoading: false,
          error: null,
        );
      } else {
        await getWallet();
      }
      return true;
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Fetch transaction history.
  Future<void> getTransactions() async {
    state = state.copyWith(isLoadingTransactions: true, error: null);
    try {
      final transactions = await _repository.getTransactions();
      state = state.copyWith(
        transactions: transactions,
        isLoadingTransactions: false,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoadingTransactions: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingTransactions: false,
        error: e.toString(),
      );
    }
  }

  /// Fetch saved payment methods.
  Future<void> getPaymentMethods() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final methods = await _repository.getPaymentMethods();
      state = state.copyWith(
        paymentMethods: methods,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Process payment for an order.
  ///
  /// Calls the appropriate [PaymentService] based on [methodType]:
  /// - `vodafone_cash`: requires [phone] (Egypt format)
  /// - `instapay`: requires [accountId]
  /// - `cod`: cash on delivery, no additional fields
  Future<void> processPayment({
    required String methodType,
    required double amount,
    String? phone,
    String? accountId,
  }) async {
    state = state.copyWith(isProcessing: true, error: null);
    try {
      bool success;
      switch (methodType) {
        case 'vodafone_cash':
          success = await PaymentService.processVodafoneCash(
            phone: phone ?? '',
            amount: amount,
          );
          break;
        case 'instapay':
          success = await PaymentService.processInstapay(
            accountId: accountId ?? '',
            amount: amount,
          );
          break;
        case 'cod':
        default:
          success = await PaymentService.processCashOnDelivery(
            amount: amount,
          );
          break;
      }

      state = state.copyWith(
        isProcessing: false,
        lastTransaction: success ? 'completed' : 'failed',
      );
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: e.toString(),
      );
    }
  }

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(clearError: true);
  }

  /// Reset processing state.
  void resetProcessing() {
    state = state.copyWith(
      isProcessing: false,
      lastTransaction: null,
      clearError: true,
    );
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentState>((ref) {
  final repository = ref.read(paymentRepositoryProvider);
  return PaymentNotifier(repository);
});
