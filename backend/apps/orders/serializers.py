"""
Order serializers
"""
from rest_framework import serializers
from .models import Order, OrderItem, OrderStatusLog


class OrderItemSerializer(serializers.ModelSerializer):
    """Order item serializer"""
    product_name = serializers.CharField(source='product.name', read_only=True)
    product_image = serializers.ImageField(source='product.main_image', read_only=True)

    class Meta:
        model = OrderItem
        fields = [
            'id', 'product', 'product_name', 'product_image',
            'quantity', 'unit_price', 'subtotal'
        ]
        read_only_fields = ['id', 'subtotal']


class OrderStatusLogSerializer(serializers.ModelSerializer):
    """Order status log serializer"""
    class Meta:
        model = OrderStatusLog
        fields = ['id', 'status', 'note', 'created_at']
        read_only_fields = ['id', 'created_at']


class OrderSerializer(serializers.ModelSerializer):
    """Full order serializer"""
    items = OrderItemSerializer(many=True, read_only=True)
    status_logs = OrderStatusLogSerializer(many=True, read_only=True)
    store_name = serializers.CharField(source='store.name', read_only=True)
    user_name = serializers.CharField(source='user.full_name', read_only=True)
    driver_name = serializers.CharField(source='driver.user.full_name', read_only=True, default=None)

    class Meta:
        model = Order
        fields = [
            'id', 'order_number', 'user', 'user_name', 'store', 'store_name',
            'driver', 'driver_name', 'status', 'subtotal', 'delivery_fee',
            'discount_amount', 'total', 'payment_method', 'payment_status',
            'delivery_address', 'notes', 'coupon', 'scheduled_time',
            'is_rated', 'items', 'status_logs', 'created_at', 'updated_at'
        ]
        read_only_fields = [
            'id', 'order_number', 'status', 'subtotal', 'delivery_fee',
            'discount_amount', 'total', 'payment_status', 'created_at', 'updated_at'
        ]


class OrderCreateSerializer(serializers.Serializer):
    """Serializer for creating an order"""
    store_id = serializers.UUIDField()
    items = serializers.ListField(child=serializers.DictField())
    delivery_address_id = serializers.UUIDField()
    payment_method_id = serializers.UUIDField()
    delivery_fee = serializers.DecimalField(max_digits=10, decimal_places=2, default=0)
    notes = serializers.CharField(required=False, allow_blank=True)
    coupon_code = serializers.CharField(required=False, allow_blank=True)
    scheduled_time = serializers.DateTimeField(required=False, allow_null=True)

    def validate_items(self, value):
        if not value:
            raise serializers.ValidationError("At least one item is required")
        for item in value:
            if 'product_id' not in item or 'quantity' not in item or 'unit_price' not in item:
                raise serializers.ValidationError(
                    "Each item must have product_id, quantity, and unit_price"
                )
        return value


class OrderStatusUpdateSerializer(serializers.Serializer):
    """Serializer for updating order status"""
    status = serializers.ChoiceField(choices=Order.Status.choices)
    note = serializers.CharField(required=False, allow_blank=True)


class OrderListSerializer(serializers.ModelSerializer):
    """Simplified order list serializer"""
    items_count = serializers.SerializerMethodField()
    store_name = serializers.CharField(source='store.name', read_only=True)

    class Meta:
        model = Order
        fields = [
            'id', 'order_number', 'store_name', 'status', 'total',
            'payment_status', 'items_count', 'created_at'
        ]
        read_only_fields = fields

    def get_items_count(self, obj):
        return obj.items.count()
