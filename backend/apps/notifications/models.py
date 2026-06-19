"""
Notification models
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel


class Notification(BaseModel):
    """User notification"""
    class NotificationType(models.TextChoices):
        ORDER = 'order', _('Order')
        PROMOTION = 'promotion', _('Promotion')
        SYSTEM = 'system', _('System')
        DRIVER = 'driver', _('Driver')
        WALLET = 'wallet', _('Wallet')

    user = models.ForeignKey(
        'accounts.User', on_delete=models.CASCADE,
        related_name='notifications', verbose_name=_('user')
    )
    title = models.CharField(_('title'), max_length=200)
    title_ar = models.CharField(_('title (Arabic)'), max_length=200, blank=True)
    body = models.TextField(_('body'))
    body_ar = models.TextField(_('body (Arabic)'), blank=True)
    type = models.CharField(
        _('type'), max_length=20,
        choices=NotificationType.choices, default=NotificationType.SYSTEM
    )
    data = models.JSONField(_('data'), default=dict, blank=True)
    is_read = models.BooleanField(_('read'), default=False)

    class Meta:
        verbose_name = _('notification')
        verbose_name_plural = _('notifications')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user', 'is_read']),
            models.Index(fields=['type']),
            models.Index(fields=['-created_at']),
        ]

    def __str__(self):
        return f"{self.title} - {self.user.email}"


class Device(BaseModel):
    """User device for push notifications"""
    class DeviceType(models.TextChoices):
        ANDROID = 'android', _('Android')
        IOS = 'ios', _('iOS')
        WEB = 'web', _('Web')

    user = models.ForeignKey(
        'accounts.User', on_delete=models.CASCADE,
        related_name='devices', verbose_name=_('user')
    )
    fcm_token = models.TextField(_('FCM token'))
    device_type = models.CharField(
        _('device type'), max_length=10,
        choices=DeviceType.choices, default=DeviceType.ANDROID
    )
    is_active = models.BooleanField(_('active'), default=True)

    class Meta:
        verbose_name = _('device')
        verbose_name_plural = _('devices')
        unique_together = [['user', 'fcm_token']]

    def __str__(self):
        return f"{self.user.email} - {self.device_type}"
