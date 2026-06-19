import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/earning_model.dart';
import '../models/transaction_model.dart';

class PaymentRepository {
  final ApiClient _apiClient;

  PaymentRepository(this._apiClient);

  Future<EarningModel> getEarnings({String period = 'today'}) async {
    final response = await _apiClient.get(
      '${ApiConstants.wallet}earnings/',
      queryParameters: {'period': period},
    );
    final data = response['data'] as Map<String, dynamic>? ?? response;
    return EarningModel.fromJson(data);
  }

  Future<WalletModel> getWallet() async {
    final response = await _apiClient.get(ApiConstants.wallet);
    final data = response['data'] as Map<String, dynamic>? ?? response;
    return WalletModel.fromJson(data);
  }

  Future<List<TransactionModel>> getTransactions() async {
    final response = await _apiClient.get(ApiConstants.walletTransactions);
    final data = response['data'] as List<dynamic>? ?? response['results'] as List<dynamic>? ?? [];
    return data
        .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> withdraw(double amount, {String? paymentMethod}) async {
    await _apiClient.post(
      '${ApiConstants.wallet}withdraw/',
      data: {
        'amount': amount,
        'payment_method': paymentMethod ?? 'bank_transfer',
      },
    );
  }
}
