"""
Tests for drivers API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status
from decimal import Decimal


class TestDriverProfile:
    """Test driver profile retrieval."""

    def test_driver_profile(self, auth_client, customer_user):
        """Get driver profile for authenticated driver."""
        from apps.drivers.models import Driver
        Driver.objects.create(
            user=customer_user,
            documents_verified=True,
        )
        customer_user.role = 'driver'
        customer_user.save()

        url = '/api/v1/drivers/profile/'
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'status' in response.data

    def test_driver_profile_not_found(self, auth_client):
        """Get profile when user is not a driver returns 404."""
        url = '/api/v1/drivers/profile/'
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND


class TestDriverOnline:
    """Test driver going online/offline."""

    def test_go_online(self, auth_client, customer_user):
        """Driver can go online if documents are verified."""
        from apps.drivers.models import Driver
        Driver.objects.create(
            user=customer_user,
            documents_verified=True,
            status='offline',
        )
        customer_user.role = 'driver'
        customer_user.save()

        url = '/api/v1/drivers/online/'
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['status'] == 'online'

    def test_go_online_unverified(self, auth_client, customer_user):
        """Driver with unverified documents cannot go online."""
        from apps.drivers.models import Driver
        Driver.objects.create(
            user=customer_user,
            documents_verified=False,
        )
        customer_user.role = 'driver'
        customer_user.save()

        url = '/api/v1/drivers/online/'
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    def test_go_offline(self, auth_client, customer_user):
        """Driver can go offline."""
        from apps.drivers.models import Driver
        Driver.objects.create(
            user=customer_user,
            documents_verified=True,
            status='online',
        )
        customer_user.role = 'driver'
        customer_user.save()

        url = '/api/v1/drivers/offline/'
        response = auth_client.post(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['status'] == 'offline'


class TestDriverLocation:
    """Test driver location updates."""

    def test_update_location(self, auth_client, customer_user):
        """Update driver location."""
        from apps.drivers.models import Driver
        Driver.objects.create(
            user=customer_user,
            documents_verified=True,
        )
        customer_user.role = 'driver'
        customer_user.save()

        url = '/api/v1/drivers/location/'
        data = {
            'latitude': '30.0444',
            'longitude': '31.2357',
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert 'latitude' in response.data


class TestAvailableDrivers:
    """Test available drivers listing."""

    def test_available_drivers(self, auth_client, customer_user, default_store):
        """List available drivers."""
        from apps.drivers.models import Driver

        customer_user.role = 'driver'
        customer_user.save()

        Driver.objects.create(
            user=customer_user,
            status='online',
            documents_verified=True,
            assigned_store=default_store,
        )

        url = '/api/v1/drivers/available/'
        params = {'store': str(default_store.id)}
        response = auth_client.get(url, params, format='json')
        assert response.status_code == status.HTTP_200_OK


class TestDriverShifts:
    """Test driver shifts."""

    def test_driver_shifts(self, auth_client, customer_user):
        """List driver shifts."""
        from apps.drivers.models import Driver, DriverShift
        from django.utils import timezone

        Driver.objects.create(
            user=customer_user,
            documents_verified=True,
        )
        customer_user.role = 'driver'
        customer_user.save()

        url = '/api/v1/drivers/shifts/'
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
