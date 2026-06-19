"""
Coupon models - Discount codes and promotions
"""
from django.db import models
from django.utils import timezone
from core.models import BaseModel


class Coupon(BaseModel):
    class DiscountType(models.TextChoices):
        PERCENTAGE = "percentage", "Percentage"
        FIXED = "fixed", "Fixed Amount"
        FREE_DELIVERY = "free_delivery", "Free Delivery"

    code = models.CharField(max_length=50, unique=True)
    description = models.TextField(blank=True)
    discount_type = models.CharField(max_length=20, choices=DiscountType.choices)
    discount_value = models.DecimalField(max_digits=10, decimal_places=2)
    min_order_amount = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    max_discount = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    usage_limit = models.IntegerField(default=0)
    per_user_limit = models.IntegerField(default=1)
    usage_count = models.IntegerField(default=0)
    valid_from = models.DateTimeField()
    valid_until = models.DateTimeField()
    is_active = models.BooleanField(default=True)
    applies_to_all_stores = models.BooleanField(default=True)
    stores = models.ManyToManyField("stores.Store", blank=True, related_name="coupons")

    class Meta:
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["code"]),
            models.Index(fields=["is_active", "valid_from", "valid_until"]),
        ]

    def __str__(self):
        return f"{self.code} - {self.discount_type}: {self.discount_value}"

    @property
    def is_valid(self):
        now = timezone.now()
        return (
            self.is_active and
            self.valid_from <= now <= self.valid_until and
            (self.usage_limit == 0 or self.usage_count < self.usage_limit)
        )

    def calculate_discount(self, order_total, delivery_fee=0):
        if not self.is_valid:
            return 0
        if order_total < self.min_order_amount:
            return 0

        if self.discount_type == self.DiscountType.PERCENTAGE:
            discount = order_total * self.discount_value / 100
            if self.max_discount:
                discount = min(discount, self.max_discount)
            return discount
        elif self.discount_type == self.DiscountType.FIXED:
            return min(self.discount_value, order_total)
        elif self.discount_type == self.DiscountType.FREE_DELIVERY:
            return delivery_fee
        return 0


class CouponUsage(BaseModel):
    coupon = models.ForeignKey(Coupon, on_delete=models.CASCADE, related_name="usages")
    user = models.ForeignKey("accounts.User", on_delete=models.CASCADE, related_name="coupon_usages")
    order = models.ForeignKey("orders.Order", on_delete=models.CASCADE, related_name="coupon_usages")
    discount_amount = models.DecimalField(max_digits=10, decimal_places=2)

    class Meta:
        unique_together = [["coupon", "user", "order"]]
        ordering = ["-created_at"]
