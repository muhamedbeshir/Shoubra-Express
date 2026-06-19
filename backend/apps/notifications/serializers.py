"""
Notification serializers
"""
from rest_framework import serializers
from .models import Notification, Device


class NotificationSerializer(serializers.ModelSerializer):
    """Notification serializer"""
    type_display = serializers.CharField(source='get_type_display', read_only=True)

    class Meta:
        model = Notification
        fields = [
            'id', 'title', 'title_ar', 'body', 'body_ar',
            'type', 'type_display', 'data', 'is_read', 'created_at'
        ]
        read_only_fields = ['id', 'created_at']


class DeviceSerializer(serializers.ModelSerializer):
    """Device serializer"""
    class Meta:
        model = Device
        fields = ['id', 'fcm_token', 'device_type', 'is_active', 'created_at']
        read_only_fields = ['id', 'created_at']


class SendNotificationSerializer(serializers.Serializer):
    """Serializer for sending notifications (admin)"""
    user_ids = serializers.ListField(child=serializers.UUIDField())
    title = serializers.CharField()
    title_ar = serializers.CharField(required=False, allow_blank=True)
    body = serializers.CharField()
    body_ar = serializers.CharField(required=False, allow_blank=True)
    type = serializers.ChoiceField(choices=Notification.NotificationType.choices, default='system')


class MarkReadSerializer(serializers.Serializer):
    """Serializer for marking notifications as read"""
    notification_ids = serializers.ListField(
        child=serializers.UUIDField(), required=False
    )
