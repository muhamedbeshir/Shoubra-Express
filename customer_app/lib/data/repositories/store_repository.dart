import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/store_model.dart';

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepository(ref.read(apiClientProvider));
});

class StoreRepository {
  final ApiClient _apiClient;

  StoreRepository(this._apiClient);

  /// Fetch stores, optionally filtered by [category], [latitude]/[longitude], or paginated with [page].
  Future<List<StoreModel>> getStores({
    String? category,
    double? latitude,
    double? longitude,
    int? page,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (latitude != null) queryParams['latitude'] = latitude;
      if (longitude != null) queryParams['longitude'] = longitude;
      if (page != null) queryParams['page'] = page;

      final response = await _apiClient.get(
        ApiConstants.stores,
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
          .map((e) => StoreModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load stores: $e');
    }
  }

  /// Fetch a single store by [id].
  Future<StoreModel> getStore(int id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.stores}$id');
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return StoreModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load store: $e');
    }
  }

  /// Search stores by name or description.
  Future<List<StoreModel>> searchStores(String query) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.stores,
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
          .map((e) => StoreModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Search failed: $e');
    }
  }
}
