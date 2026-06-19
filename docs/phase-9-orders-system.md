# Phase 9: Orders System

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 9 — Orders Management System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Order Lifecycle](#2-order-lifecycle)
3. [Order Creation from Cart](#3-order-creation-from-cart)
4. [Order Status Flow](#4-order-status-flow)
5. [Order Number Generation](#5-order-number-generation)
6. [Driver Assignment](#6-driver-assignment)
7. [Order Cancellation](#7-order-cancellation)
8. [Order Analytics](#8-order-analytics)
9. [API Endpoints Reference](#9-api-endpoints-reference)

---

## 1. Overview

The Orders system is the core transactional component. It manages the complete order lifecycle — from cart checkout through delivery confirmation — with comprehensive status tracking, driver assignment, and cancellation handling.

### Core Models

| Model | Purpose |
|-------|---------|
| `Order` | Order entity with all financial fields |
| `OrderItem` | Snapshot of each ordered product |
| `OrderStatusLog` | Audit trail for status changes |

---

## 2. Order Lifecycle

### 2.1 Status Flow

```mermaid
stateDiagram-v2
    [*] --> Pending: Order created
    Pending --> Confirmed: Store acknowledges
    Confirmed --> Preparing: Store starts picking
    Preparing --> Ready: Items packed
    Ready --> Assigned: Driver assigned
    Assigned --> Picked_Up: Driver picked up
    Picked_Up --> In_Transit: Driver en route
    In_Transit --> Delivered: Customer received
    Pending --> Cancelled: Customer cancels
    Confirmed --> Cancelled: Customer/Store cancels
    Preparing --> Cancelled: Store cancels (stock issue)
    In_Transit --> Delivered: Manual confirm
    Delivered --> [*]
    Cancelled --> [*]
```

### 2.2 Status Definitions

| Status | Code | Description |
|--------|------|-------------|
| Pending | `pending` | Order placed, waiting for store confirmation |
| Confirmed | `confirmed` | Store accepted the order |
| Preparing | `preparing` | Items being picked and packed |
| Ready | `ready` | Order packed and ready for pickup |
| Assigned | `assigned` | Driver assigned to delivery |
| Picked Up | `picked_up` | Driver collected the order |
| In Transit | `in_transit` | Driver heading to customer |
| Delivered | `delivered` | Order delivered to customer |
| Cancelled | `cancelled` | Order cancelled (refund if paid) |

### 2.3 Order Model

```python
class Order(BaseModel):
    class Status(models.TextChoices):
        PENDING = 'pending', _('Pending')
        CONFIRMED = 'confirmed', _('Confirmed')
        PREPARING = 'preparing', _('Preparing')
        READY = 'ready', _('Ready')
        ASSIGNED = 'assigned', _('Assigned')
        PICKED_UP = 'picked_up', _('Picked Up')
        IN_TRANSIT = 'in_transit', _('In Transit')
        DELIVERED = 'delivered', _('Delivered')
        CANCELLED = 'cancelled', _('Cancelled')
    
    class PaymentStatus(models.TextChoices):
        PENDING = 'pending', _('Pending')
        PAID = 'paid', _('Paid')
        FAILED = 'failed', _('Failed')
        REFUNDED = 'refunded', _('Refunded')
    
    order_number = models.CharField(max_length=20, unique=True)
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='orders')
    store = models.ForeignKey('stores.Store', on_delete=models.CASCADE, related_name='orders')
    driver = models.ForeignKey('drivers.Driver', on_delete=models.SET_NULL, null=True, blank=True, related_name='orders')
    address = models.ForeignKey('addresses.Address', on_delete=models.SET_NULL, null=True, related_name='orders')
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    
    subtotal = models.DecimalField(max_digits=12, decimal_places=2)
    delivery_fee = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    discount_amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    tax_amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    total_amount = models.DecimalField(max_digits=12, decimal_places=2)
    
    payment_method = models.ForeignKey('payments.PaymentMethod', on_delete=models.SET_NULL, null=True)
    payment_status = models.CharField(max_length=20, choices=PaymentStatus.choices, default=PaymentStatus.PENDING)
    coupon = models.ForeignKey('coupons.Coupon', on_delete=models.SET_NULL, null=True, blank=True)
    
    notes = models.TextField(blank=True)
    admin_notes = models.TextField(blank=True)
    cancellation_reason = models.TextField(blank=True)
    scheduled_at = models.DateTimeField(null=True, blank=True)
    delivered_at = models.DateTimeField(null=True, blank=True)
    estimated_delivery_time = models.IntegerField(null=True, blank=True)  # minutes
```

---

## 3. Order Creation from Cart

### 3.1 Checkout Service

```python
@transaction.atomic
def create_order_from_cart(user, cart_id, address_id, payment_method_id, notes=""):
    """Convert cart to order with full inventory locking"""
    cart = get_object_or_404(Cart, id=cart_id, user=user, is_active=True)
    address = get_object_or_404(Address, id=address_id, user=user)
    payment_method = get_object_or_404(PaymentMethod, id=payment_method_id, is_active=True)
    
    # Validate cart
    if not cart.items.exists():
        raise ValidationError("Cart is empty")
    
    if not cart.store.is_active or not cart.store.is_open:
        raise ValidationError("Store is currently closed")
    
    # Validate and lock inventory
    stock_issues = []
    for item in cart.items.select_related('product__inventory'):
        stock = item.product.inventory
        if stock.available_quantity < item.quantity:
            stock_issues.append(f"{item.product.name}: only {stock.available_quantity} available")
    
    if stock_issues:
        raise ValidationError({"stock_issues": stock_issues})
    
    # Calculate totals
    totals = recalculate_cart(cart)
    
    # Create order
    order = Order.objects.create(
        order_number=generate_order_number(),
        user=user,
        store=cart.store,
        address=address,
        subtotal=totals['subtotal'],
        delivery_fee=totals['delivery_fee'],
        discount_amount=totals['discount_amount'],
        tax_amount=totals['tax_amount'],
        total_amount=totals['total'],
        payment_method=payment_method,
        notes=notes,
        estimated_delivery_time=30  # Default 30 min estimate
    )
    
    # Create order items (with snapshots)
    for cart_item in cart.items.select_related('product'):
        OrderItem.objects.create(
            order=order,
            product=cart_item.product,
            product_name=cart_item.product.name,
            product_name_ar=cart_item.product.name_ar,
            product_image=cart_item.product.main_image.url if cart_item.product.main_image else '',
            quantity=cart_item.quantity,
            unit_price=cart_item.unit_price,
            total_price=cart_item.total_price
        )
    
    # Reserve inventory
    for cart_item in cart.items.all():
        adjust_stock(
            cart_item.product,
            cart_item.quantity,
            'order_reservation',
            reference={'type': 'order', 'id': str(order.id)}
        )
    
    # Record coupon usage
    if cart.coupon:
        CouponUsage.objects.create(
            coupon=cart.coupon,
            user=user,
            order=order,
            discount_amount=totals['discount_amount']
        )
        cart.coupon.used_count += 1
        cart.coupon.save()
    
    # Mark cart as inactive
    cart.is_active = False
    cart.save()
    
    # Log status change
    OrderStatusLog.objects.create(
        order=order,
        to_status='pending',
        changed_by=user
    )
    
    # Send notifications
    notify_new_order(order)
    
    # Trigger async tasks
    update_product_order_count.delay(order.id)
    
    return order
```

### 3.2 Order Item Snapshots

```python
class OrderItem(BaseModel):
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name='items')
    product = models.ForeignKey('products.Product', on_delete=models.SET_NULL, null=True)
    
    # Snapshots (product name/price may change)
    product_name = models.CharField(max_length=200)
    product_name_ar = models.CharField(max_length=200, blank=True)
    product_image = models.URLField(blank=True)
    
    quantity = models.DecimalField(max_digits=12, decimal_places=3)
    unit_price = models.DecimalField(max_digits=10, decimal_places=2)
    total_price = models.DecimalField(max_digits=12, decimal_places=2)
```

---

## 4. Order Status Flow

### 4.1 Status Transition Service

```python
VALID_TRANSITIONS = {
    'pending': ['confirmed', 'cancelled'],
    'confirmed': ['preparing', 'cancelled'],
    'preparing': ['ready', 'cancelled'],
    'ready': ['assigned'],
    'assigned': ['picked_up'],
    'picked_up': ['in_transit'],
    'in_transit': ['delivered'],
    'delivered': [],      # Terminal state
    'cancelled': [],      # Terminal state
}

@transaction.atomic
def update_order_status(order, new_status, user, notes=""):
    """Update order status with validation and side effects"""
    if new_status not in VALID_TRANSITIONS.get(order.status, []):
        raise ValidationError(
            f"Cannot transition from {order.status} to {new_status}"
        )
    
    old_status = order.status
    order.status = new_status
    
    # Side effects per status
    if new_status == 'confirmed':
        notify_order_confirmed(order)
    
    elif new_status == 'preparing':
        notify_preparing(order)
    
    elif new_status == 'ready':
        order.estimated_delivery_time = 15  # ~15 min from ready
        find_and_assign_driver.delay(order.id)
    
    elif new_status == 'delivered':
        order.delivered_at = timezone.now()
        order.payment_status = 'paid'
        complete_driver_earnings(order)
        notify_delivered(order)
    
    order.save()
    
    # Log
    OrderStatusLog.objects.create(
        order=order,
        from_status=old_status,
        to_status=new_status,
        changed_by=user,
        notes=notes
    )
    
    return order
```

### 4.2 Status Log Model

```python
class OrderStatusLog(BaseModel):
    order = models.ForeignKey(Order, on_delete=models.CASCADE, related_name='status_logs')
    from_status = models.CharField(max_length=20, null=True, blank=True)
    to_status = models.CharField(max_length=20)
    changed_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True)
    notes = models.TextField(blank=True)
    
    class Meta:
        ordering = ['created_at']
```

---

## 5. Order Number Generation

### 5.1 Format

Orders use human-readable numbers with the format:

```
SE-YYYYMMDD-XXXXX
```

Where:
- `SE`: Shoubra Express prefix
- `YYYYMMDD`: Date of order
- `XXXXX`: Sequential 5-digit zero-padded number (resets daily)

### 5.2 Generator

```python
from django.utils import timezone
from django.db import transaction

def generate_order_number():
    """Generate unique order number: SE-YYYYMMDD-XXXXX"""
    today = timezone.now().strftime('%Y%m%d')
    
    # Atomic sequence to prevent duplicates
    with transaction.atomic():
        # Get today's count
        today_count = Order.objects.filter(
            order_number__startswith=f"SE-{today}"
        ).count()
        
        seq = today_count + 1
        return f"SE-{today}-{seq:05d}"
```

---

## 6. Driver Assignment

### 6.1 Assignment Logic

```python
def find_best_driver(store_id, customer_lat, customer_lng):
    """Find the best available driver for an order"""
    from django.contrib.gis.db.models.functions import Distance
    from django.contrib.gis.geos import Point
    
    customer_point = Point(float(customer_lng), float(customer_lat), srid=4326)
    
    available_drivers = Driver.objects.filter(
        store_id=store_id,
        is_online=True,
        is_available=True,
        current_latitude__isnull=False,
        current_longitude__isnull=False,
    ).annotate(
        distance=Distance(
            'location',
            customer_point
        )
    ).order_by('distance', '?')[:5]  # Top 5 closest, then random
    
    return available_drivers.first()
```

### 4.4 Assignment Flow

1. Order reaches **Ready** status → triggers `find_and_assign_driver.delay()`
2. System finds closest available online driver
3. Push notification sent to driver with order details
4. Driver has **60 seconds** to accept/reject
5. If rejected, next closest driver is notified
6. If no drivers available, order stays in **Ready** status with periodic retry

### 6.3 Driver Acceptance

```python
@transaction.atomic
def assign_driver(order_id, driver_id):
    """Assign driver to order"""
    order = get_object_or_404(Order, id=order_id, status='ready')
    driver = get_object_or_404(Driver, id=driver_id, is_online=True, is_available=True)
    
    order.driver = driver
    order.status = 'assigned'
    order.save()
    
    # Update driver availability
    driver.is_available = False
    driver.save()
    
    # Notify customer
    notify_driver_assigned(order, driver)
    
    return order
```

---

## 7. Order Cancellation

### 7.1 Cancellation Timeline

| Order Status | Who Can Cancel | Refund Eligibility |
|-------------|----------------|-------------------|
| Pending | Customer, Store | Full refund |
| Confirmed | Customer, Store | Full refund |
| Preparing | Customer, Store | Full refund |
| Ready | Store, Admin | Partial refund |
| Assigned | Store, Admin | Partial refund |
| In Transit | Admin only | Partial refund |
| Delivered | Admin only | No refund (return process) |

### 7.2 Cancellation Service

```python
@transaction.atomic
def cancel_order(order, cancelled_by, reason=""):
    """Cancel order with inventory release and refund"""
    if order.status in ('delivered', 'cancelled'):
        raise ValidationError("Order cannot be cancelled")
    
    old_status = order.status
    order.status = 'cancelled'
    order.cancellation_reason = reason
    order.save()
    
    # Release reserved inventory
    for item in order.items.all():
        if item.product:
            adjust_stock(
                item.product,
                item.quantity,
                'return',
                notes=f"Order {order.order_number} cancelled",
                reference={'type': 'order', 'id': str(order.id)}
            )
    
    # Process refund if paid
    if order.payment_status == 'paid':
        process_refund.delay(order.id)
    
    # Update driver availability
    if order.driver:
        order.driver.is_available = True
        order.driver.save()
    
    # Log
    OrderStatusLog.objects.create(
        order=order,
        from_status=old_status,
        to_status='cancelled',
        changed_by=cancelled_by,
        notes=reason
    )
    
    # Notify
    notify_order_cancelled(order)
    
    return order
```

---

## 8. Order Analytics

### 8.1 Key Metrics

```python
def get_order_stats(store_id=None, days=30):
    """Get order statistics for dashboard"""
    since = timezone.now() - timedelta(days=days)
    orders = Order.objects.filter(created_at__gte=since)
    
    if store_id:
        orders = orders.filter(store_id=store_id)
    
    return {
        'total_orders': orders.count(),
        'total_revenue': orders.filter(status='delivered').aggregate(
            total=Sum('total_amount')
        )['total'] or 0,
        'average_order_value': orders.filter(status='delivered').aggregate(
            avg=Avg('total_amount')
        )['avg'] or 0,
        'orders_by_status': orders.values('status').annotate(
            count=Count('id')
        ),
        'orders_by_hour': orders.annotate(
            hour=ExtractHour('created_at')
        ).values('hour').annotate(count=Count('id')).order_by('hour'),
        'cancellation_rate': (
            orders.filter(status='cancelled').count() / orders.count() * 100
        ) if orders.exists() else 0,
    }
```

---

## 9. API Endpoints Reference

### 9.1 Order Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/v1/orders/` | Customer | Create order from cart |
| GET | `/api/v1/orders/` | Customer | List my orders |
| GET | `/api/v1/orders/{id}/` | Customer/Store/Driver | Order detail |
| POST | `/api/v1/orders/{id}/cancel/` | Customer/Store | Cancel order |
| POST | `/api/v1/orders/{id}/status/` | Store/Driver | Update order status |
| GET | `/api/v1/orders/{id}/track/` | Customer | Real-time tracking |
| GET | `/api/v1/orders/store/` | Store | Store order list |
| GET | `/api/v1/orders/driver/` | Driver | Driver order list |

### 9.2 Store Order Management

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/orders/store/` | Store | List store orders (filtered) |
| POST | `/api/v1/orders/store/{id}/confirm/` | Store | Confirm order |
| POST | `/api/v1/orders/store/{id}/start-preparing/` | Store | Start preparing |
| POST | `/api/v1/orders/store/{id}/mark-ready/` | Store | Mark as ready |
| POST | `/api/v1/orders/store/{id}/cancel/` | Store | Cancel order |

### 9.3 Driver Order Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/orders/driver/available/` | Driver | Available pickups |
| POST | `/api/v1/orders/driver/{id}/accept/` | Driver | Accept order |
| POST | `/api/v1/orders/driver/{id}/pickup/` | Driver | Mark picked up |
| POST | `/api/v1/orders/driver/{id}/deliver/` | Driver | Mark delivered |

### 9.4 Response Examples

**Order List:**

```json
GET /api/v1/orders/
{
    "success": true,
    "data": [
        {
            "id": "order-uuid",
            "order_number": "SE-20260619-00001",
            "status": "in_transit",
            "total_amount": "181.00",
            "created_at": "2026-06-19T18:30:00+02:00",
            "items_count": 6,
            "store": {
                "id": "store-uuid",
                "name": "Shoubra Main Store"
            },
            "driver": {
                "id": "driver-uuid",
                "name": "Mohamed Ali"
            }
        }
    ],
    "meta": {
        "page": 1,
        "page_size": 20,
        "total": 45
    }
}
```

**Order Tracking:**

```json
GET /api/v1/orders/{id}/track/
{
    "success": true,
    "data": {
        "order_number": "SE-20260619-00001",
        "status": "in_transit",
        "estimated_delivery_time": 12,
        "driver_location": {
            "latitude": 30.1250,
            "longitude": 31.2600
        },
        "status_log": [
            {
                "status": "pending",
                "timestamp": "2026-06-19T18:30:00+02:00"
            },
            {
                "status": "confirmed",
                "timestamp": "2026-06-19T18:32:00+02:00"
            },
            {
                "status": "in_transit",
                "timestamp": "2026-06-19T18:55:00+02:00"
            }
        ]
    }
}
```

---

## Related Documents

- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 8: Cart System](/docs/phase-8-cart-system.md)
- [Phase 10: Payments](/docs/phase-10-payments.md)
- [Phase 11: Driver System](/docs/phase-11-driver-system.md)
