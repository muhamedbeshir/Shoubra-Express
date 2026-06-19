"""
Coupon API views
"""
from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from decimal import Decimal
from ..serializers import CouponSerializer, CouponUsageSerializer, ApplyCouponSerializer
from ..services import validate_coupon, apply_coupon
from ..selectors import get_active_coupons, get_user_coupons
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
        store_id = request.data.get("store_id")
        try:
            order_total = Decimal(str(request.data.get("order_total", "0")))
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
