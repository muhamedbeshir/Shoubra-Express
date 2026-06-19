"""
Platform settings and configuration
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel


class PlatformSetting(BaseModel):
    """Global platform settings"""
    key = models.CharField(_('key'), max_length=100, unique=True)
    value = models.JSONField(_('value'), default=dict)
    description = models.TextField(_('description'), blank=True)
    
    class Meta:
        verbose_name = _('platform setting')
        verbose_name_plural = _('platform settings')
        ordering = ['key']
    
    def __str__(self):
        return self.key


class StoreMode(BaseModel):
    """Store operation mode configuration"""
    class ModeType(models.TextChoices):
        SINGLE_STORE = 'single_store', _('Single Store')
        MULTI_VENDOR = 'multi_vendor', _('Multi Vendor')
    
    current_mode = models.CharField(
        _('current mode'),
        max_length=20,
        choices=ModeType.choices,
        default=ModeType.SINGLE_STORE
    )
    allow_mode_switch = models.BooleanField(_('allow mode switch'), default=True)
    default_commission_rate = models.DecimalField(
        _('default commission rate (%)'),
        max_digits=5,
        decimal_places=2,
        default=10.00
    )
    
    class Meta:
        verbose_name = _('store mode')
        verbose_name_plural = _('store modes')
    
    def __str__(self):
        return f"Mode: {self.get_current_mode_display()}"
    
    @classmethod
    def get_current(cls):
        """Get current store mode"""
        mode, _ = cls.objects.get_or_create(
            id=1,
            defaults={'current_mode': cls.ModeType.SINGLE_STORE}
        )
        return mode


class FeatureFlag(BaseModel):
    """Feature flags for gradual rollout"""
    name = models.CharField(_('name'), max_length=100, unique=True)
    is_enabled = models.BooleanField(_('enabled'), default=False)
    description = models.TextField(_('description'), blank=True)
    rollout_percentage = models.IntegerField(_('rollout percentage'), default=100)
    
    class Meta:
        verbose_name = _('feature flag')
        verbose_name_plural = _('feature flags')
        ordering = ['name']
    
    def __str__(self):
        return f"{self.name}: {'ON' if self.is_enabled else 'OFF'}"
