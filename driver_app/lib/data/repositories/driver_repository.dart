import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/driver_model.dart';

class DriverRepository {
  final ApiClient _apiClient;

  DriverRepository(this._apiClient);

  Future<DriverModel> getProfile() async {
    final response = await _apiClient.get(ApiConstants.driverProfile);
    final data = response['data'] as Map<String, dynamic>? ?? response;
    return DriverModel.fromJson(data);
  }

  Future<DriverModel> updateProfile(Map<String, dynamic> data) async {
    final response = await _apiClient.patch(
      ApiConstants.driverProfile,
      data: data,
    );
    final result = response['data'] as Map<String, dynamic>? ?? response;
    return DriverModel.fromJson(result);
  }

  Future<void> goOnline() async {
    await _apiClient.post(ApiConstants.driverOnline);
  }

  Future<void> goOffline() async {
    await _apiClient.post(ApiConstants.driverOffline);
  }

  Future<void> updateLocation(double latitude, double longitude) async {
    await _apiClient.post(
      ApiConstants.driverLocation,
      data: {
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  Future<List<DriverModel>> getAvailableDrivers() async {
    final response = await _apiClient.get(ApiConstants.driverAvailable);
    final data = response['data'] as List<dynamic>? ?? [];
    return data
        .map((e) => DriverModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
