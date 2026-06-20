"""
Subscription models - Shoubra Pro
"""
from datetime import timedelta
from django.db import models
from django.conf import settings
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from core.models import TimestampModel


class SubscriptionPlan(TimestampModel):
    """Available subscription plans"""

    class PlanTier(models.TextChoices):
        MONTHLY = 'monthly', _('شهري')
        QUARTERLY = 'quarterly', _('ربع سنوي')
        YEARLY = 'yearly', _('سنوي')

    name = models.CharField(_('name'), max_length=100)
    name_ar = models.CharField(_('name (Arabic)'), max_length=100)
    tier = models.CharField(_('tier'), max_length=20, choices=PlanTier.choices)
    price = models.DecimalField(_('price'), max_digits=10, decimal_places=2)
    duration_days = models.PositiveIntegerField(_('duration (days)'))
    description = models.TextField(_('description'), blank=True)
    description_ar = models.TextField(_('description (Arabic)'), blank=True)
    is_active = models.BooleanField(_('active'), default=True)
    features = models.JSONField(_('features'), default=dict, blank=True)
    # features example: {"free_delivery": true, "priority_support": true, "discount_percentage": 10}

    class Meta:
        ordering = ['price']
        verbose_name = _('Subscription Plan')
        verbose_name_plural = _('Subscription Plans')

    def __str__(self):
        return f"{self.name} - {self.get_tier_display()}"


class UserSubscription(TimestampModel):
    """Active user subscription"""
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='subscriptions',
        verbose_name=_('user'),
    )
    plan = models.ForeignKey(
        SubscriptionPlan,
        on_delete=models.PROTECT,
        related_name='user_subscriptions',
        verbose_name=_('plan'),
    )
    start_date = models.DateTimeField(_('start date'), default=timezone.now)
    end_date = models.DateTimeField(_('end date'))
    is_active = models.BooleanField(_('active'), default=True)
    auto_renew = models.BooleanField(_('auto renew'), default=True)
    payment_transaction = models.OneToOneField(
        'payments.Transaction',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        verbose_name=_('payment transaction'),
    )

    class Meta:
        ordering = ['-created_at']
        verbose_name = _('User Subscription')
        verbose_name_plural = _('User Subscriptions')
        indexes = [
            models.Index(fields=['user', 'is_active', 'end_date']),
        ]

    def __str__(self):
        return f"{self.user.phone if hasattr(self.user, 'phone') else self.user.id} - {self.plan.name}"

    def save(self, *args, **kwargs):
        if not self.end_date:
            self.end_date = self.start_date + timedelta(days=self.plan.duration_days)
        super().save(*args, **kwargs)

    def is_valid(self):
        return self.is_active and self.end_date > timezone.now()

    def days_remaining(self):
        if not self.is_valid():
            return 0
        delta = self.end_date - timezone.now()
        return max(0, delta.days)
