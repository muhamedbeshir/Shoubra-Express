import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/payment_method_model.dart';
import '../models/payment_transaction_model.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.read(apiClientProvider));
});

class PaymentRepository {
  final ApiClient _apiClient;

  PaymentRepository(this._apiClient);

  /// Get the wallet balance.
  Future<double> getWallet() async {
    try {
      final response = await _apiClient.get(ApiConstants.wallet);

      if (response is Map<String, dynamic>) {
        final balance = (response['balance'] as num?)?.toDouble() ??
            (response['data']?['balance'] as num?)?.toDouble() ??
            0.0;
        return balance;
      }
      return 0.0;
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load wallet: $e');
    }
  }

  /// Deposit funds into the wallet.
  /// Returns a map containing the updated balance and transaction details.
  Future<Map<String, dynamic>> deposit({
    required double amount,
    String? paymentMethodId,
  }) async {
    try {
      final body = <String, dynamic>{'amount': amount};
      if (paymentMethodId != null) body['payment_method_id'] = paymentMethodId;

      final response =
          await _apiClient.post(ApiConstants.walletDeposit, data: body);
      return response is Map<String, dynamic> ? response : {};
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Deposit failed: $e');
    }
  }

  /// Withdraw funds from the wallet.
  /// Returns a map containing the updated balance.
  Future<Map<String, dynamic>> withdraw({
    required double amount,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.walletWithdraw,
        data: {'amount': amount},
      );
      return response is Map<String, dynamic> ? response : {};
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Withdrawal failed: $e');
    }
  }

  /// Get transaction history.
  Future<List<PaymentTransactionModel>> getTransactions() async {
    try {
      final response = await _apiClient.get(ApiConstants.walletTransactions);

      final List<dynamic> jsonList;
      if (response is List) {
        jsonList = response;
      } else if (response is Map<String, dynamic> && response['data'] is List) {
        jsonList = response['data'] as List<dynamic>;
      } else {
        jsonList = [];
      }

      return jsonList
          .map((e) =>
              PaymentTransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load transactions: $e');
    }
  }

  /// Get available payment methods.
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    try {
      final response = await _apiClient.get(ApiConstants.paymentMethods);

      final List<dynamic> jsonList;
      if (response is List) {
        jsonList = response;
      } else if (response is Map<String, dynamic> && response['data'] is List) {
        jsonList = response['data'] as List<dynamic>;
      } else {
        jsonList = [];
      }

      return jsonList
          .map((e) =>
              PaymentMethodModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load payment methods: $e');
    }
  }
}
