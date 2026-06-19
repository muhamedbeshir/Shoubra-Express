import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_exception.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/notification_repository.dart';

// ──────────────────────────────────────────────
// Notification State
// ──────────────────────────────────────────────

class NotificationState {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final bool isLoading;
  final String? error;

  const NotificationState({
    this.notifications = const [],
    this.unreadCount = 0,
    this.isLoading = false,
    this.error,
  });

  const NotificationState.initial()
      : notifications = const [],
        unreadCount = 0,
        isLoading = false,
        error = null;

  NotificationState copyWith({
    List<NotificationModel>? notifications,
    int? unreadCount,
    bool? isLoading,
    String? error,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  String toString() =>
      'NotificationState(notifications: ${notifications.length}, unreadCount: $unreadCount)';
}

// ──────────────────────────────────────────────
// Notification Notifier
// ──────────────────────────────────────────────

class NotificationNotifier extends StateNotifier<NotificationState> {
  final NotificationRepository _repository;

  NotificationNotifier(this._repository) : super(const NotificationState.initial());

  /// Fetch all notifications.
  Future<void> getNotifications() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final notifications = await _repository.getNotifications();
      final unreadCount = notifications.where((n) => !n.isRead).length;
      state = state.copyWith(
        notifications: notifications,
        unreadCount: unreadCount,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  /// Mark a single notification as read.
  Future<void> markAsRead(int notificationId) async {
    // Optimistic update
    final updatedNotifications = state.notifications.map((n) {
      if (n.id == notificationId) return n.copyWith(isRead: true);
      return n;
    }).toList();

    state = state.copyWith(
      notifications: updatedNotifications,
      unreadCount: updatedNotifications.where((n) => !n.isRead).length,
    );

    try {
      await _repository.markAsRead(notificationId);
    } on ApiException catch (e) {
      // Revert on failure
      state = state.copyWith(error: e.message);
      // Re-fetch to ensure consistency
      await getNotifications();
    } catch (e) {
      state = state.copyWith(error: e.toString());
      await getNotifications();
    }
  }

  /// Mark all notifications as read.
  Future<void> markAllAsRead() async {
    // Optimistic update
    final updatedNotifications = state.notifications
        .map((n) => n.copyWith(isRead: true))
        .toList();

    state = state.copyWith(
      notifications: updatedNotifications,
      unreadCount: 0,
      isLoading: true,
      error: null,
    );

    try {
      await _repository.markAllAsRead();
      state = state.copyWith(isLoading: false);
    } on ApiException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message,
      );
      // Re-fetch to revert
      await getNotifications();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      await getNotifications();
    }
  }

  /// Clear any error message.
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// ──────────────────────────────────────────────
// Provider
// ──────────────────────────────────────────────

final notificationProvider =
    StateNotifierProvider<NotificationNotifier, NotificationState>((ref) {
  final repository = ref.read(notificationRepositoryProvider);
  return NotificationNotifier(repository);
});
