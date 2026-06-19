import '../../core/constants/api_constants.dart';
import '../../core/network/api_client.dart';
import '../models/notification_model.dart';

class NotificationRepository {
  final ApiClient _apiClient;

  NotificationRepository(this._apiClient);

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.get(ApiConstants.notifications);
    final data = response['data'] as List<dynamic>? ?? response['results'] as List<dynamic>? ?? [];
    return data
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> markAsRead(int notificationId) async {
    await _apiClient.post(ApiConstants.notificationRead(notificationId));
  }

  Future<void> markAllAsRead() async {
    await _apiClient.post('${ApiConstants.notifications}read-all/');
  }

  Future<int> getUnreadCount() async {
    final response = await _apiClient.get(
      ApiConstants.notifications,
      queryParameters: {'unread_only': true},
    );
    final data = response['data'] as List<dynamic>? ?? [];
    return data.length;
  }
}
