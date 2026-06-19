"""
Order services - Business logic
"""
from decimal import Decimal
from django.db import transaction
from django.utils import timezone
from .models import Order, OrderItem, OrderStatusLog, generate_order_number
from core.exceptions import OrderStatusError


# Valid status transitions
VALID_TRANSITIONS = {
    Order.Status.PENDING: [Order.Status.CONFIRMED, Order.Status.CANCELLED],
    Order.Status.CONFIRMED: [Order.Status.PREPARING, Order.Status.CANCELLED],
    Order.Status.PREPARING: [Order.Status.READY, Order.Status.CANCELLED],
    Order.Status.READY: [Order.Status.ASSIGNED, Order.Status.CANCELLED],
    Order.Status.ASSIGNED: [Order.Status.PICKED_UP, Order.Status.CANCELLED],
    Order.Status.PICKED_UP: [Order.Status.IN_TRANSIT],
    Order.Status.IN_TRANSIT: [Order.Status.DELIVERED],
    Order.Status.DELIVERED: [Order.Status.RETURNED],
    Order.Status.CANCELLED: [],
    Order.Status.RETURNED: [],
}


def validate_status_transition(current_status, new_status):
    """Validate if status transition is allowed"""
    if current_status == new_status:
        return
    allowed = VALID_TRANSITIONS.get(current_status, [])
    if new_status not in allowed:
        raise OrderStatusError(
            f"Cannot change status from {current_status} to {new_status}"
        )


@transaction.atomic
def create_order(user, store, items_data, delivery_address, payment_method,
                 delivery_fee=Decimal('0'), notes='', coupon=None,
                 scheduled_time=None) -> Order:
    """Create a new order from cart items"""
    # Calculate subtotal
    subtotal = sum(
        Decimal(str(item['quantity'])) * Decimal(str(item['unit_price']))
        for item in items_data
    )

    # Calculate discount if coupon applied
    discount_amount = Decimal('0')
    if coupon:
        discount_amount = coupon.calculate_discount(subtotal, delivery_fee)
        coupon.usage_count += 1
        coupon.save(update_fields=['usage_count'])

    total = subtotal + delivery_fee - discount_amount
    if total < 0:
        total = Decimal('0')

    order = Order.objects.create(
        order_number=generate_order_number(),
        user=user,
        store=store,
        subtotal=subtotal,
        delivery_fee=delivery_fee,
        discount_amount=discount_amount,
        total=total,
        delivery_address=delivery_address,
        payment_method=payment_method,
        notes=notes,
        coupon=coupon,
        scheduled_time=scheduled_time,
    )

    # Create order items
    for item_data in items_data:
        unit_price = Decimal(str(item_data['unit_price']))
        OrderItem.objects.create(
            order=order,
            product_id=item_data['product_id'],
            quantity=item_data['quantity'],
            unit_price=unit_price,
            subtotal=Decimal(str(item_data['quantity'])) * unit_price,
        )

    # Record coupon usage
    if coupon:
        from apps.coupons.models import CouponUsage
        CouponUsage.objects.create(
            coupon=coupon,
            user=user,
            order=order,
            discount_amount=discount_amount
        )

    # Log initial status
    OrderStatusLog.objects.create(
        order=order,
        status=Order.Status.PENDING,
        changed_by=user,
        note='Order created'
    )

    return order


@transaction.atomic
def confirm_order(order: Order, changed_by=None) -> Order:
    """Confirm an order"""
    validate_status_transition(order.status, Order.Status.CONFIRMED)
    order.status = Order.Status.CONFIRMED
    order.save(update_fields=['status', 'updated_at'])
    OrderStatusLog.objects.create(
        order=order, status=Order.Status.CONFIRMED,
        changed_by=changed_by, note='Order confirmed'
    )
    return order


@transaction.atomic
def assign_driver(order: Order, driver, changed_by=None) -> Order:
    """Assign a driver to an order"""
    validate_status_transition(order.status, Order.Status.ASSIGNED)
    order.driver = driver
    order.status = Order.Status.ASSIGNED
    order.save(update_fields=['driver', 'status', 'updated_at'])
    OrderStatusLog.objects.create(
        order=order, status=Order.Status.ASSIGNED,
        changed_by=changed_by, note=f'Driver assigned: {driver}'
    )
    return order


@transaction.atomic
def update_order_status(order: Order, new_status: str, changed_by=None, note='') -> Order:
    """Update order status with validation"""
    validate_status_transition(order.status, new_status)
    order.status = new_status
    order.save(update_fields=['status', 'updated_at'])

    if new_status == Order.Status.DELIVERED:
        order.payment_status = Order.PaymentStatus.PAID
        order.save(update_fields=['payment_status', 'updated_at'])

    OrderStatusLog.objects.create(
        order=order, status=new_status,
        changed_by=changed_by, note=note
    )
    return order


@transaction.atomic
def cancel_order(order: Order, changed_by=None, reason='') -> Order:
    """Cancel an order"""
    validate_status_transition(order.status, Order.Status.CANCELLED)
    order.status = Order.Status.CANCELLED
    order.save(update_fields=['status', 'updated_at'])

    # Refund if paid
    if order.payment_status == Order.PaymentStatus.PAID:
        from apps.payments.services import refund_payment
        refund_payment(order)

    OrderStatusLog.objects.create(
        order=order, status=Order.Status.CANCELLED,
        changed_by=changed_by, note=reason or 'Order cancelled'
    )
    return order


def get_orders_for_user(user, status=None):
    """Get orders for a user"""
    queryset = Order.objects.filter(user=user, is_deleted=False).select_related(
        'store', 'delivery_address'
    ).prefetch_related('items')
    if status:
        queryset = queryset.filter(status=status)
    return queryset


def get_orders_for_store(store, status=None):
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
