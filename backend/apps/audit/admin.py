"""
Audit admin
"""
from django.contrib import admin
from .models import AuditLog, SecurityEvent


@admin.register(AuditLog)
class AuditLogAdmin(admin.ModelAdmin):
    list_display = [
        'user', 'action', 'resource_type', 'resource_id', 
        'ip_address', 'created_at'
    ]
    list_filter = ['action', 'resource_type']
    search_fields = ['user__email', 'resource_type', 'resource_id']
    readonly_fields = [
        'user', 'action', 'resource_type', 'resource_id', 
        'changes', 'ip_address', 'user_agent', 'created_at'
    ]


@admin.register(SecurityEvent)
class SecurityEventAdmin(admin.ModelAdmin):
    list_display = ['user', 'event_type', 'ip_address', 'is_resolved', 'created_at']
    list_filter = ['event_type', 'is_resolved']
    search_fields = ['user__email', 'description']
