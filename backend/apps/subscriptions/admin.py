"""
Subscription admin
"""
from django.contrib import admin
from .models import SubscriptionPlan, UserSubscription


@admin.register(SubscriptionPlan)
class SubscriptionPlanAdmin(admin.ModelAdmin):
    list_display = ['name', 'name_ar', 'tier', 'price', 'duration_days', 'is_active']
    list_filter = ['tier', 'is_active']
    search_fields = ['name', 'name_ar', 'description', 'description_ar']


@admin.register(UserSubscription)
class UserSubscriptionAdmin(admin.ModelAdmin):
    list_display = ['user', 'plan', 'start_date', 'end_date', 'is_active', 'auto_renew']
    list_filter = ['is_active', 'auto_renew', 'plan']
    search_fields = ['user__phone', 'user__email']
    date_hierarchy = 'start_date'
