"""
Audit API views
"""
from rest_framework import generics, status
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, IsAdminUser

from ..serializers import AuditLogSerializer, SecurityEventSerializer
from ..selectors import get_all_audit_logs, get_audit_logs_by_resource, get_unresolved_security_events
from ..models import SecurityEvent


class AuditLogListView(generics.ListAPIView):
    """List all audit logs"""
    serializer_class = AuditLogSerializer
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def get_queryset(self):
        return get_all_audit_logs()


class ResourceAuditLogView(generics.ListAPIView):
    """List audit logs for a specific resource"""
    serializer_class = AuditLogSerializer
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def get_queryset(self):
        resource_type = self.kwargs.get('resource_type')
        resource_id = self.kwargs.get('resource_id')
        return get_audit_logs_by_resource(resource_type, resource_id)


class SecurityEventListView(generics.ListAPIView):
    """List security events"""
    serializer_class = SecurityEventSerializer
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def get_queryset(self):
        return get_unresolved_security_events()


class ResolveSecurityEventView(APIView):
    """Mark a security event as resolved"""
    permission_classes = [IsAuthenticated, IsAdminUser]
    
    def post(self, request, event_id):
        from ..models import SecurityEvent
        
        try:
            event = SecurityEvent.objects.get(id=event_id)
            event.is_resolved = True
            event.save(update_fields=['is_resolved', 'updated_at'])
            return Response(SecurityEventSerializer(event).data)
        except SecurityEvent.DoesNotExist:
            return Response(
                {'error': 'Event not found'}, 
                status=status.HTTP_404_NOT_FOUND
            )
