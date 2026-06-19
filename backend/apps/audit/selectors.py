"""
Audit selectors
"""
from .models import AuditLog, SecurityEvent


def get_all_audit_logs(limit: int = 1000):
    """Get all audit logs"""
    return AuditLog.objects.all().order_by('-created_at')[:limit]


def get_audit_logs_by_resource(resource_type: str, resource_id: str, limit: int = 100):
    """Get audit logs for a specific resource"""
    return AuditLog.objects.filter(
        resource_type=resource_type,
        resource_id=resource_id
    ).order_by('-created_at')[:limit]


def get_unresolved_security_events(limit: int = 100):
    """Get unresolved security events"""
    return SecurityEvent.objects.filter(
        is_resolved=False
    ).order_by('-created_at')[:limit]
