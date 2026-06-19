"""
Cart services - Business logic
"""
from decimal import Decimal
from django.db import transaction
from .models import Cart, CartItem
from core.exceptions import StockUnavailableError


@transaction.atomic
def get_or_create_cart(user, store):
    """Get or create a cart for user and store"""
    cart, created = Cart.objects.get_or_create(user=user, store=store)
    return cart


@transaction.atomic
def add_to_cart(cart, product, quantity=1) -> CartItem:
    """Add a product to cart"""
    if not product.is_available:
        raise StockUnavailableError(f"{product.name} is not available")

    cart_item, created = CartItem.objects.get_or_create(
        cart=cart,
        product=product,
        defaults={
            'quantity': quantity,
            'unit_price': product.price,
            'subtotal': product.price * quantity,
        }
    )

    if not created:
        cart_item.quantity += quantity
        cart_item.unit_price = product.price
        cart_item.save()

    return cart_item


@transaction.atomic
def update_cart_item_quantity(cart_item: CartItem, quantity: int) -> CartItem:
    """Update quantity of a cart item"""
    if quantity <= 0:
        cart_item.delete()
        return None
    cart_item.quantity = quantity
    cart_item.save()
    return cart_item


@transaction.atomic
def remove_from_cart(cart_item: CartItem) -> None:
    """Remove an item from cart"""
    cart_item.delete()


@transaction.atomic
def clear_cart(cart: Cart) -> None:
    """Remove all items from cart"""
    cart.items.all().delete()


def get_cart_summary(cart: Cart) -> dict:
    """Get cart summary with totals"""
    items = cart.items.filter(is_deleted=False).select_related('product')
    total_items = sum(item.quantity for item in items)
    subtotal = sum(item.subtotal for item in items)

    return {
        'cart_id': cart.id,
        'store': cart.store.name,
        'total_items': total_items,
        'subtotal': subtotal,
        'items_count': items.count(),
    }
