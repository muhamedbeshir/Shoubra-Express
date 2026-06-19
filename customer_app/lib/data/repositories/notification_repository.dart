import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_providers.dart';
import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exceptions.dart';
import '../models/notification_model.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.read(apiClientProvider));
});

class NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepository(this._apiClient);

  /// Get all notifications for the authenticated user.
  Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await _apiClient.get(ApiConstants.notifications);

      final List<dynamic> jsonList;
      if (response is List) {
        jsonList = response;
      } else if (response is Map<String, dynamic> && response['data'] is List) {
        jsonList = response['data'] as List<dynamic>;
      } else {
        jsonList = [];
      }

      return jsonList
          .map((e) =>
              NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to load notifications: $e');
    }
  }

  /// Mark a single notification as read.
  Future<void> markAsRead(int notificationId) async {
    try {
      await _apiClient.put(
        '${ApiConstants.notifications}$notificationId/read',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to mark notification as read: $e');
    }
  }

  /// Mark all notifications as read.
  Future<void> markAllAsRead() async {
    try {
      await _apiClient.put('${ApiConstants.notifications}read-all');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(message: 'Failed to mark all as read: $e');
    }
  }
}
