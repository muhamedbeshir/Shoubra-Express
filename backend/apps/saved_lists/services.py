"""
Saved Lists services - Business logic
"""
from decimal import Decimal
from django.db import transaction as db_transaction
from django.db.models import Sum, F
from .models import SavedList, SavedListItem, FrequentItem
from .selectors import get_list_by_id
from apps.cart.services import add_to_cart


@db_transaction.atomic
def create_list(user, name, name_ar='', is_default=False):
    """Create a new saved list for a user"""
    if is_default:
        # Unset any existing default list
        SavedList.objects.filter(user=user, is_default=True).update(is_default=False)

    return SavedList.objects.create(
        user=user,
        name=name,
        name_ar=name_ar or name,
        is_default=is_default,
    )


@db_transaction.atomic
def add_item_to_list(user, list_id, product_id, quantity=1, notes=''):
    """Add a product to a saved list"""
    saved_list = get_list_by_id(list_id, user)
    product = get_product_for_list(product_id)

    item, created = SavedListItem.objects.get_or_create(
        saved_list=saved_list,
        product=product,
        defaults={
            'quantity': quantity,
            'notes': notes,
        },
    )
    if not created:
        item.quantity = quantity
        item.notes = notes
        item.save(update_fields=['quantity', 'notes'])

    # Update list counts
    _update_list_totals(saved_list)

    return item


@db_transaction.atomic
def remove_item_from_list(user, list_id, item_id):
    """Remove an item from a saved list"""
    saved_list = get_list_by_id(list_id, user)
    item = SavedListItem.objects.get(id=item_id, saved_list=saved_list)
    item.delete()
    _update_list_totals(saved_list)
    return saved_list


def _update_list_totals(saved_list):
    """Recalculate saved list totals"""
    items = SavedListItem.objects.filter(saved_list=saved_list)
    saved_list.items_count = items.count()

    total = items.aggregate(
        total=Sum(F('product__price') * F('quantity'))
    )['total'] or Decimal('0')
    saved_list.total_estimated = total
    saved_list.save(update_fields=['items_count', 'total_estimated'])


@db_transaction.atomic
def reorder_list(user, list_id, cart=None):
    """Add all items from a saved list to the cart"""
    from apps.cart.models import Cart

    saved_list = get_list_by_id(list_id, user)
    if not cart:
        cart, _ = Cart.objects.get_or_create(user=user)

    items_added = 0
    for item in saved_list.items.all():
        try:
            add_to_cart(cart, item.product, item.quantity)
            items_added += 1
        except Exception:
            continue

    return items_added


@db_transaction.atomic
def record_frequent_purchase(user, product, quantity=1):
    """Record or update a frequent item for smart reorder"""
    freq_item, created = FrequentItem.objects.get_or_create(
        user=user,
        product=product,
        defaults={
            'order_count': 1,
            'typical_quantity': quantity,
        },
    )
    if not created:
        freq_item.order_count = F('order_count') + 1
        freq_item.typical_quantity = quantity
        freq_item.save(update_fields=['order_count', 'typical_quantity', 'last_ordered'])
        # Refresh to get updated value
        freq_item.refresh_from_db()

    return freq_item


def get_product_for_list(product_id):
    """Get a product by ID"""
    from apps.products.models import Product
    return Product.objects.get(id=product_id, is_active=True, is_available=True)
