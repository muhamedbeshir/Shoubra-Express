"""
Driver admin
"""
from django.contrib import admin
from .models import Driver, DriverShift, DriverLocation

@admin.register(Driver)
class DriverAdmin(admin.ModelAdmin):
    list_display = ["user", "status", "vehicle_type", "documents_verified", "total_deliveries", "total_earnings"]
    list_filter = ["status", "vehicle_type", "documents_verified"]
    search_fields = ["user__email", "vehicle_plate"]

@admin.register(DriverShift)
class DriverShiftAdmin(admin.ModelAdmin):
    list_display = ["driver", "start_time", "end_time", "total_deliveries", "total_earnings"]

@admin.register(DriverLocation)
class DriverLocationAdmin(admin.ModelAdmin):
    list_display = ["driver", "latitude", "longitude", "created_at"]
