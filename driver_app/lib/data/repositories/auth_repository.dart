import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/driver_model.dart';

class AuthRepository {
  final ApiClient _apiClient;
  final FlutterSecureStorage _storage;

  AuthRepository(this._apiClient, this._storage);

  Future<DriverModel> login(String phone, String password) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      data: {
        'phone': phone,
        'password': password,
      },
    );

    final data = response['data'] as Map<String, dynamic>? ?? response;
    final token = data['token'] as String? ?? data['access'] as String? ?? '';
    final refreshToken = data['refresh'] as String?;

    if (token.isEmpty) {
      throw ApiException(message: 'فشل تسجيل الدخول');
    }

    await _storage.write(key: AppConstants.tokenKey, value: token);
    if (refreshToken != null) {
      await _storage.write(key: AppConstants.refreshTokenKey, value: refreshToken);
    }

    final driverData = data['driver'] as Map<String, dynamic>? ?? data['user'] as Map<String, dynamic>? ?? data;
    final driver = DriverModel.fromJson(driverData);
    await _storage.write(key: AppConstants.driverDataKey, value: driverData.toString());

    return driver;
  }

  Future<void> requestOtp(String phone) async {
    await _apiClient.post(
      ApiConstants.otpRequest,
      data: {'phone': phone},
    );
  }

  Future<DriverModel> verifyOtp(String phone, String otp) async {
    final response = await _apiClient.post(
      ApiConstants.otpVerify,
      data: {
        'phone': phone,
        'otp': otp,
      },
    );

    final data = response['data'] as Map<String, dynamic>? ?? response;
    final token = data['token'] as String? ?? data['access'] as String? ?? '';

    if (token.isEmpty) {
      throw ApiException(message: 'رمز التحقق غير صحيح');
    }

    await _storage.write(key: AppConstants.tokenKey, value: token);

    final driverData = data['driver'] as Map<String, dynamic>? ?? data['user'] as Map<String, dynamic>? ?? data;
    return DriverModel.fromJson(driverData);
  }

  Future<void> logout() async {
    try {
      await _apiClient.post(ApiConstants.logout);
    } catch (_) {
      // Ignore errors during logout
    }
    await _storage.delete(key: AppConstants.tokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.driverDataKey);
    await _storage.delete(key: AppConstants.isOnlineKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    return token != null && token.isNotEmpty;
  }

  Future<String?> getToken() async {
    return await _storage.read(key: AppConstants.tokenKey);
  }

  Future<DriverModel?> getCachedDriver() async {
    final data = await _storage.read(key: AppConstants.driverDataKey);
    if (data == null || data.isEmpty) return null;
    try {
      return DriverModel.fromJson({'name': data}); // simplified
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheDriver(DriverModel driver) async {
    await _storage.write(key: AppConstants.driverDataKey, value: driver.toJson().toString());
  }
}
