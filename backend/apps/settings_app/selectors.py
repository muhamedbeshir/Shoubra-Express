"""Platform settings selectors"""
from .models import PlatformSetting, StoreMode, FeatureFlag

def get_all_platform_settings():
    """Get all platform settings"""
    return PlatformSetting.objects.all()

def get_store_mode():
    """Get current store mode"""
    return StoreMode.get_current()

def get_all_feature_flags():
    """Get all feature flags"""
    return FeatureFlag.objects.all()

def get_enabled_feature_flags():
    """Get enabled feature flags"""
    return FeatureFlag.objects.filter(is_enabled=True)
