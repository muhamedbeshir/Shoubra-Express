"""
Tests for notifications API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status


class TestNotificationList:
    """Test notification listing."""

    def test_notification_list(self, auth_client, customer_user):
        """List user notifications."""
        from apps.notifications.models import Notification
        Notification.objects.create(
            user=customer_user,
            title='Test Notification',
            body='This is a test notification.',
            type='system',
        )
        url = reverse('notification-list')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_notification_list_unauthenticated(self, api_client):
        """Unauthenticated user cannot list notifications."""
        url = reverse('notification-list')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


class TestNotificationMarkRead:
    """Test marking notifications as read."""

    def test_notification_mark_read(self, auth_client, customer_user):
        """Mark a single notification as read."""
        from apps.notifications.models import Notification
        notification = Notification.objects.create(
            user=customer_user,
            title='Unread',
            body='Please read me',
            type='system',
            is_read=False,
        )
        url = reverse('notification-mark-read', kwargs={'notification_id': notification.id})
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data

        # Verify it's read
        notification.refresh_from_db()
        assert notification.is_read is True

    def test_notification_mark_read_not_found(self, auth_client):
        """Marking non-existent notification returns 404."""
        url = reverse('notification-mark-read', kwargs={
            'notification_id': '00000000-0000-0000-0000-000000000000'
        })
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND


class TestNotificationMarkAllRead:
    """Test marking all notifications as read."""

    def test_notification_mark_all_read(self, auth_client, customer_user):
        """Mark all notifications as read."""
        from apps.notifications.models import Notification
        for i in range(3):
            Notification.objects.create(
                user=customer_user,
                title=f'Notification {i}',
                body=f'Body {i}',
                type='system',
                is_read=False,
            )

        url = reverse('notification-mark-all-read')
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data


class TestUnreadCount:
    """Test unread notification count."""

    def test_unread_count(self, auth_client, customer_user):
        """Get unread notification count."""
        from apps.notifications.models import Notification
        Notification.objects.create(
            user=customer_user,
            title='Unread 1',
            body='Body 1',
            type='system',
            is_read=False,
        )
        Notification.objects.create(
            user=customer_user,
            title='Unread 2',
            body='Body 2',
            type='system',
            is_read=False,
        )

        url = reverse('notification-unread-count')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['unread_count'] == 2


class TestDeviceRegistration:
    """Test device registration for push notifications."""

    def test_device_register(self, auth_client):
        """Register a device for push notifications."""
        url = reverse('device-register')
        data = {
            'fcm_token': 'test-fcm-token-123',
            'device_type': 'android',
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['fcm_token'] == 'test-fcm-token-123'

    def test_device_register_duplicate(self, auth_client):
        """Register the same device again updates it."""
        url = reverse('device-register')
        data = {
            'fcm_token': 'duplicate-token',
            'device_type': 'android',
        }
        response1 = auth_client.post(url, data, format='json')
        assert response1.status_code == status.HTTP_201_CREATED

        response2 = auth_client.post(url, data, format='json')
        assert response2.status_code == status.HTTP_201_CREATED

    def test_device_unregister(self, auth_client, customer_user):
        """Unregister a device."""
        from apps.notifications.models import Device
        Device.objects.create(
            user=customer_user,
            fcm_token='token-to-remove',
            device_type='android',
        )
        url = reverse('device-unregister')
        data = {'fcm_token': 'token-to-remove'}
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data

    def test_device_unregister_missing_token(self, auth_client):
        """Unregister without token should fail."""
        url = reverse('device-unregister')
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST
