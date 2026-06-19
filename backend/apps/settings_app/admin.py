"""Platform settings admin"""
from django.contrib import admin
from .models import PlatformSetting, StoreMode, FeatureFlag

@admin.register(PlatformSetting)
class PlatformSettingAdmin(admin.ModelAdmin):
    list_display = ['key', 'description', 'created_at', 'updated_at']
    search_fields = ['key', 'description']

@admin.register(StoreMode)
class StoreModeAdmin(admin.ModelAdmin):
    list_display = ['current_mode', 'allow_mode_switch', 'default_commission_rate']

@admin.register(FeatureFlag)
class FeatureFlagAdmin(admin.ModelAdmin):
    list_display = ['name', 'is_enabled', 'rollout_percentage', 'description']
    list_filter = ['is_enabled']
    search_fields = ['name', 'description']
