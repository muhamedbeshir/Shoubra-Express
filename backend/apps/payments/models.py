"""
Payment models
"""
from django.db import models
from django.conf import settings
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel

class Wallet(BaseModel):
    user = models.OneToOneField("accounts.User", on_delete=models.CASCADE, related_name="wallet")
    balance = models.DecimalField(_("balance"), max_digits=12, decimal_places=2, default=0)
    
    class Meta:
        verbose_name = _("wallet")
        verbose_name_plural = _("wallets")
        indexes = [models.Index(fields=["user"])]
    
    def __str__(self):
        return f"Wallet: {self.user.email} - {self.balance}"

class Transaction(BaseModel):
    class TransactionType(models.TextChoices):
        DEPOSIT = "deposit", _("Deposit")
        WITHDRAWAL = "withdrawal", _("Withdrawal")
        PAYMENT = "payment", _("Payment")
        REFUND = "refund", _("Refund")
        TRANSFER = "transfer", _("Transfer")
        COMMISSION = "commission", _("Commission")
    
    class Status(models.TextChoices):
        PENDING = "pending", _("Pending")
        COMPLETED = "completed", _("Completed")
        FAILED = "failed", _("Failed")
        CANCELLED = "cancelled", _("Cancelled")
    
    wallet = models.ForeignKey(Wallet, on_delete=models.CASCADE, related_name="transactions")
    transaction_type = models.CharField(_("transaction type"), max_length=20, choices=TransactionType.choices)
    amount = models.DecimalField(_("amount"), max_digits=12, decimal_places=2)
    status = models.CharField(_("status"), max_length=20, choices=Status.choices, default=Status.PENDING)
    description = models.TextField(_("description"), blank=True)
    reference = models.CharField(_("reference"), max_length=100, blank=True)
    order = models.ForeignKey("orders.Order", on_delete=models.SET_NULL, null=True, blank=True, related_name="transactions")
    completed_at = models.DateTimeField(_("completed at"), null=True, blank=True)
    
    class Meta:
        verbose_name = _("transaction")
        verbose_name_plural = _("transactions")
        ordering = ["-created_at"]
        indexes = [
            models.Index(fields=["wallet", "status"]),
            models.Index(fields=["transaction_type"]),
            models.Index(fields=["created_at"]),
        ]
    
    def __str__(self):
        return f"{self.transaction_type} - {self.amount} - {self.status}"

class PaymentMethod(BaseModel):
    class MethodType(models.TextChoices):
        COD = "cod", _("Cash on Delivery")
        VODAFONE_CASH = "vodafone_cash", _("Vodafone Cash")
        INSTAPAY = "instapay", _("InstaPay")
        WALLET = "wallet", _("Wallet")
    
    name = models.CharField(_("name"), max_length=50)
    method_type = models.CharField(_("method type"), max_length=30, choices=MethodType.choices)
    is_active = models.BooleanField(_("active"), default=True)
    display_order = models.IntegerField(_("display order"), default=0)
    config = models.JSONField(_("configuration"), default=dict, blank=True)
    
    class Meta:
        verbose_name = _("payment method")
        verbose_name_plural = _("payment methods")
        ordering = ["display_order", "name"]
    
    def __str__(self):
        return self.name


class LoyaltyPoints(models.Model):
    """User loyalty points"""
    class Tier(models.TextChoices):
        BRONZE = 'bronze', _('برونزي')
        SILVER = 'silver', _('فضي')
        GOLD = 'gold', _('ذهبي')
        PLATINUM = 'platinum', _('بلاتيني')

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='loyalty',
        verbose_name=_('user'),
    )
    points = models.PositiveIntegerField(_('points'), default=0)
    lifetime_points = models.PositiveIntegerField(_('lifetime points'), default=0)
    tier = models.CharField(
        _('tier'), max_length=20, choices=Tier.choices, default=Tier.BRONZE
    )
    updated_at = models.DateTimeField(_('updated at'), auto_now=True)

    class Meta:
        verbose_name = _('Loyalty Points')
        verbose_name_plural = _('Loyalty Points')

    def __str__(self):
        return f"{self.user.phone if hasattr(self.user, 'phone') else self.user.id} - {self.points} pts ({self.tier})"


class PointsTransaction(models.Model):
    """Individual points transaction log"""
    class TransactionType(models.TextChoices):
        EARNED = 'earned', _('مكتسب')
        SPENT = 'spent', _('مستخدم')
        EXPIRED = 'expired', _('منتهي')
        BONUS = 'bonus', _('مكافأة')

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='points_transactions',
        verbose_name=_('user'),
    )
    points = models.IntegerField(_('points'))  # Positive for earned, negative for spent
    transaction_type = models.CharField(
        _('type'), max_length=20, choices=TransactionType.choices
    )
    reference = models.CharField(_('reference'), max_length=100, blank=True)
    description = models.CharField(_('description'), max_length=255)
    description_ar = models.CharField(_('description (Arabic)'), max_length=255, blank=True)
    created_at = models.DateTimeField(_('created at'), auto_now_add=True)

    class Meta:
        ordering = ['-created_at']
        verbose_name = _('Points Transaction')
        verbose_name_plural = _('Points Transactions')
        indexes = [
            models.Index(fields=['user', 'transaction_type']),
            models.Index(fields=['created_at']),
        ]

    def __str__(self):
        return f"{self.user.phone if hasattr(self.user, 'phone') else self.user.id} - {self.transaction_type}: {self.points}"
