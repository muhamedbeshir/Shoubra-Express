"""
Address models
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel


class Address(BaseModel):
    """User delivery address"""
    user = models.ForeignKey(
        'accounts.User', on_delete=models.CASCADE,
        related_name='addresses', verbose_name=_('user')
    )
    label = models.CharField(
        _('label'), max_length=50,
        choices=[('home', _('Home')), ('work', _('Work')), ('other', _('Other'))],
        default='home'
    )
    governorate = models.CharField(_('governorate'), max_length=100)
    city = models.CharField(_('city'), max_length=100)
    district = models.CharField(_('district'), max_length=100, blank=True)
    street = models.CharField(_('street'), max_length=200)
    building = models.CharField(_('building'), max_length=50, blank=True)
    floor = models.CharField(_('floor'), max_length=10, blank=True)
    apartment = models.CharField(_('apartment'), max_length=10, blank=True)
    landmark = models.CharField(_('landmark'), max_length=200, blank=True)
    latitude = models.DecimalField(_('latitude'), max_digits=9, decimal_places=6, null=True, blank=True)
    longitude = models.DecimalField(_('longitude'), max_digits=9, decimal_places=6, null=True, blank=True)
    is_default = models.BooleanField(_('default address'), default=False)
    phone = models.CharField(_('phone'), max_length=20, blank=True)
    notes = models.TextField(_('delivery notes'), blank=True)

    class Meta:
        verbose_name = _('address')
        verbose_name_plural = _('addresses')
        ordering = ['-is_default', '-created_at']
        indexes = [
            models.Index(fields=['user', 'is_default']),
        ]

    def __str__(self):
        return f"{self.label}: {self.street}, {self.city}"
