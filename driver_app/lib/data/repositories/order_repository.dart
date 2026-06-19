import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/order_model.dart';

class OrderRepository {
  final ApiClient _apiClient;

  OrderRepository(this._apiClient);

  Future<List<OrderModel>> getOrders({String? status}) async {
    final queryParams = <String, dynamic>{};
    if (status != null) {
      queryParams['status'] = status;
    }

    final response = await _apiClient.get(
      ApiConstants.orders,
      queryParameters: queryParams,
    );

    final data = response['data'] as List<dynamic>? ?? response['results'] as List<dynamic>? ?? [];
    return data
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<OrderModel>> getIncomingOrders() async {
    return getOrders(status: 'pending');
  }

  Future<OrderModel> getOrderDetails(int orderId) async {
    final response = await _apiClient.get('${ApiConstants.orders}$orderId/');
    final data = response['data'] as Map<String, dynamic>? ?? response;
    return OrderModel.fromJson(data);
  }

  Future<OrderModel> updateOrderStatus(int orderId, String status) async {
    final response = await _apiClient.post(
      ApiConstants.orderStatus(orderId),
      data: {'status': status},
    );
    final data = response['data'] as Map<String, dynamic>? ?? response;
    return OrderModel.fromJson(data);
  }

  Future<OrderModel> acceptOrder(int orderId) async {
    return updateOrderStatus(orderId, 'driver_assigned');
  }

  Future<OrderModel> pickupOrder(int orderId) async {
    return updateOrderStatus(orderId, 'picked_up');
  }

  Future<OrderModel> startDelivery(int orderId) async {
    return updateOrderStatus(orderId, 'in_transit');
  }

  Future<OrderModel> confirmDelivery(int orderId) async {
    return updateOrderStatus(orderId, 'delivered');
  }
}
