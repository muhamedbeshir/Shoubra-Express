# Phase 8: Cart System

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 8 — Shopping Cart System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Cart Lifecycle](#2-cart-lifecycle)
3. [Add/Update/Remove Items](#3-addupdateremove-items)
4. [Cart per User per Store](#4-cart-per-user-per-store)
5. [Price Calculations](#5-price-calculations)
6. [Coupon Application](#6-coupon-application)
7. [Cart Expiry & Cleanup](#7-cart-expiry--cleanup)
8. [API Endpoints Reference](#8-api-endpoints-reference)

---

## 1. Overview

The Cart system manages the shopping cart lifecycle from item addition through checkout. Each customer has a single active cart per store. The cart holds real-time price snapshots, calculates totals, and supports coupon application.

### Core Models

| Model | Purpose |
|-------|---------|
| `Cart` | Cart container linked to user + store |
| `CartItem` | Individual product in the cart |

### Key Features

- One active cart per user per store
- Real-time price snapshots on add
- Automatic stock verification
- Coupon discount calculation
- Cart expiry after 24 hours of inactivity
- Cart restoration on login

---

## 2. Cart Lifecycle

### 2.1 States

```
EMPTY ──→ ACTIVE ──→ CHECKED_OUT
                ↑
                └── EXPIRED (24h inactivity)
```

| State | Description |
|-------|-------------|
| **Empty** | No cart exists or cart has no items |
| **Active** | Cart has items, awaiting checkout |
| **Checked Out** | Order created, cart deactivated |
| **Expired** | Inactive for 24+ hours, items released |

### 2.2 Cart Model

```python
class Cart(BaseModel):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='carts')
    store = models.ForeignKey('stores.Store', on_delete=models.CASCADE, related_name='carts')
    notes = models.TextField(blank=True)
    coupon = models.ForeignKey('coupons.Coupon', on_delete=models.SET_NULL, null=True, blank=True)
    is_active = models.BooleanField(default=True)
    
    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=['user', 'store'],
                condition=Q(is_active=True),
                name='unique_active_cart_per_user_store'
            )
        ]
```

### 2.3 CartItem Model

```python
class CartItem(BaseModel):
    cart = models.ForeignKey(Cart, on_delete=models.CASCADE, related_name='items')
    product = models.ForeignKey('products.Product', on_delete=models.CASCADE)
    quantity = models.DecimalField(max_digits=12, decimal_places=3)
    unit_price = models.DecimalField(max_digits=10, decimal_places=2)
    total_price = models.DecimalField(max_digits=12, decimal_places=2)
    
    class Meta:
        unique_together = ['cart', 'product']
```

---

## 3. Add/Update/Remove Items

### 3.1 Add to Cart

```python
@transaction.atomic
def add_to_cart(user, product_id, quantity=1):
    """Add product to user's active cart for the product's store"""
    product = get_object_or_404(Product, id=product_id, is_active=True, is_available=True)
    
    # Check stock
    stock = product.inventory
    if stock.available_quantity < quantity:
        raise ValidationError(f"Insufficient stock. Available: {stock.available_quantity}")
    
    # Get or create cart
    cart, created = Cart.objects.get_or_create(
        user=user,
        store=product.store,
        is_active=True,
        defaults={'is_active': True}
    )
    
    # Add or update item
    cart_item, item_created = CartItem.objects.get_or_create(
        cart=cart,
        product=product,
        defaults={
            'quantity': quantity,
            'unit_price': product.price,
            'total_price': product.price * quantity
        }
    )
    
    if not item_created:
        # Update quantity and price
        cart_item.quantity += quantity
        cart_item.unit_price = product.price  # Update to current price
        cart_item.total_price = cart_item.unit_price * cart_item.quantity
        cart_item.save()
    
    # Recalculate cart totals
    recalculate_cart(cart)
    
    return cart_item
```

### 3.2 Update Item Quantity

```python
def update_cart_item(cart_item_id, quantity, user):
    """Update cart item quantity"""
    item = get_object_or_404(CartItem, id=cart_item_id, cart__user=user, cart__is_active=True)
    
    if quantity <= 0:
        item.delete()
        return None
    
    # Validate stock
    stock = item.product.inventory
    if stock.available_quantity < quantity:
        raise ValidationError(f"Insufficient stock. Available: {stock.available_quantity}")
    
    item.quantity = quantity
    item.total_price = item.unit_price * quantity
    item.save()
    
    recalculate_cart(item.cart)
    
    return item
```

### 3.3 Remove Item

```python
def remove_cart_item(cart_item_id, user):
    """Remove item from cart"""
    item = get_object_or_404(CartItem, id=cart_item_id, cart__user=user)
    cart = item.cart
    item.delete()
    
    recalculate_cart(cart)
    
    # Clean up empty cart
    if not cart.items.exists():
        cart.is_active = False
        cart.save()
```

---

## 4. Cart per User per Store

### 4.1 Unique Constraint

```python
class Meta:
    constraints = [
        models.UniqueConstraint(
            fields=['user', 'store'],
            condition=Q(is_active=True),
            name='unique_active_cart_per_user_store'
        )
    ]
```

This ensures a customer can have only one active cart per store. When checking out, the cart is deactivated (`is_active=False`), allowing a new cart to be created.

### 4.2 Multi-Vendor Mode

In multi-vendor mode, customers can have active carts with **multiple stores simultaneously**. Each store gets its own cart:

```python
def get_user_carts(user):
    """Get all active carts for user (multi-vendor support)"""
    return Cart.objects.filter(user=user, is_active=True).prefetch_related(
        'items', 'items__product', 'store'
    )
```

---

## 5. Price Calculations

### 5.1 Cart Totals

```python
def recalculate_cart(cart):
    """Recalculate all cart totals"""
    items = cart.items.all()
    
    subtotal = sum(item.total_price for item in items)
    total_items = sum(item.quantity for item in items)
    
    # Delivery fee (from store)
    delivery_fee = cart.store.delivery_fee
    
    # Free delivery threshold
    if cart.store.free_delivery_threshold and subtotal >= cart.store.free_delivery_threshold:
        delivery_fee = 0
    
    # Coupon discount
    discount_amount = Decimal('0.00')
    if cart.coupon:
        discount_amount = calculate_coupon_discount(cart.coupon, subtotal)
    
    # Tax (14% VAT for Egypt)
    tax_rate = Decimal('0.14')
    tax_amount = (subtotal - discount_amount) * tax_rate
    
    total = subtotal + delivery_fee - discount_amount + tax_amount
    
    # Store in session/cache (not in DB - cart is transient)
    cart.subtotal = subtotal
    cart.delivery_fee = delivery_fee
    cart.discount_amount = discount_amount
    cart.tax_amount = tax_amount
    cart.total = total
    cart.total_items = total_items
    cart.save(update_fields=['updated_at'])  # Trigger update
    
    return {
        'subtotal': subtotal,
        'delivery_fee': delivery_fee,
        'discount_amount': discount_amount,
        'tax_amount': tax_amount,
        'total': total,
        'total_items': total_items,
    }
```

### 5.2 Price Breakdown Response

```json
{
    "success": true,
    "data": {
        "cart_id": "uuid",
        "items": [
            {
                "id": "uuid",
                "product": {
                    "id": "uuid",
                    "name": "Fresh Tomato",
                    "main_image": "https://..."
                },
                "quantity": 2,
                "unit_price": "25.00",
                "total_price": "50.00"
            }
        ],
        "summary": {
            "subtotal": "150.00",
            "delivery_fee": "10.00",
            "discount_amount": "-15.00",
            "tax_amount": "18.90",
            "total": "163.90",
            "total_items": 6
        }
    }
}
```

---

## 6. Coupon Application

### 6.1 Apply Coupon

```python
def apply_coupon(cart, coupon_code):
    """Apply coupon to cart"""
    coupon = get_object_or_404(Coupon, code=coupon_code, is_active=True)
    
    # Validate coupon
    errors = validate_coupon(coupon, cart.user, cart)
    if errors:
        raise ValidationError(errors)
    
    cart.coupon = coupon
    cart.save()
    recalculate_cart(cart)
    
    return cart

def remove_coupon(cart):
    """Remove coupon from cart"""
    cart.coupon = None
    cart.save()
    recalculate_cart(cart)
```

### 6.2 Coupon Validation

```python
def validate_coupon(coupon, user, cart):
    """Validate coupon against user and cart"""
    errors = []
    
    # Check dates
    now = timezone.now()
    if now < coupon.valid_from or now > coupon.valid_until:
        errors.append("Coupon has expired or is not yet valid")
    
    # Check usage limit
    if coupon.usage_limit and coupon.used_count >= coupon.usage_limit:
        errors.append("Coupon usage limit reached")
    
    # Check user usage
    user_usage = CouponUsage.objects.filter(coupon=coupon, user=user).count()
    if user_usage >= coupon.user_usage_limit:
        errors.append("You have already used this coupon")
    
    # Check minimum order
    if cart.subtotal < coupon.minimum_order:
        errors.append(f"Minimum order of {coupon.minimum_order} required")
    
    # Check store-specific coupon
    if coupon.store and coupon.store != cart.store:
        errors.append("This coupon is not valid for this store")
    
    return errors
```

### 6.3 Discount Calculation

```python
def calculate_coupon_discount(coupon, subtotal):
    """Calculate discount amount"""
    if coupon.discount_type == 'percentage':
        discount = subtotal * (coupon.discount_value / 100)
        if coupon.maximum_discount:
            discount = min(discount, coupon.maximum_discount)
        return discount
    elif coupon.discount_type == 'fixed':
        return min(coupon.discount_value, subtotal)  # Don't exceed subtotal
    return Decimal('0.00')
```

---

## 7. Cart Expiry & Cleanup

### 7.1 Expiry Policy

| Condition | Action |
|-----------|--------|
| No activity for 24 hours | Cart marked as expired, items released |
| User logs out | Cart preserved (can resume later) |
| Order completed | Cart deactivated |
| Product becomes unavailable | Item flagged in cart |

### 7.2 Cleanup Task

```python
@shared_task
def cleanup_expired_carts():
    """Deactivate carts inactive for 24+ hours"""
    from django.utils import timezone
    from datetime import timedelta
    
    expiry = timezone.now() - timedelta(hours=24)
    expired_carts = Cart.objects.filter(
        is_active=True,
        updated_at__lte=expiry
    )
    
    count = expired_carts.update(is_active=False)
    
    return f"Cleaned up {count} expired carts"

@shared_task
def cleanup_stale_cart_items():
    """Remove carts with no items older than 7 days"""
    from django.utils import timezone
    from datetime import timedelta
    
    stale = timezone.now() - timedelta(days=7)
    Cart.objects.filter(
        is_active=False,
        updated_at__lte=stale
    ).delete()
```

---

## 8. API Endpoints Reference

### 8.1 Cart Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/cart/` | Customer | Get active cart for current store |
| GET | `/api/v1/cart/all/` | Customer | Get all active carts (multi-vendor) |
| POST | `/api/v1/cart/items/` | Customer | Add item to cart |
| PATCH | `/api/v1/cart/items/{id}/` | Customer | Update item quantity |
| DELETE | `/api/v1/cart/items/{id}/` | Customer | Remove item from cart |
| DELETE | `/api/v1/cart/clear/` | Customer | Clear entire cart |
| POST | `/api/v1/cart/coupon/` | Customer | Apply coupon |
| DELETE | `/api/v1/cart/coupon/` | Customer | Remove coupon |
| POST | `/api/v1/cart/checkout/` | Customer | Proceed to checkout (validate cart) |

### 8.2 Request/Response Examples

**Add to Cart:**

```json
POST /api/v1/cart/items/
{
    "product_id": "uuid-here",
    "quantity": 2
}

Response 201:
{
    "success": true,
    "data": {
        "id": "cart-item-uuid",
        "product": {
            "id": "product-uuid",
            "name": "Fresh Tomato - 1kg",
            "main_image": "https://cdn.example.com/..."
        },
        "quantity": 2,
        "unit_price": "25.00",
        "total_price": "50.00"
    }
}
```

**Get Cart:**

```json
GET /api/v1/cart/
Response 200:
{
    "success": true,
    "data": {
        "id": "cart-uuid",
        "store": {
            "id": "store-uuid",
            "name": "Shoubra Main Store"
        },
        "items": [
            {
                "id": "item-uuid",
                "product": {
                    "id": "product-uuid",
                    "name": "Fresh Tomato - 1kg",
                    "name_ar": "طماطم طازجة - ١ كجم",
                    "main_image": "https://cdn.example.com/...",
                    "is_available": true
                },
                "quantity": 2,
                "unit_price": "25.00",
                "total_price": "50.00"
            }
        ],
        "summary": {
            "subtotal": "150.00",
            "delivery_fee": "10.00",
            "discount_amount": "0.00",
            "tax_amount": "21.00",
            "total": "181.00",
            "total_items": 6
        },
        "coupon": null
    }
}
```

**Checkout:**

```json
POST /api/v1/cart/checkout/
{
    "address_id": "address-uuid",
    "payment_method_id": "payment-uuid",
    "notes": "Leave at the door"
}

Response 200:
{
    "success": true,
    "data": {
        "valid": true,
        "items_valid": true,
        "stock_available": true,
        "price_changed": false,
        "summary": {
            "subtotal": "150.00",
            "total": "181.00"
        }
    }
}
```

---

## Related Documents

- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 7: Product Management](/docs/phase-7-product-management.md)
- [Phase 9: Orders System](/docs/phase-9-orders-system.md)
- [Phase 10: Payments](/docs/phase-10-payments.md)
