"""
Audit logging for compliance and security
"""
from django.db import models
from django.utils.translation import gettext_lazy as _
from core.models import BaseModel


class AuditLog(BaseModel):
    """Audit log for tracking actions"""
    class ActionType(models.TextChoices):
        CREATE = 'create', _('Create')
        UPDATE = 'update', _('Update')
        DELETE = 'delete', _('Delete')
        LOGIN = 'login', _('Login')
        LOGOUT = 'logout', _('Logout')
        PASSWORD_CHANGE = 'password_change', _('Password Change')
        PERMISSION_CHANGE = 'permission_change', _('Permission Change')
    
    user = models.ForeignKey(
        'accounts.User',
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='audit_logs',
        verbose_name=_('user')
    )
    action = models.CharField(_('action'), max_length=30, choices=ActionType.choices)
    resource_type = models.CharField(_('resource type'), max_length=100)
    resource_id = models.CharField(_('resource ID'), max_length=100)
    changes = models.JSONField(_('changes'), default=dict)
    ip_address = models.GenericIPAddressField(_('IP address'), null=True, blank=True)
    user_agent = models.TextField(_('user agent'), blank=True)
    
    class Meta:
        verbose_name = _('audit log')
        verbose_name_plural = _('audit logs')
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user', 'action']),
            models.Index(fields=['resource_type', 'resource_id']),
            models.Index(fields=['-created_at']),
        ]
    
    def __str__(self):
        return f"{self.user} {self.action} {self.resource_type} at {self.created_at}"


class SecurityEvent(BaseModel):
    """Security events tracking"""
    class EventType(models.TextChoices):
        FAILED_LOGIN = 'failed_login', _('Failed Login')
        ACCOUNT_LOCKED = 'account_locked', _('Account Locked')
        SUSPICIOUS_ACTIVITY = 'suspicious_activity', _('Suspicious Activity')
        BRUTE_FORCE = 'brute_force', _('Brute Force Attempt')
    
    user = models.ForeignKey(
        'accounts.User',
        on_delete=models.CASCADE,
        related_name='security_events',
        verbose_name=_('user')
    )
    event_type = models.CharField(_('event type'), max_length=30, choices=EventType.choices)
    description = models.TextField(_('description'))
    ip_address = models.GenericIPAddressField(_('IP address'))
    user_agent = models.TextField(_('user agent'), blank=True)
    is_resolved = models.BooleanField(_('resolved'), default=False)
    
    class Meta:
        verbose_name = _('security event')
        verbose_name_plural = _('security events')
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.event_type} for {self.user} at {self.created_at}"
