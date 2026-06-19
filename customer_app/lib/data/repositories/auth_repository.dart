import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ref.read(apiClientProvider));
});

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  /// Log in with [phone] and [password].
  /// Returns a [UserModel] on success.
  Future<UserModel> login({
    required String phone,
    required String password,
  }) async {
    try {
      final response = await _apiClient.post(
        ApiConstants.login,
        data: {
          'phone': phone,
          'password': password,
        },
        withAuth: false,
      );

      // Store token from response
      final token = response['token'] as String? ??
          response['access'] as String?;
      if (token != null && token.isNotEmpty) {
        await _apiClient.updateToken(token);
      }

      final userData = response['user'] as Map<String, dynamic>? ?? response;
      return UserModel.fromJson(userData);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Login failed: $e');
    }
  }

  /// Register a new user.
  /// Returns a [UserModel] on success.
  Future<UserModel> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    String? avatar,
  }) async {
    try {
      final body = <String, dynamic>{
        'full_name': fullName,
        'phone': phone,
        'email': email,
        'password': password,
      };
      if (avatar != null) body['avatar'] = avatar;

      final response = await _apiClient.post(
        ApiConstants.register,
        data: body,
        withAuth: false,
      );

      final token = response['token'] as String? ??
          response['access'] as String?;
      if (token != null && token.isNotEmpty) {
        await _apiClient.updateToken(token);
      }

      final userData = response['user'] as Map<String, dynamic>? ?? response;
      return UserModel.fromJson(userData);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Registration failed: $e');
    }
  }

  /// Logout the current user.
  Future<void> logout() async {
    try {
      await _apiClient.post(ApiConstants.logout);
    } catch (_) {
      // Proceed with local logout even if the API call fails.
    } finally {
      await _apiClient.clearToken();
    }
  }

  /// Get the authenticated user's profile.
  Future<UserModel> getProfile() async {
    try {
      final response = await _apiClient.get(ApiConstants.profile);
      final userData = response['user'] as Map<String, dynamic>? ??
          response['data'] as Map<String, dynamic>? ??
          response;
      return UserModel.fromJson(userData is Map<String, dynamic>
          ? userData
          : <String, dynamic>{});
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load profile: $e');
    }
  }

  /// Update the user's profile.
  Future<UserModel> updateProfile({
    String? fullName,
    String? phone,
    String? email,
    String? avatar,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (fullName != null) body['full_name'] = fullName;
      if (phone != null) body['phone'] = phone;
      if (email != null) body['email'] = email;
      if (avatar != null) body['avatar'] = avatar;

      final response = await _apiClient.put(ApiConstants.profile, data: body);
      final userData = response['user'] as Map<String, dynamic>? ??
          response['data'] as Map<String, dynamic>? ??
          response;
      return UserModel.fromJson(userData is Map<String, dynamic>
          ? userData
          : <String, dynamic>{});
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to update profile: $e');
    }
  }

  /// Change the user's password.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiClient.post(
        ApiConstants.changePassword,
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to change password: $e');
    }
  }
}
