"""
Tests for addresses API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status


class TestAddressCreate:
    """Test address creation."""

    def test_create_address(self, auth_client):
        """Create a new address."""
        url = reverse('address-list')
        data = {
            'label': 'home',
            'governorate': 'Cairo',
            'city': 'Cairo',
            'district': 'Maadi',
            'street': '123 Test Street',
            'building': '10',
            'apartment': '5',
            'phone': '+201001234567',
            'is_default': True,
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['label'] == 'home'
        assert response.data['is_default'] is True

    def test_create_address_unauthenticated(self, api_client):
        """Unauthenticated user cannot create address."""
        url = reverse('address-list')
        data = {
            'label': 'home',
            'governorate': 'Cairo',
            'city': 'Cairo',
            'street': 'Test',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


class TestAddressList:
    """Test address listing."""

    def test_list_addresses(self, auth_client, default_address):
        """List user addresses."""
        url = reverse('address-list')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data) >= 1

    def test_list_addresses_empty(self, auth_client, customer_user):
        """List addresses when user has none."""
        url = reverse('address-list')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data) == 0


class TestAddressUpdate:
    """Test address update."""

    def test_update_address(self, auth_client, default_address):
        """Update an address."""
        url = reverse('address-detail', kwargs={'address_id': default_address.id})
        data = {'street': '456 Updated Street', 'district': 'New Maadi'}
        response = auth_client.patch(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['street'] == '456 Updated Street'

    def test_update_other_users_address(self, auth_client, customer_user):
        """Cannot update another user's address."""
        from apps.addresses.models import Address
        from django.contrib.auth import get_user_model
        User = get_user_model()
        other_user = User.objects.create_user(
            username='other2@example.com',
            email='other2@example.com',
            phone='+201009999997',
            password='testpass123',
        )
        other_address = Address.objects.create(
            user=other_user,
            label='home',
            governorate='Alexandria',
            city='Alexandria',
            street='Other Street',
            phone='+201009999997',
        )
        url = reverse('address-detail', kwargs={'address_id': other_address.id})
        data = {'street': 'Hacked Street'}
        response = auth_client.patch(url, data, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND


class TestAddressDelete:
    """Test address deletion."""

    def test_delete_address(self, auth_client, default_address):
        """Soft-delete an address."""
        url = reverse('address-detail', kwargs={'address_id': default_address.id})
        response = auth_client.delete(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data


class TestSetDefaultAddress:
    """Test setting default address."""

    def test_set_default_address(self, auth_client, customer_user):
        """Set an address as default."""
        from apps.addresses.models import Address
        addr1 = Address.objects.create(
            user=customer_user,
            label='home',
            governorate='Cairo',
            city='Cairo',
            street='First Street',
            is_default=True,
            phone='+201001234567',
        )
        addr2 = Address.objects.create(
            user=customer_user,
            label='work',
            governorate='Cairo',
            city='Cairo',
            street='Second Street',
            is_default=False,
            phone='+201001234567',
        )

        url = reverse('address-set-default', kwargs={'address_id': addr2.id})
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['is_default'] is True

        # Verify old address is no longer default
        addr1.refresh_from_db()
        assert addr1.is_default is False


class TestAddressValidation:
    """Test address validation."""

    def test_address_validation_missing_fields(self, auth_client):
        """Create address without required fields should fail."""
        url = reverse('address-list')
        data = {'label': 'home'}  # Missing governorate, city, street
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST
