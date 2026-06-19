"""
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
