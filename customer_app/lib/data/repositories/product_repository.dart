import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/category_model.dart';
import '../models/product_model.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(ref.read(apiClientProvider));
});

class ProductRepository {
  final ApiClient _apiClient;

  ProductRepository(this._apiClient);

  /// Fetch products, optionally filtered by [storeId], [categoryId], or paginated with [page].
  Future<List<ProductModel>> getProducts({
    int? storeId,
    int? categoryId,
    int? page,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (storeId != null) queryParams['store_id'] = storeId;
      if (categoryId != null) queryParams['category_id'] = categoryId;
      if (page != null) queryParams['page'] = page;

      final response = await _apiClient.get(
        ApiConstants.products,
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
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load products: $e');
    }
  }

  /// Fetch a single product by [id].
  Future<ProductModel> getProduct(int id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.products}$id');
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return ProductModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load product: $e');
    }
  }

  /// Fetch all product categories.
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _apiClient.get(ApiConstants.categories);

      final List<dynamic> jsonList;
      if (response is List) {
        jsonList = response;
      } else if (response is Map<String, dynamic> && response['data'] is List) {
        jsonList = response['data'] as List<dynamic>;
      } else {
        jsonList = [];
      }

      return jsonList
          .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load categories: $e');
    }
  }

  /// Search products by name or description.
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.products,
        queryParameters: {'search': query},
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
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Search failed: $e');
    }
  }
}
