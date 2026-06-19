"""
Inventory serializers
"""
from rest_framework import serializers
from .models import StockMovement, InventoryAlert


class StockMovementSerializer(serializers.ModelSerializer):
    """Stock movement serializer"""
    product_name = serializers.CharField(source='product.name', read_only=True)
    created_by_name = serializers.CharField(source='created_by.full_name', read_only=True, default=None)

    class Meta:
        model = StockMovement
        fields = [
            'id', 'product', 'product_name', 'store', 'quantity_change',
            'movement_type', 'reference', 'note', 'created_by',
            'created_by_name', 'created_at'
        ]
        read_only_fields = ['id', 'created_at']


class InventoryAlertSerializer(serializers.ModelSerializer):
    """Inventory alert serializer"""
    product_name = serializers.CharField(source='product.name', read_only=True)

    class Meta:
        model = InventoryAlert
        fields = [
            'id', 'product', 'product_name', 'store', 'threshold',
            'current_stock', 'is_active', 'triggered_at', 'created_at'
        ]
        read_only_fields = ['id', 'current_stock', 'triggered_at', 'created_at']


class StockAdjustSerializer(serializers.Serializer):
    """Serializer for stock adjustment"""
    product_id = serializers.UUIDField()
    quantity_change = serializers.IntegerField()
    movement_type = serializers.ChoiceField(choices=StockMovement.MovementType.choices)
    reference = serializers.CharField(required=False, allow_blank=True)
    note = serializers.CharField(required=False, allow_blank=True)
