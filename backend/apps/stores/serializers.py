"""
Store serializers
"""
from rest_framework import serializers
from .models import Store, StoreEmployee, OperatingHour, ServiceArea
from apps.accounts.serializers import UserSerializer

class OperatingHourSerializer(serializers.ModelSerializer):
    """Operating hour serializer"""
    class Meta:
        model = OperatingHour
        fields = ['id', 'day_of_week', 'opening_time', 'closing_time', 'is_closed']

class ServiceAreaSerializer(serializers.ModelSerializer):
    """Service area serializer"""
    class Meta:
        model = ServiceArea
        fields = ['id', 'name', 'name_ar', 'polygon', 'delivery_fee', 'estimated_delivery_minutes', 'is_active']

class StoreSerializer(serializers.ModelSerializer):
    """Store serializer"""
    operating_hours = OperatingHourSerializer(many=True, read_only=True)
    service_areas = ServiceAreaSerializer(many=True, read_only=True)
    is_open = serializers.ReadOnlyField()
    
    class Meta:
        model = Store
        fields = [
            'id', 'name', 'name_ar', 'description', 'description_ar', 'phone', 'email',
            'address', 'latitude', 'longitude', 'opening_time', 'closing_time',
            'is_active', 'delivery_radius_km', 'minimum_order', 'delivery_fee',
            'free_delivery_threshold', 'commission_rate', 'logo', 'cover_image',
            'operating_hours', 'service_areas', 'is_open', 'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']

class StoreListSerializer(serializers.ModelSerializer):
    """Store list serializer (simplified)"""
    is_open = serializers.ReadOnlyField()
    
    class Meta:
        model = Store
        fields = [
            'id', 'name', 'name_ar', 'logo', 'address', 'latitude', 'longitude',
            'delivery_fee', 'minimum_order', 'is_open',
        ]

class StoreEmployeeSerializer(serializers.ModelSerializer):
    """Store employee serializer"""
    user = UserSerializer(read_only=True)
    user_id = serializers.UUIDField(write_only=True)
    
    class Meta:
        model = StoreEmployee
        fields = ['id', 'user', 'user_id', 'store', 'role', 'is_active', 'created_at']
        read_only_fields = ['id', 'store', 'created_at']
