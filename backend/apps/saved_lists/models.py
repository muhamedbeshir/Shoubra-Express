"""
Saved Lists models - Shopping lists, frequent items, smart reorder
"""
from django.db import models
from django.conf import settings
from django.utils.translation import gettext_lazy as _
from core.models import TimestampModel


class SavedList(TimestampModel):
    """User's saved shopping lists for quick reorder"""
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='saved_lists',
        verbose_name=_('user'),
    )
    name = models.CharField(_('name'), max_length=100)
    name_ar = models.CharField(_('name (Arabic)'), max_length=100, blank=True)
    is_default = models.BooleanField(_('default'), default=False)
    items_count = models.PositiveIntegerField(_('items count'), default=0)
    total_estimated = models.DecimalField(
        _('total estimated'), max_digits=10, decimal_places=2, default=0
    )

    class Meta:
        ordering = ['-is_default', '-updated_at']
        verbose_name = _('Saved List')
        verbose_name_plural = _('Saved Lists')
        indexes = [
            models.Index(fields=['user', 'is_default']),
        ]

    def __str__(self):
        return f"{self.user.phone if hasattr(self.user, 'phone') else self.user.id} - {self.name}"


class SavedListItem(TimestampModel):
    """Items in a saved list"""
    saved_list = models.ForeignKey(
        SavedList,
        on_delete=models.CASCADE,
        related_name='items',
        verbose_name=_('saved list'),
    )
    product = models.ForeignKey(
        'products.Product',
        on_delete=models.CASCADE,
        verbose_name=_('product'),
    )
    quantity = models.PositiveIntegerField(_('quantity'), default=1)
    notes = models.CharField(_('notes'), max_length=255, blank=True)

    class Meta:
        unique_together = ['saved_list', 'product']
        ordering = ['-created_at']
        verbose_name = _('Saved List Item')
        verbose_name_plural = _('Saved List Items')

    def __str__(self):
        return f"{self.saved_list.name} - {self.product.name}"


class FrequentItem(models.Model):
    """Auto-tracked frequent purchases for smart reorder"""
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='frequent_items',
        verbose_name=_('user'),
    )
    product = models.ForeignKey(
        'products.Product',
        on_delete=models.CASCADE,
        verbose_name=_('product'),
    )
    order_count = models.PositiveIntegerField(_('order count'), default=1)
    last_ordered = models.DateTimeField(_('last ordered'), auto_now=True)
    typical_quantity = models.PositiveIntegerField(_('typical quantity'), default=1)

    class Meta:
        unique_together = ['user', 'product']
        ordering = ['-order_count']
        verbose_name = _('Frequent Item')
        verbose_name_plural = _('Frequent Items')
        indexes = [
            models.Index(fields=['user', '-order_count']),
        ]

    def __str__(self):
        return f"{self.user.phone if hasattr(self.user, 'phone') else self.user.id} - {self.product.name}"
