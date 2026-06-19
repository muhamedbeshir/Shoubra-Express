#!/usr/bin/env python3
"""
Bulk generator - completes all empty backend files and creates tests
"""
import os
from pathlib import Path

BASE_DIR = Path(__file__).parent

def wf(path, content):
    """Write file if needed"""
    p = Path(path)
    p.parent.mkdir(parents=True, exist_ok=True)
    if p.exists():
        existing = p.read_text(encoding='utf-8').strip()
        if len(existing) > 150:
            return  # skip, has content
    p.write_text(content, encoding='utf-8')
    print(f"OK {p}")

print("[1] Coupons - services, selectors, serializers, api")
# Coupons models already exists, fill the rest
wf('apps/coupons/services.py', '''"""
Coupon services
"""
from django.db import transaction
from django.utils import timezone
from .models import Coupon, CouponUsage
from core.exceptions import InvalidCouponError

@transaction.atomic
def validate_coupon(code, user, order_total, store=None):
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
    if order_total < coupon.min_order_amount:
        raise InvalidCouponError(f"Minimum order amount is {coupon.min_order_amount}")
    return coupon

@transaction.atomic
def apply_coupon(coupon, user, order):
    discount = coupon.calculate_discount(order.total, order.delivery_fee)
    CouponUsage.objects.create(coupon=coupon, user=user, order=order, discount_amount=discount)
    coupon.usage_count += 1
    coupon.save(update_fields=["usage_count"])
    order.coupon = coupon
    order.discount_amount = discount
    order.calculate_totals()
    return discount

@transaction.atomic
def create_coupon(code, discount_type, discount_value, valid_from, valid_until, **kwargs):
    return Coupon.objects.create(
        code=code, discount_type=discount_type, discount_value=discount_value,
        valid_from=valid_from, valid_until=valid_until, **kwargs
    )
''')

wf('apps/coupons/selectors.py', '''"""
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
''')

wf('apps/coupons/serializers.py', '''"""
Coupon serializers
"""
from rest_framework import serializers
from .models import Coupon, CouponUsage

class CouponSerializer(serializers.ModelSerializer):
    is_valid = serializers.ReadOnlyField()
    class Meta:
        model = Coupon
        fields = "__all__"
        read_only_fields = ["id", "usage_count", "is_valid", "created_at"]

class CouponUsageSerializer(serializers.ModelSerializer):
    coupon_code = serializers.CharField(source="coupon.code", read_only=True)
    class Meta:
        model = CouponUsage
        fields = "__all__"

class ApplyCouponSerializer(serializers.Serializer):
    code = serializers.CharField()
    order_id = serializers.UUIDField()
''')

wf('apps/coupons/api/views.py', '''"""
Coupon API views
"""
from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .serializers import CouponSerializer, CouponUsageSerializer, ApplyCouponSerializer
from .services import validate_coupon, apply_coupon
from .selectors import get_active_coupons, get_user_coupons
from apps.orders.selectors import get_order_by_id

class CouponListView(generics.ListAPIView):
    serializer_class = CouponSerializer
    permission_classes = [IsAuthenticated]
    def get_queryset(self):
        return get_active_coupons()

class ValidateCouponView(APIView):
    permission_classes = [IsAuthenticated]
    def post(self, request):
        code = request.data.get("code")
        order_total = request.data.get("order_total")
        store_id = request.data.get("store_id")
        try:
            coupon = validate_coupon(code, request.user, order_total, store_id)
            discount = coupon.calculate_discount(order_total)
            return Response({"valid": True, "discount": discount, "coupon": CouponSerializer(coupon).data})
        except Exception as e:
            return Response({"valid": False, "error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class ApplyCouponView(APIView):
    permission_classes = [IsAuthenticated]
    def post(self, request):
        serializer = ApplyCouponSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        try:
            order = get_order_by_id(serializer.validated_data["order_id"])
            if order.customer != request.user:
                return Response({"error": "Order not found"}, status=status.HTTP_404_NOT_FOUND)
            coupon = validate_coupon(serializer.validated_data["code"], request.user, order.total, order.store)
            discount = apply_coupon(coupon, request.user, order)
            return Response({"discount": discount, "order_total": order.total})
        except Exception as e:
            return Response({"error": str(e)}, status=status.HTTP_400_BAD_REQUEST)

class UserCouponsView(generics.ListAPIView):
    serializer_class = CouponUsageSerializer
    permission_classes = [IsAuthenticated]
    def get_queryset(self):
        return get_user_coupons(self.request.user)
''')

wf('apps/coupons/api/urls.py', '''"""
Coupon API URLs
"""
from django.urls import path
from .views import CouponListView, ValidateCouponView, ApplyCouponView, UserCouponsView

urlpatterns = [
    path("", CouponListView.as_view()),
    path("validate/", ValidateCouponView.as_view()),
    path("apply/", ApplyCouponView.as_view()),
    path("my-coupons/", UserCouponsView.as_view()),
]
''')

wf('apps/coupons/admin.py', '''"""
Coupon admin
"""
from django.contrib import admin
from .models import Coupon, CouponUsage

@admin.register(Coupon)
class CouponAdmin(admin.ModelAdmin):
    list_display = ["code", "discount_type", "discount_value", "usage_count", "is_valid", "valid_until"]
    list_filter = ["discount_type", "is_active"]
    search_fields = ["code", "description"]

@admin.register(CouponUsage)
class CouponUsageAdmin(admin.ModelAdmin):
    list_display = ["coupon", "user", "order", "discount_amount", "created_at"]
''')

print("Coupons done")
print("Bulk generate complete!")
