"""
Notification services - Business logic
"""
from django.db import transaction
from .models import Notification, Device
from .fcm import send_push_message


@transaction.atomic
def send_notification(user, title, body, type=Notification.NotificationType.SYSTEM,
                      title_ar='', body_ar='', data=None) -> Notification:
    """Send a notification to a user"""
    notification = Notification.objects.create(
        user=user,
        title=title,
        title_ar=title_ar or title,
        body=body,
        body_ar=body_ar or body,
        type=type,
        data=data or {},
    )
    return notification


@transaction.atomic
def send_bulk_notification(users, title, body, type=Notification.NotificationType.SYSTEM,
                           title_ar='', body_ar='', data=None):
    """Send notification to multiple users"""
    notifications = []
    for user in users:
        notifications.append(Notification(
            user=user,
            title=title,
            title_ar=title_ar or title,
            body=body,
            body_ar=body_ar or body,
            type=type,
            data=data or {},
        ))
    Notification.objects.bulk_create(notifications)

    # Send push notifications to all users' devices
    for user in users:
        devices = Device.objects.filter(user=user, is_active=True)
        for device in devices:
            send_push_message(
                fcm_token=device.fcm_token,
                title=title_ar or title,
                body=body_ar or body,
                data=data,
            )

    return notifications


@transaction.atomic
def mark_as_read(notification: Notification) -> Notification:
    """Mark a notification as read"""
    notification.is_read = True
    notification.save(update_fields=['is_read', 'updated_at'])
    return notification


@transaction.atomic
def mark_all_as_read(user) -> int:
    """Mark all notifications as read for a user"""
    count = Notification.objects.filter(user=user, is_read=False).update(is_read=True)
    return count


def get_user_notifications(user, unread_only=False, limit=50):
    """Get notifications for a user"""
    queryset = Notification.objects.filter(user=user, is_deleted=False)
    if unread_only:
        queryset = queryset.filter(is_read=False)
    return queryset[:limit]


def get_unread_count(user) -> int:
    """Get unread notification count"""
    return Notification.objects.filter(user=user, is_read=False, is_deleted=False).count()


@transaction.atomic
def register_device(user, fcm_token, device_type=Device.DeviceType.ANDROID) -> Device:
    """Register a device for push notifications"""
    device, created = Device.objects.update_or_create(
        user=user,
        fcm_token=fcm_token,
        defaults={
            'device_type': device_type,
            'is_active': True,
        }
    )
    return device


@transaction.atomic
def unregister_device(user, fcm_token) -> bool:
    """Unregister a device"""
    updated = Device.objects.filter(user=user, fcm_token=fcm_token).update(is_active=False)
    return updated > 0


@transaction.atomic
def send_push_notification(user, title, body, type=Notification.NotificationType.SYSTEM,
                           title_ar='', body_ar='', data=None) -> Notification:
    """Send push notification via Firebase"""
    # Create in-app notification
    notification = send_notification(user, title, body, type=type,
                                      title_ar=title_ar, body_ar=body_ar, data=data)

    # Send FCM push
    devices = Device.objects.filter(user=user, is_active=True)
    for device in devices:
        send_push_message(
            fcm_token=device.fcm_token,
            title=title_ar or title,
            body=body_ar or body,
            data=data,
        )

    return notification
