"""
Inventory selectors - Read queries
"""
from .models import StockMovement, InventoryAlert


def get_store_alerts(store, active_only=True):
    """Get inventory alerts for a store"""
    queryset = InventoryAlert.objects.filter(store=store).select_related('product')
    if active_only:
        queryset = queryset.filter(is_active=True)
    return queryset


def get_triggered_alerts(store=None):
    """Get currently triggered low stock alerts"""
    queryset = InventoryAlert.objects.filter(
        is_active=True, triggered_at__isnull=False
    ).select_related('product')
    if store:
        queryset = queryset.filter(store=store)
    return queryset
