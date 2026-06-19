"""
Notifications API views
"""
from rest_framework import status, generics
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from ..serializers import (
    NotificationSerializer, DeviceSerializer, MarkReadSerializer
)
from ..services import (
    mark_as_read, mark_all_as_read, get_user_notifications,
    get_unread_count, register_device, unregister_device
)


class NotificationListView(generics.ListAPIView):
    """List user's notifications"""
    serializer_class = NotificationSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        unread_only = self.request.query_params.get('unread_only', '').lower() == 'true'
        return get_user_notifications(self.request.user, unread_only=unread_only)


class NotificationMarkReadView(APIView):
    """Mark notification(s) as read"""
    permission_classes = [IsAuthenticated]

    def post(self, request, notification_id):
        try:
            notification = request.user.notifications.get(
                id=notification_id, is_deleted=False
            )
            mark_as_read(notification)
            return Response({'message': 'Notification marked as read'})
        except Exception:
            return Response(
                {'error': 'Notification not found'},
                status=status.HTTP_404_NOT_FOUND
            )


class NotificationMarkAllReadView(APIView):
    """Mark all notifications as read"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        count = mark_all_as_read(request.user)
        return Response({'message': f'{count} notifications marked as read'})


class NotificationUnreadCountView(APIView):
    """Get unread notification count"""
    permission_classes = [IsAuthenticated]

    def get(self, request):
        count = get_unread_count(request.user)
        return Response({'unread_count': count})


class DeviceRegisterView(APIView):
    """Register device for push notifications"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = DeviceSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        device = register_device(
            user=request.user,
            fcm_token=serializer.validated_data['fcm_token'],
            device_type=serializer.validated_data.get('device_type', 'android'),
        )
        return Response(DeviceSerializer(device).data, status=status.HTTP_201_CREATED)


class DeviceUnregisterView(APIView):
    """Unregister device from push notifications"""
    permission_classes = [IsAuthenticated]

    def post(self, request):
        fcm_token = request.data.get('fcm_token')
        if not fcm_token:
            return Response(
                {'error': 'fcm_token is required'},
                status=status.HTTP_400_BAD_REQUEST
            )
        unregister_device(request.user, fcm_token)
        return Response({'message': 'Device unregistered successfully'})
