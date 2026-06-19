"""
Store admin
"""
from django.contrib import admin
from .models import Store, StoreEmployee, OperatingHour, ServiceArea

@admin.register(Store)
class StoreAdmin(admin.ModelAdmin):
    list_display = ['name', 'phone', 'is_active', 'delivery_fee', 'minimum_order', 'created_at']
    list_filter = ['is_active']
    search_fields = ['name', 'phone', 'address']

@admin.register(StoreEmployee)
class StoreEmployeeAdmin(admin.ModelAdmin):
    list_display = ['user', 'store', 'role', 'is_active']
    list_filter = ['role', 'is_active', 'store']

@admin.register(OperatingHour)
class OperatingHourAdmin(admin.ModelAdmin):
    list_display = ['store', 'day_of_week', 'opening_time', 'closing_time', 'is_closed']
    list_filter = ['day_of_week', 'is_closed']

@admin.register(ServiceArea)
class ServiceAreaAdmin(admin.ModelAdmin):
    list_display = ['store', 'name', 'delivery_fee', 'estimated_delivery_minutes', 'is_active']
    list_filter = ['is_active', 'store']
