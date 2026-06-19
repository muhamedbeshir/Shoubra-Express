import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/order_model.dart';

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.read(apiClientProvider));
});

class OrderRepository {
  final ApiClient _apiClient;

  OrderRepository(this._apiClient);

  /// Get orders, optionally filtered by [status] or paginated with [page].
  Future<List<OrderModel>> getOrders({
    String? status,
    int? page,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (page != null) queryParams['page'] = page;

      final response = await _apiClient.get(
        ApiConstants.orders,
        queryParameters: queryParams.isNotEmpty ? queryParams : null,
      );

      final List<dynamic> jsonList;
      if (response is List) {
        jsonList = response;
      } else if (response is Map<String, dynamic> && response['data'] is List) {
        jsonList = response['data'] as List<dynamic>;
      } else {
        jsonList = [];
      }

      return jsonList
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load orders: $e');
    }
  }

  /// Fetch a single order by [id].
  Future<OrderModel> getOrder(int id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.orders}$id');
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return OrderModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load order: $e');
    }
  }

  /// Create a new order.
  Future<OrderModel> createOrder({
    required int addressId,
    required String paymentMethod,
    String? couponCode,
    String? note,
    List<Map<String, dynamic>>? items,
  }) async {
    try {
      final body = <String, dynamic>{
        'address_id': addressId,
        'payment_method': paymentMethod,
      };
      if (couponCode != null && couponCode.isNotEmpty) {
        body['coupon_code'] = couponCode;
      }
      if (note != null && note.isNotEmpty) body['note'] = note;
      if (items != null && items.isNotEmpty) body['items'] = items;

      final response = await _apiClient.post(ApiConstants.orderCreate, data: body);
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return OrderModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to create order: $e');
    }
  }

  /// Update the status of an order.
  Future<OrderModel> updateOrderStatus({
    required int orderId,
    required String status,
  }) async {
    try {
      final response = await _apiClient.put(
        '${ApiConstants.orders}$orderId/status',
        data: {'status': status},
      );
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return OrderModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to update order status: $e');
    }
  }

  /// Cancel an order.
  Future<OrderModel> cancelOrder(int orderId) async {
    return updateOrderStatus(orderId: orderId, status: 'cancelled');
  }
}
