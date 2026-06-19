"""
Audit services
"""
from typing import Optional
from django.contrib.auth.models import User
from .models import AuditLog, SecurityEvent


def log_action(
    user: User,
    action: str,
    resource_type: str,
    resource_id: str,
    changes: Optional[dict] = None,
    ip_address: Optional[str] = None,
    user_agent: str = ""
) -> AuditLog:
    """Log an action to audit trail"""
    return AuditLog.objects.create(
        user=user,
        action=action,
        resource_type=resource_type,
        resource_id=resource_id,
        changes=changes or {},
        ip_address=ip_address,
        user_agent=user_agent
    )


def log_security_event(
    user: User,
    event_type: str,
    description: str,
    ip_address: str,
    user_agent: str = ""
) -> SecurityEvent:
    """Log a security event"""
    return SecurityEvent.objects.create(
        user=user,
        event_type=event_type,
        description=description,
        ip_address=ip_address,
        user_agent=user_agent
    )


def get_user_audit_logs(user: User, limit: int = 100):
    """Get audit logs for a user"""
    return AuditLog.objects.filter(user=user).order_by('-created_at')[:limit]


def get_security_events(
    user: Optional[User] = None,
    unresolved_only: bool = False,
    limit: int = 100
):
    """Get security events"""
    queryset = SecurityEvent.objects.all()
    
    if user:
        queryset = queryset.filter(user=user)
    
    if unresolved_only:
        queryset = queryset.filter(is_resolved=False)
    
    return queryset.order_by('-created_at')[:limit]
