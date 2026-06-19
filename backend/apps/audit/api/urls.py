"""
Audit API URLs
"""
from django.urls import path
from .views import (
    AuditLogListView, 
    ResourceAuditLogView,
    SecurityEventListView,
    ResolveSecurityEventView
)

urlpatterns = [
    path('logs/', AuditLogListView.as_view()),
    path('logs/<str:resource_type>/<str:resource_id>/', ResourceAuditLogView.as_view()),
    path('security-events/', SecurityEventListView.as_view()),
    path('security-events/<uuid:event_id>/resolve/', ResolveSecurityEventView.as_view()),
]
