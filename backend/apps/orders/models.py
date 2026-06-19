"""
Order models
"""
import random
import string
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel, TimestampModel


def generate_order_number():
    """Generate unique order number: ORD-YYYY-XXXXX"""
    year = '2024'
    random_part = ''.join(random.choices(string.digits, k=5))
    return f"ORD-{year}-{random_part}"


class Order(BaseModel):
    """Order model"""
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
        RETURNED = 'returned', _('Returned')

    class PaymentStatus(models.TextChoices):
        PENDING = 'pending', _('Pending')
        PAID = 'paid', _('Paid')
        FAILED = 'failed', _('Failed')
        REFUNDED = 'refunded', _('Refunded')

    order_number = models.CharField(
        _('order number'), max_length=20, unique=True,
        default=generate_order_number, editable=False
    )
    user = models.ForeignKey(
        'accounts.User', on_delete=models.CASCADE,
        related_name='orders', verbose_name=_('user')
    )
    store = models.ForeignKey(
        'stores.Store', on_delete=models.CASCADE,
        related_name='orders', verbose_name=_('store')
    )
    driver = models.ForeignKey(
        'drivers.Driver', on_delete=models.SET_NULL,
        null=True, blank=True, related_name='orders',
        verbose_name=_('driver')
    )
    status = models.CharField(
        _('status'), max_length=20,
        choices=Status.choices, default=Status.PENDING
    )
    subtotal = models.DecimalField(_('subtotal'), max_digits=10, decimal_places=2)
    delivery_fee = models.DecimalField(_('delivery fee'), max_digits=10, decimal_places=2, default=0)
    discount_amount = models.DecimalField(_('discount'), max_digits=10, decimal_places=2, default=0)
    total = models.DecimalField(_('total'), max_digits=10, decimal_places=2)

    payment_method = models.ForeignKey(
        'payments.PaymentMethod', on_delete=models.SET_NULL,
        null=True, blank=True, related_name='orders',
        verbose_name=_('payment method')
    )
    payment_status = models.CharField(
        _('payment status'), max_length=20,
        choices=PaymentStatus.choices, default=PaymentStatus.PENDING
    )

    delivery_address = models.ForeignKey(
        'addresses.Address', on_delete=models.SET_NULL,
        null=True, blank=True, related_name='orders',
        verbose_name=_('delivery address')
    )
    notes = models.TextField(_('notes'), blank=True)

    coupon = models.ForeignKey(
        'coupons.Coupon', on_delete=models.SET_NULL,
        null=True, blank=True, related_name='orders',
        verbose_name=_('coupon')
    )
    scheduled_time = models.DateTimeField(_('scheduled delivery time'), null=True, blank=True)
    is_rated = models.BooleanField(_('rated'), default=False)

    class Meta:
        verbose_name = _('order')
        verbose_name_plural = _('orders')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['order_number']),
            models.Index(fields=['user', 'status']),
            models.Index(fields=['store', 'status']),
            models.Index(fields=['driver', 'status']),
            models.Index(fields=['status']),
        ]

    def __str__(self):
        return f"Order {self.order_number}"

    def calculate_totals(self):
        """Recalculate order totals"""
        self.subtotal = sum(item.subtotal for item in self.items.filter(is_deleted=False))
        self.total = self.subtotal + self.delivery_fee - self.discount_amount
        if self.total < 0:
            self.total = 0
        self.save(update_fields=['subtotal', 'total', 'updated_at'])


class OrderItem(BaseModel):
    """Item in an order"""
    order = models.ForeignKey(
        Order, on_delete=models.CASCADE,
        related_name='items', verbose_name=_('order')
    )
    product = models.ForeignKey(
        'products.Product', on_delete=models.SET_NULL,
        null=True, blank=True, related_name='order_items',
        verbose_name=_('product')
    )
    quantity = models.PositiveIntegerField(_('quantity'))
    unit_price = models.DecimalField(_('unit price'), max_digits=10, decimal_places=2)
    subtotal = models.DecimalField(_('subtotal'), max_digits=10, decimal_places=2)

    class Meta:
        verbose_name = _('order item')
        verbose_name_plural = _('order items')

    def __str__(self):
        return f"{self.product.name if self.product else 'Deleted Product'} x {self.quantity}"

    def save(self, *args, **kwargs):
        self.subtotal = self.unit_price * self.quantity
        super().save(*args, **kwargs)


class OrderStatusLog(TimestampModel):
    """Log of order status changes"""
    class Meta:
        verbose_name = _('order status log')
        verbose_name_plural = _('order status logs')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['order', 'created_at']),
        ]

    order = models.ForeignKey(
        Order, on_delete=models.CASCADE,
        related_name='status_logs', verbose_name=_('order')
    )
    status = models.CharField(_('status'), max_length=20, choices=Order.Status.choices)
    changed_by = models.ForeignKey(
        'accounts.User', on_delete=models.SET_NULL,
        null=True, blank=True, related_name='order_status_changes',
        verbose_name=_('changed by')
    )
    note = models.TextField(_('note'), blank=True)

    def __str__(self):
        return f"{self.order.order_number} -> {self.status} at {self.created_at}"
