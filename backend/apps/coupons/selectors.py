"""
Coupon selectors
"""
from django.utils import timezone
from .models import Coupon

def get_active_coupons():
    now = timezone.now()
    return Coupon.objects.filter(is_active=True, is_deleted=False, valid_from__lte=now, valid_until__gte=now)

def get_coupon_by_code(code):
    return Coupon.objects.get(code=code, is_deleted=False)

def get_user_coupons(user):
    from .models import CouponUsage
    return CouponUsage.objects.filter(user=user).select_related("coupon")
