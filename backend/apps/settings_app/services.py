"""Platform settings services"""
from django.db import transaction
from .models import PlatformSetting, StoreMode, FeatureFlag

@transaction.atomic
def update_platform_setting(key, value, description=None):
    """Update or create a platform setting"""
    setting, created = PlatformSetting.objects.update_or_create(
        key=key,
        defaults={'value': value, 'description': description or ''}
    )
    return setting

def get_platform_setting(key, default=None):
    """Get a platform setting value"""
    try:
        setting = PlatformSetting.objects.get(key=key)
        return setting.value
    except PlatformSetting.DoesNotExist:
        return default

@transaction.atomic
def switch_store_mode(mode_type):
    """Switch between single_store and multi_vendor mode"""
    store_mode = StoreMode.get_current()
    if not store_mode.allow_mode_switch:
        raise ValueError('Mode switching is disabled')
    store_mode.current_mode = mode_type
    store_mode.save(update_fields=['current_mode', 'updated_at'])
    return store_mode

def is_multi_vendor_mode():
    """Check if platform is in multi-vendor mode"""
    store_mode = StoreMode.get_current()
    return store_mode.current_mode == StoreMode.ModeType.MULTI_VENDOR

@transaction.atomic
def toggle_feature_flag(name, enabled=None):
    """Toggle a feature flag"""
    flag, created = FeatureFlag.objects.get_or_create(name=name)
    if enabled is not None:
        flag.is_enabled = enabled
    else:
        flag.is_enabled = not flag.is_enabled
    flag.save(update_fields=['is_enabled', 'updated_at'])
    return flag

def is_feature_enabled(name):
    """Check if a feature is enabled"""
    try:
        flag = FeatureFlag.objects.get(name=name)
        return flag.is_enabled
    except FeatureFlag.DoesNotExist:
        return False
