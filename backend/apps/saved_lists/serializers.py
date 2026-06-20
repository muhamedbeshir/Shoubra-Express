"""
Saved Lists serializers
"""
from rest_framework import serializers
from .models import SavedList, SavedListItem, FrequentItem
from apps.products.serializers import ProductSerializer


class SavedListItemSerializer(serializers.ModelSerializer):
    product_detail = ProductSerializer(source='product', read_only=True)

    class Meta:
        model = SavedListItem
        fields = [
            'id', 'saved_list', 'product', 'product_detail',
            'quantity', 'notes', 'created_at',
        ]
        read_only_fields = ['id', 'saved_list', 'created_at']


class SavedListSerializer(serializers.ModelSerializer):
    items = SavedListItemSerializer(many=True, read_only=True)

    class Meta:
        model = SavedList
        fields = [
            'id', 'user', 'name', 'name_ar', 'is_default',
            'items_count', 'total_estimated', 'items',
            'created_at', 'updated_at',
        ]
        read_only_fields = ['id', 'user', 'items_count', 'total_estimated', 'created_at', 'updated_at']


class SavedListCreateSerializer(serializers.Serializer):
    name = serializers.CharField(max_length=100)
    name_ar = serializers.CharField(max_length=100, required=False, allow_blank=True)
    is_default = serializers.BooleanField(default=False)


class AddItemSerializer(serializers.Serializer):
    product_id = serializers.UUIDField()
    quantity = serializers.IntegerField(default=1, min_value=1)
    notes = serializers.CharField(max_length=255, required=False, allow_blank=True)


class FrequentItemSerializer(serializers.ModelSerializer):
    product_detail = ProductSerializer(source='product', read_only=True)

    class Meta:
        model = FrequentItem
        fields = [
            'id', 'product', 'product_detail',
            'order_count', 'last_ordered', 'typical_quantity',
        ]
        read_only_fields = ['id', 'order_count', 'last_ordered', 'typical_quantity']


class ReorderListSerializer(serializers.Serializer):
    list_id = serializers.UUIDField()
