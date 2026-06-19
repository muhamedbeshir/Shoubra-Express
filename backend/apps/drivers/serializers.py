"""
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
