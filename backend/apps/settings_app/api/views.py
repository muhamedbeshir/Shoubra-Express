"""Platform settings API views"""
from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, IsAdminUser
from ..serializers import PlatformSettingSerializer, StoreModeSerializer, FeatureFlagSerializer
from ..services import update_platform_setting, switch_store_mode, toggle_feature_flag
from ..selectors import get_all_platform_settings, get_store_mode, get_all_feature_flags

class PlatformSettingListView(generics.ListAPIView):
    """List all platform settings"""
    serializer_class = PlatformSettingSerializer
    permission_classes = [IsAuthenticated, IsAdminUser]
    queryset = get_all_platform_settings()

class PlatformSettingUpdateView(APIView):
    """Update a platform setting"""
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def put(self, request, key):
        value = request.data.get('value')
        description = request.data.get('description')
        try:
            setting = update_platform_setting(key, value, description)
            return Response(PlatformSettingSerializer(setting).data)
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)

class StoreModeView(APIView):
    """Get and update store mode"""
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def get(self, request):
        mode = get_store_mode()
        return Response(StoreModeSerializer(mode).data)
    
    def post(self, request):
        mode_type = request.data.get('current_mode')
        try:
            mode = switch_store_mode(mode_type)
            return Response(StoreModeSerializer(mode).data)
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)

class FeatureFlagListView(generics.ListAPIView):
    """List all feature flags"""
    serializer_class = FeatureFlagSerializer
    permission_classes = [IsAuthenticated, IsAdminUser]
    queryset = get_all_feature_flags()

class FeatureFlagToggleView(APIView):
    """Toggle a feature flag"""
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def post(self, request, name):
        enabled = request.data.get('enabled')
        try:
            flag = toggle_feature_flag(name, enabled)
            return Response(FeatureFlagSerializer(flag).data)
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)
