import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/cart_item_model.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepository(ref.read(apiClientProvider));
});

class CartRepository {
  final ApiClient _apiClient;

  CartRepository(this._apiClient);

  /// Get the current user's cart items.
  Future<List<CartItemModel>> getCart() async {
    try {
      final response = await _apiClient.get(ApiConstants.cart);

      final List<dynamic> jsonList;
      if (response is List) {
        jsonList = response;
      } else if (response is Map<String, dynamic>) {
        jsonList = response['items'] is List
            ? response['items'] as List<dynamic>
            : response['data'] is List
                ? response['data'] as List<dynamic>
                : [];
      } else {
        jsonList = [];
      }

      return jsonList
          .map((e) => CartItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load cart: $e');
    }
  }

  /// Add a product to the cart.
  Future<void> addToCart({
    required int productId,
    required int quantity,
    int? storeId,
    List<Map<String, dynamic>>? addons,
  }) async {
    try {
      final body = <String, dynamic>{
        'product_id': productId,
        'quantity': quantity,
      };
      if (storeId != null) body['store_id'] = storeId;
      if (addons != null && addons.isNotEmpty) body['addons'] = addons;

      await _apiClient.post(ApiConstants.cartAdd, data: body);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to add to cart: $e');
    }
  }

  /// Update the quantity of a cart item.
  Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    try {
      await _apiClient.put(
        '${ApiConstants.cart}items/$cartItemId',
        data: {'quantity': quantity},
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to update cart item: $e');
    }
  }

  /// Remove an item from the cart.
  Future<void> removeItem(int cartItemId) async {
    try {
      await _apiClient.delete('${ApiConstants.cart}items/$cartItemId');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to remove cart item: $e');
    }
  }

  /// Clear the entire cart.
  Future<void> clearCart() async {
    try {
      await _apiClient.delete(ApiConstants.cartClear);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to clear cart: $e');
    }
  }

  /// Apply a coupon code.
  /// Returns a map with the discount amount.
  Future<Map<String, dynamic>> applyCoupon(String code) async {
    try {
      final response = await _apiClient.post(
        '${ApiConstants.cart}apply-coupon',
        data: {'code': code},
      );
      return response is Map<String, dynamic> ? response : {};
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to apply coupon: $e');
    }
  }
}
