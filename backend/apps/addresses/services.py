"""
Address services - Business logic
"""
from django.db import transaction
from .models import Address


@transaction.atomic
def create_address(user, **validated_data) -> Address:
    """Create a new address for user"""
    if validated_data.get('is_default') or not Address.objects.filter(user=user, is_deleted=False).exists():
        # Unset any existing default
        Address.objects.filter(user=user, is_default=True, is_deleted=False).update(is_default=False)
        validated_data['is_default'] = True

    return Address.objects.create(user=user, **validated_data)


@transaction.atomic
def update_address(address: Address, **validated_data) -> Address:
    """Update an address"""
    if validated_data.get('is_default'):
        Address.objects.filter(
            user=address.user, is_default=True, is_deleted=False
        ).exclude(id=address.id).update(is_default=False)

    for key, value in validated_data.items():
        setattr(address, key, value)
    address.save()
    return address


@transaction.atomic
def delete_address(address: Address) -> None:
    """Soft-delete an address"""
    address.soft_delete()


@transaction.atomic
def set_default_address(user, address: Address) -> Address:
    """Set an address as default"""
    Address.objects.filter(user=user, is_default=True, is_deleted=False).update(is_default=False)
    address.is_default = True
    address.save(update_fields=['is_default', 'updated_at'])
    return address


def get_user_addresses(user):
    """Get all addresses for user (excluding soft-deleted)"""
    return Address.objects.filter(user=user, is_deleted=False)


def get_address_by_id(address_id):
    """Get address by ID"""
    return Address.objects.get(id=address_id, is_deleted=False)


def get_user_default_address(user):
    """Get user's default address"""
    return Address.objects.filter(user=user, is_default=True, is_deleted=False).first()
