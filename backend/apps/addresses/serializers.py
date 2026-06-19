"""
Address serializers
"""
from rest_framework import serializers
from .models import Address


class AddressSerializer(serializers.ModelSerializer):
    """Full address serializer"""
    class Meta:
        model = Address
        fields = [
            'id', 'label', 'governorate', 'city', 'district', 'street',
            'building', 'floor', 'apartment', 'landmark', 'latitude',
            'longitude', 'is_default', 'phone', 'notes', 'created_at', 'updated_at'
        ]
        read_only_fields = ['id', 'created_at', 'updated_at']


class AddressCreateSerializer(serializers.ModelSerializer):
    """Serializer for creating an address"""
    class Meta:
        model = Address
        fields = [
            'label', 'governorate', 'city', 'district', 'street',
            'building', 'floor', 'apartment', 'landmark', 'latitude',
            'longitude', 'is_default', 'phone', 'notes'
        ]
