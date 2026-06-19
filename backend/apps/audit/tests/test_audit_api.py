"""
Tests for audit API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status


class TestAuditLogs:
    """Test audit log listing."""

    def test_audit_log_list(self, admin_client, customer_user):
        """List audit logs (admin only)."""
        from apps.audit.models import AuditLog
        AuditLog.objects.create(
            user=customer_user,
            action='create',
            resource_type='product',
            resource_id='123',
            changes={'name': 'Test Product'},
        )
        url = '/api/v1/audit/logs/'
        response = admin_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_audit_log_list_unauthorized(self, auth_client):
        """Non-admin user cannot list audit logs."""
        url = '/api/v1/audit/logs/'
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_403_FORBIDDEN


class TestSecurityEvents:
    """Test security event endpoints."""

    def test_security_event_list(self, admin_client, customer_user):
        """List unresolved security events (admin only)."""
        from apps.audit.models import SecurityEvent
        SecurityEvent.objects.create(
            user=customer_user,
            event_type='failed_login',
            description='Multiple failed login attempts',
            ip_address='192.168.1.1',
            is_resolved=False,
        )
        url = '/api/v1/audit/security-events/'
        response = admin_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_security_event_resolve(self, admin_client, customer_user):
        """Resolve a security event (admin only)."""
        from apps.audit.models import SecurityEvent
        event = SecurityEvent.objects.create(
            user=customer_user,
            event_type='suspicious_activity',
            description='Suspicious login detected',
            ip_address='10.0.0.1',
            is_resolved=False,
        )
        url = f'/api/v1/audit/security-events/{event.id}/resolve/'
        response = admin_client.post(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['is_resolved'] is True

    def test_security_event_resolve_not_found(self, admin_client):
        """Resolve non-existent event returns 404."""
        url = '/api/v1/audit/security-events/00000000-0000-0000-0000-000000000000/resolve/'
        response = admin_client.post(url, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND
