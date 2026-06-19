"""
Custom permissions
"""
from rest_framework import permissions
from django.conf import settings

class IsAdmin(permissions.BasePermission):
    """Allows access only to admin users"""
    def has_permission(self, request, view):
        return request.user and request.user.is_staff

class IsStoreEmployee(permissions.BasePermission):
    """Allows access only to store employees"""
    def has_permission(self, request, view):
        return request.user and hasattr(request.user, 'store_employee')

class IsDriver(permissions.BasePermission):
    """Allows access only to drivers"""
    def has_permission(self, request, view):
        return request.user and hasattr(request.user, 'driver')

class IsCustomer(permissions.BasePermission):
    """Allows access only to customers"""
    def has_permission(self, request, view):
        return request.user and hasattr(request.user, 'customer')

class IsOwnerOrAdmin(permissions.BasePermission):
    """Allows access only to the owner or admin"""
    def has_object_permission(self, request, view, obj):
        if request.user.is_staff:
            return True
        return obj.user == request.user

class IsStoreOwnerOrEmployee(permissions.BasePermission):
    """Allows access to store owner or employees"""
    def has_object_permission(self, request, view, obj):
        if request.user.is_staff:
            return True
        if hasattr(request.user, 'store_employee'):
            return request.user.store_employee.store == obj.store
        return False

class ReadOnly(permissions.BasePermission):
    """Allows read-only access"""
    def has_permission(self, request, view):
        return request.method in permissions.SAFE_METHODS
