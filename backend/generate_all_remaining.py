#!/usr/bin/env python3
"""
Complete DRIVERS app generation
"""
import os
from pathlib import Path

BASE_DIR = Path(__file__).parent

def write_file(path, content):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(content)
    print(f"OK {path}")

print("[==] DRIVERS APP [==]")

# Services
write_file(f"{BASE_DIR}/apps/drivers/services.py", '''"""
Driver services
"""
from django.db import transaction
from django.utils import timezone
from decimal import Decimal
from .models import Driver, DriverShift, DriverLocation

@transaction.atomic
def driver_go_online(driver: Driver):
    if not driver.documents_verified:
        raise ValueError("Driver documents not verified")
    driver.status = Driver.Status.ONLINE
    driver.save(update_fields=["status"])
    return driver

@transaction.atomic
def driver_go_offline(driver: Driver):
    driver.status = Driver.Status.OFFLINE
    driver.save(update_fields=["status"])
    return driver

@transaction.atomic
def update_driver_location(driver: Driver, latitude: Decimal, longitude: Decimal):
    driver.current_latitude = latitude
    driver.current_longitude = longitude
    driver.last_location_update = timezone.now()
    driver.save(update_fields=["current_latitude", "current_longitude", "last_location_update"])
    return DriverLocation.objects.create(
        driver=driver, latitude=latitude, longitude=longitude
    )

@transaction.atomic
def complete_delivery(driver: Driver, earnings: Decimal):
    driver.total_deliveries += 1
    driver.total_earnings += earnings
    driver.save()
    return driver

@transaction.atomic
def create_driver(user, vehicle_type=Driver.VehicleType.MOTORCYCLE, **kwargs):
    return Driver.objects.create(user=user, vehicle_type=vehicle_type, **kwargs)

def find_available_drivers(store=None):
    qs = Driver.objects.filter(status=Driver.Status.ONLINE, documents_verified=True)
    if store:
        qs = qs.filter(assigned_store=store)
    return qs
''')

# Selectors
write_file(f"{BASE_DIR}/apps/drivers/selectors.py", '''"""
Driver selectors
"""
from .models import Driver, DriverShift, DriverLocation

def get_driver_by_user(user):
    return Driver.objects.get(user=user)

def get_available_drivers(store=None):
    qs = Driver.objects.filter(status=Driver.Status.ONLINE, documents_verified=True)
    if store:
        qs = qs.filter(assigned_store=store)
    return qs

def get_driver_shifts(driver, limit=10):
    return DriverShift.objects.filter(driver=driver).order_by("-start_time")[:limit]

def get_driver_locations(driver, limit=50):
    return DriverLocation.objects.filter(driver=driver).order_by("-created_at")[:limit]
''')

# Serializers
write_file(f"{BASE_DIR}/apps/drivers/serializers.py", '''"""
Driver serializers
"""
from rest_framework import serializers
from .models import Driver, DriverShift, DriverLocation

class DriverSerializer(serializers.ModelSerializer):
    user_email = serializers.CharField(source="user.email", read_only=True)
    is_available = serializers.ReadOnlyField()
    
    class Meta:
        model = Driver
        fields = [
            "id", "user", "user_email", "status", "vehicle_type", "vehicle_plate",
            "license_number", "documents_verified", "current_latitude", "current_longitude",
            "total_earnings", "total_deliveries", "average_rating", "is_available"
        ]
        read_only_fields = ["id", "status", "total_earnings", "total_deliveries", "average_rating"]

class DriverLocationSerializer(serializers.ModelSerializer):
    class Meta:
        model = DriverLocation
        fields = ["id", "driver", "latitude", "longitude", "speed", "heading", "created_at"]

class DriverShiftSerializer(serializers.ModelSerializer):
    class Meta:
        model = DriverShift
        fields = ["id", "driver", "start_time", "end_time", "total_deliveries", "total_earnings"]

class UpdateLocationSerializer(serializers.Serializer):
    latitude = serializers.DecimalField(max_digits=9, decimal_places=6)
    longitude = serializers.DecimalField(max_digits=9, decimal_places=6)
''')

# API Views
write_file(f"{BASE_DIR}/apps/drivers/api/views.py", '''"""
Driver API views
"""
from rest_framework import status, generics
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .serializers import DriverSerializer, DriverLocationSerializer, DriverShiftSerializer, UpdateLocationSerializer
from .services import driver_go_online, driver_go_offline, update_driver_location, complete_delivery, create_driver, get_driver_by_user
from .selectors import get_available_drivers, get_driver_shifts
from decimal import Decimal

class DriverProfileView(APIView):
    permission_classes = [IsAuthenticated]
    
    def get(self, request):
        try:
            driver = get_driver_by_user(request.user)
        except Exception:
            return Response({"error": "Driver profile not found"}, status=status.HTTP_404_NOT_FOUND)
        return Response(DriverSerializer(driver).data)

class GoOnlineView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        try:
            driver = get_driver_by_user(request.user)
            driver = driver_go_online(driver)
            return Response(DriverSerializer(driver).data)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class GoOfflineView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        try:
            driver = get_driver_by_user(request.user)
            driver = driver_go_offline(driver)
            return Response(DriverSerializer(driver).data)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class UpdateLocationView(APIView):
    permission_classes = [IsAuthenticated]
    
    def post(self, request):
        serializer = UpdateLocationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            driver = get_driver_by_user(request.user)
            location = update_driver_location(
                driver,
                serializer.validated_data["latitude"],
                serializer.validated_data["longitude"]
            )
            return Response(DriverLocationSerializer(location).data, status=status.HTTP_201_CREATED)
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class AvailableDriversView(generics.ListAPIView):
    serializer_class = DriverSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        store_id = self.request.query_params.get("store")
        return get_available_drivers(store_id)

class DriverShiftsView(generics.ListAPIView):
    serializer_class = DriverShiftSerializer
    permission_classes = [IsAuthenticated]
    
    def get_queryset(self):
        try:
            driver = get_driver_by_user(self.request.user)
            return get_driver_shifts(driver)
        except Exception:
            return DriverShift.objects.none()
''')

# URLs
write_file(f"{BASE_DIR}/apps/drivers/api/urls.py", '''"""
Driver API URLs
"""
from django.urls import path
from .views import (
    DriverProfileView, GoOnlineView, GoOfflineView,
    UpdateLocationView, AvailableDriversView, DriverShiftsView
)

urlpatterns = [
    path("profile/", DriverProfileView.as_view()),
    path("online/", GoOnlineView.as_view()),
    path("offline/", GoOfflineView.as_view()),
    path("location/", UpdateLocationView.as_view()),
    path("available/", AvailableDriversView.as_view()),
    path("shifts/", DriverShiftsView.as_view()),
]
''')

# Admin
write_file(f"{BASE_DIR}/apps/drivers/admin.py", '''"""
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
''')

print("[OK] Drivers app complete")
