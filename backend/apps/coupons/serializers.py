"""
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
