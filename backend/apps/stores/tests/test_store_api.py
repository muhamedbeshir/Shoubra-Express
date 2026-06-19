"""
Tests for stores API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status


class TestStoreList:
    """Test store listing."""

    def test_store_list(self, api_client, default_store):
        """List all active stores."""
        url = reverse('store-list')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_store_detail(self, api_client, default_store):
        """Get store detail by ID."""
        url = reverse('store-detail', kwargs={'store_id': default_store.id})
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['name'] == default_store.name

    def test_store_detail_not_found(self, db, api_client):
        """Get non-existent store returns 404."""
        url = reverse('store-detail', kwargs={'store_id': '00000000-0000-0000-0000-000000000000'})
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND


class TestStoreCreate:
    """Test store creation (admin only)."""

    def test_store_create_as_admin(self, admin_client):
        """Admin can create a store."""
        url = reverse('store-create')
        data = {
            'name': 'New Store',
            'name_ar': 'متجر جديد',
            'phone': '+201001234500',
            'address': '45 New Street, Cairo',
            'opening_time': '08:00:00',
            'closing_time': '22:00:00',
        }
        response = admin_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['name'] == 'New Store'

    def test_store_create_as_customer(self, auth_client):
        """Regular user cannot create a store."""
        url = reverse('store-create')
        data = {
            'name': 'Unauthorized Store',
            'phone': '+201001234501',
            'address': 'Somewhere',
            'opening_time': '08:00:00',
            'closing_time': '22:00:00',
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_403_FORBIDDEN


class TestStoreUpdate:
    """Test store update."""

    def test_store_update_as_admin(self, admin_client, default_store):
        """Admin can update a store."""
        url = reverse('store-update', kwargs={'store_id': default_store.id})
        data = {'name': 'Updated Store Name'}
        response = admin_client.patch(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['name'] == 'Updated Store Name'


class TestStoreEmployees:
    """Test store employees endpoints."""

    def test_store_employees_list(self, auth_client, default_store, customer_user):
        """List employees for a store."""
        from apps.stores.models import StoreEmployee
        StoreEmployee.objects.create(
            user=customer_user,
            store=default_store,
            role='picker',
        )
        url = reverse('store-employees', kwargs={'store_id': default_store.id})
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data) >= 1

    def test_store_employees_add(self, auth_client, default_store):
        """Add employee to a store."""
        from apps.accounts.models import User
        employee_user = User.objects.create_user(
            username='employee@example.com',
            email='employee@example.com',
            phone='+201001234599',
            password='testpass123',
        )
        url = reverse('store-employees', kwargs={'store_id': default_store.id})
        data = {'user_id': str(employee_user.id), 'role': 'picker'}
        response = auth_client.post(url, data, format='json')
        if response.status_code != status.HTTP_201_CREATED:
            pytest.fail(f"Expected 201, got {response.status_code}: {response.data}")
        assert response.data['role'] == 'picker'


class TestStoreModeSettings:
    """Test store mode endpoint via settings_app."""

    def test_store_mode_setting(self, admin_client):
        """Get store mode as admin."""
        url = '/api/v1/settings/store-mode/'
        response = admin_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'current_mode' in response.data
