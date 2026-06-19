"""
Inventory services - Business logic
"""
from django.db import transaction
from django.utils import timezone
from .models import StockMovement, InventoryAlert
from apps.products.models import Product
from apps.stores.models import Store


def get_stock_level(product, store) -> int:
    """Get current stock level for a product in a store"""
    movements = StockMovement.objects.filter(product=product, store=store)
    total = movements.aggregate(total=models.Sum('quantity_change'))['total']
    return total or 0


@transaction.atomic
def adjust_stock(product, store, quantity_change, movement_type,
                 reference='', note='', created_by=None) -> StockMovement:
    """Record a stock movement"""
    movement = StockMovement.objects.create(
        product=product,
        store=store,
        quantity_change=quantity_change,
        movement_type=movement_type,
        reference=reference,
        note=note,
        created_by=created_by,
    )

    # Check low stock alerts
    check_low_stock(product, store)

    return movement


def check_low_stock(product, store):
    """Check and trigger low stock alerts"""
    current = get_stock_level(product, store)
    alerts = InventoryAlert.objects.filter(
        product=product, store=store, is_active=True
    )
    for alert in alerts:
        alert.current_stock = current
        if current <= alert.threshold:
            alert.triggered_at = timezone.now()
        else:
            alert.triggered_at = None
        alert.save(update_fields=['current_stock', 'triggered_at', 'updated_at'])
    return alerts


def get_movement_history(product, store, limit=50):
    """Get stock movement history"""
    return StockMovement.objects.filter(
        product=product, store=store
    ).select_related('created_by').order_by('-created_at')[:limit]


@transaction.atomic
def set_alert_threshold(product, store, threshold) -> InventoryAlert:
    """Set or update low stock alert threshold"""
    current = get_stock_level(product, store)
    alert, created = InventoryAlert.objects.update_or_create(
        product=product,
        store=store,
        defaults={
            'threshold': threshold,
            'current_stock': current,
            'is_active': True,
        }
    )
    return alert


def get_product_stores(product):
    """Get stores that have stock movements for a product"""
    store_ids = StockMovement.objects.filter(
        product=product
    ).values_list('store', flat=True).distinct()
    return Store.objects.filter(id__in=store_ids)


from django.db import models
