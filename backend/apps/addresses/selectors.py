"""
Address selectors - Read queries
"""
from .models import Address


def get_address_by_id(address_id):
    """Get address by ID"""
    return Address.objects.get(id=address_id, is_deleted=False)


def get_user_addresses(user):
    """Get all addresses for user"""
    return Address.objects.filter(user=user, is_deleted=False)


def get_user_default_address(user):
    """Get user's default address"""
    return Address.objects.filter(user=user, is_default=True, is_deleted=False).first()
