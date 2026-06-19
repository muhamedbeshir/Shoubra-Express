"""
Order selectors - Read queries
"""
from .models import Order, OrderItem, OrderStatusLog


def get_order_by_id(order_id):
    """Get order by ID"""
    return Order.objects.get(id=order_id, is_deleted=False)


def get_user_orders(user, status=None):
    """Get orders for a user"""
    queryset = Order.objects.filter(user=user, is_deleted=False).select_related(
        'store', 'delivery_address'
    ).prefetch_related('items')
    if status:
        queryset = queryset.filter(status=status)
    return queryset


def get_store_orders(store, status=None):
    """Get orders for a store"""
    queryset = Order.objects.filter(store=store, is_deleted=False).select_related(
        'user', 'delivery_address'
    ).prefetch_related('items')
    if status:
        queryset = queryset.filter(status=status)
    return queryset


def get_order_detail(order_id):
    """Get order detail with all relations"""
    return Order.objects.select_related(
        'user', 'store', 'driver', 'delivery_address', 'payment_method', 'coupon'
    ).prefetch_related('items', 'status_logs').get(id=order_id, is_deleted=False)
