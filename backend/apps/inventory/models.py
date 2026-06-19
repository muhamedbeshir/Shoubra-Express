"""
Inventory models
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel


class StockMovement(BaseModel):
    """Record of stock movement (in/out)"""
    class MovementType(models.TextChoices):
        PURCHASE = 'purchase', _('Purchase')
        RETURN = 'return', _('Return')
        ADJUSTMENT = 'adjustment', _('Adjustment')
        SALE = 'sale', _('Sale')
        WASTAGE = 'wastage', _('Wastage')
        TRANSFER = 'transfer', _('Transfer')

    product = models.ForeignKey(
        'products.Product', on_delete=models.CASCADE,
        related_name='stock_movements', verbose_name=_('product')
    )
    store = models.ForeignKey(
        'stores.Store', on_delete=models.CASCADE,
        related_name='stock_movements', verbose_name=_('store')
    )
    quantity_change = models.IntegerField(_('quantity change'))
    movement_type = models.CharField(
        _('movement type'), max_length=20, choices=MovementType.choices
    )
    reference = models.CharField(_('reference'), max_length=100, blank=True)
    note = models.TextField(_('note'), blank=True)
    created_by = models.ForeignKey(
        'accounts.User', on_delete=models.SET_NULL,
        null=True, blank=True, related_name='stock_movements',
        verbose_name=_('created by')
    )

    class Meta:
        verbose_name = _('stock movement')
        verbose_name_plural = _('stock movements')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['product', 'store']),
            models.Index(fields=['movement_type']),
            models.Index(fields=['-created_at']),
        ]

    def __str__(self):
        return f"{self.product.name}: {self.quantity_change:+d} ({self.movement_type})"


class InventoryAlert(BaseModel):
    """Low stock alert configuration"""
    product = models.ForeignKey(
        'products.Product', on_delete=models.CASCADE,
        related_name='inventory_alerts', verbose_name=_('product')
    )
    store = models.ForeignKey(
        'stores.Store', on_delete=models.CASCADE,
        related_name='inventory_alerts', verbose_name=_('store')
    )
    threshold = models.PositiveIntegerField(_('threshold'))
    current_stock = models.PositiveIntegerField(_('current stock'))
    is_active = models.BooleanField(_('active'), default=True)
    triggered_at = models.DateTimeField(_('triggered at'), null=True, blank=True)

    class Meta:
        verbose_name = _('inventory alert')
        verbose_name_plural = _('inventory alerts')
        unique_together = [['product', 'store']]
        indexes = [
            models.Index(fields=['store', 'is_active']),
        ]

    def __str__(self):
        return f"{self.product.name} @ {self.store.name}: {self.current_stock}/{self.threshold}"
