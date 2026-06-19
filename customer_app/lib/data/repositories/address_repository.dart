import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/address_model.dart';

final addressRepositoryProvider = Provider<AddressRepository>((ref) {
  return AddressRepository(ref.read(apiClientProvider));
});

class AddressRepository {
  final ApiClient _apiClient;

  AddressRepository(this._apiClient);

  /// Get all saved addresses.
  Future<List<AddressModel>> getAddresses() async {
    try {
      final response = await _apiClient.get(ApiConstants.addresses);

      final List<dynamic> jsonList;
      if (response is List) {
        jsonList = response;
      } else if (response is Map<String, dynamic> && response['data'] is List) {
        jsonList = response['data'] as List<dynamic>;
      } else {
        jsonList = [];
      }

      return jsonList
          .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load addresses: $e');
    }
  }

  /// Add a new address.
  Future<AddressModel> addAddress({
    required String label,
    required String fullAddress,
    required double latitude,
    required double longitude,
    String? building,
    String? floor,
    String? apartment,
    String? landmark,
    String? phone,
    bool isDefault = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'label': label,
        'full_address': fullAddress,
        'latitude': latitude,
        'longitude': longitude,
        'is_default': isDefault,
      };
      if (building != null) body['building'] = building;
      if (floor != null) body['floor'] = floor;
      if (apartment != null) body['apartment'] = apartment;
      if (landmark != null) body['landmark'] = landmark;
      if (phone != null) body['phone'] = phone;

      final response = await _apiClient.post(ApiConstants.addresses, data: body);
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return AddressModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to add address: $e');
    }
  }

  /// Update an existing address.
  Future<AddressModel> updateAddress(
    int addressId, {
    String? label,
    String? fullAddress,
    double? latitude,
    double? longitude,
    String? building,
    String? floor,
    String? apartment,
    String? landmark,
    String? phone,
    bool? isDefault,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (label != null) body['label'] = label;
      if (fullAddress != null) body['full_address'] = fullAddress;
      if (latitude != null) body['latitude'] = latitude;
      if (longitude != null) body['longitude'] = longitude;
      if (building != null) body['building'] = building;
      if (floor != null) body['floor'] = floor;
      if (apartment != null) body['apartment'] = apartment;
      if (landmark != null) body['landmark'] = landmark;
      if (phone != null) body['phone'] = phone;
      if (isDefault != null) body['is_default'] = isDefault;

      final response =
          await _apiClient.put('${ApiConstants.addresses}$addressId', data: body);
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return AddressModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to update address: $e');
    }
  }

  /// Delete an address.
  Future<void> deleteAddress(int addressId) async {
    try {
      await _apiClient.delete('${ApiConstants.addresses}$addressId');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to delete address: $e');
    }
  }

  /// Set an address as the default.
  Future<AddressModel> setDefault(int addressId) async {
    try {
      final response = await _apiClient.put(
        '${ApiConstants.addresses}$addressId/set-default',
      );
      final data = response is Map<String, dynamic>
          ? (response['data'] ?? response) as Map<String, dynamic>
          : <String, dynamic>{};
      return AddressModel.fromJson(data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to set default address: $e');
    }
  }
}
