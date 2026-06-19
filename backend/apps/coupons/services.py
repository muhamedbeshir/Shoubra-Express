"""
Coupon services - Business logic
"""
from decimal import Decimal
from django.db import transaction
from django.utils import timezone
from .models import Coupon, CouponUsage
from core.exceptions import InvalidCouponError


@transaction.atomic
def create_coupon(code, discount_type, discount_value, **kwargs):
    """Create a new coupon"""
    return Coupon.objects.create(
        code=code,
        discount_type=discount_type,
        discount_value=discount_value,
        **kwargs
    )


@transaction.atomic
def validate_and_apply_coupon(coupon_code, user, order_total, order=None):
    """
    Validate and apply coupon to order

    Args:
        coupon_code: Coupon code
        user: User applying the coupon
        order_total: Order total before discount
        order: Optional order to apply coupon to

    Returns:
        tuple: (coupon, discount_amount)
    """
    try:
        coupon = Coupon.objects.get(code=coupon_code, is_deleted=False)
    except Coupon.DoesNotExist:
        raise InvalidCouponError("Coupon not found")

    # Check if coupon is valid
    now = timezone.now()
    if not coupon.is_active:
        raise InvalidCouponError("Coupon is not active")

    if coupon.valid_from and coupon.valid_from > now:
        raise InvalidCouponError("Coupon is not yet valid")

    if coupon.valid_until and coupon.valid_until < now:
        raise InvalidCouponError("Coupon has expired")

    # Check usage limits
    if coupon.usage_limit > 0 and coupon.usage_count >= coupon.usage_limit:
        raise InvalidCouponError("Coupon usage limit reached")

    # Check per-user limit
    if coupon.per_user_limit > 0:
        user_usage = CouponUsage.objects.filter(coupon=coupon, user=user).count()
        if user_usage >= coupon.per_user_limit:
            raise InvalidCouponError("You have already used this coupon maximum number of times")

    # Check minimum order amount
    order_total = Decimal(str(order_total))
    if order_total < coupon.min_order_amount:
        raise InvalidCouponError(f"Minimum order amount is {coupon.min_order_amount} EGP")

    # Calculate discount
    discount = Decimal('0')
    if coupon.discount_type == 'percentage':
        discount = (order_total * coupon.discount_value / Decimal('100'))
        if coupon.max_discount and discount > coupon.max_discount:
            discount = coupon.max_discount
    elif coupon.discount_type == 'fixed':
        discount = coupon.discount_value
        if discount > order_total:
            discount = order_total

    # Record usage if order is provided
    if order:
        CouponUsage.objects.create(
            coupon=coupon,
            user=user,
            order=order,
            discount_amount=discount
        )

        coupon.usage_count += 1
        coupon.save(update_fields=['usage_count', 'updated_at'])

    return coupon, discount


@transaction.atomic
def validate_coupon(code, user, order_total, store=None):
    """Validate coupon and return coupon object (used by api views)"""
    try:
        coupon = Coupon.objects.get(code=code, is_deleted=False)
    except Coupon.DoesNotExist:
        raise InvalidCouponError("Coupon not found")

    if not coupon.is_valid:
        raise InvalidCouponError("Coupon is expired or no longer valid")

    if not coupon.applies_to_all_stores and store and store not in coupon.stores.all():
        raise InvalidCouponError("Coupon not valid for this store")

    user_usage = CouponUsage.objects.filter(coupon=coupon, user=user).count()
    if user_usage >= coupon.per_user_limit:
        raise InvalidCouponError("You have already used this coupon maximum number of times")

    order_total = Decimal(str(order_total))
    if order_total < coupon.min_order_amount:
        raise InvalidCouponError(f"Minimum order amount is {coupon.min_order_amount}")

    return coupon


@transaction.atomic
def apply_coupon(coupon, user, order):
    """Apply a validated coupon to an order"""
    discount = coupon.calculate_discount(order.total, order.delivery_fee)

    CouponUsage.objects.create(
        coupon=coupon,
        user=user,
        order=order,
        discount_amount=discount
    )

    coupon.usage_count += 1
    coupon.save(update_fields=["usage_count"])

    order.coupon = coupon
    order.discount_amount = discount
    order.calculate_totals()

    return discount


@transaction.atomic
def void_coupon_usage(usage_id):
    """Void a coupon usage (for cancelled orders)"""
    try:
        usage = CouponUsage.objects.get(id=usage_id)
        usage.delete()

        usage.coupon.usage_count -= 1
        usage.coupon.save(update_fields=['usage_count', 'updated_at'])

        return True
    except CouponUsage.DoesNotExist:
        return False


def get_user_coupon_usage(user):
    """Get coupon usage history for user"""
    return CouponUsage.objects.filter(user=user).select_related('coupon', 'order')


def get_coupon_statistics(coupon_id=None, start_date=None, end_date=None):
    """Get coupon usage statistics"""
    queryset = CouponUsage.objects.all()

    if coupon_id:
        queryset = queryset.filter(coupon_id=coupon_id)

    if start_date:
        queryset = queryset.filter(created_at__gte=start_date)

    if end_date:
        queryset = queryset.filter(created_at__lte=end_date)

    return {
        'total_uses': queryset.count(),
        'total_discount': sum(usage.discount_amount for usage in queryset),
        'unique_users': queryset.values('user').distinct().count(),
    }
