"""Platform settings serializers"""
from rest_framework import serializers
from .models import PlatformSetting, StoreMode, FeatureFlag

class PlatformSettingSerializer(serializers.ModelSerializer):
    class Meta:
        model = PlatformSetting
        fields = ['id', 'key', 'value', 'description', 'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']

class StoreModeSerializer(serializers.ModelSerializer):
    class Meta:
        model = StoreMode
        fields = ['id', 'current_mode', 'allow_mode_switch', 'default_commission_rate', 'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']

class FeatureFlagSerializer(serializers.ModelSerializer):
    class Meta:
        model = FeatureFlag
        fields = ['id', 'name', 'is_enabled', 'description', 'rollout_percentage', 'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']
