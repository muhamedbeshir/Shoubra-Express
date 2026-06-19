"""
Tests for settings_app API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status


class TestPlatformSettings:
    """Test platform settings endpoints."""

    def test_settings_list(self, admin_client):
        """List platform settings (admin only)."""
        from apps.settings_app.models import PlatformSetting
        PlatformSetting.objects.create(
            key='test_setting',
            value={'key': 'value'},
            description='Test setting description',
        )
        url = '/api/v1/settings/settings/'
        response = admin_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_settings_list_unauthorized(self, auth_client):
        """Non-admin user cannot list settings."""
        url = '/api/v1/settings/settings/'
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_403_FORBIDDEN

    def test_update_setting(self, admin_client):
        """Update a platform setting (admin only)."""
        from apps.settings_app.models import PlatformSetting
        PlatformSetting.objects.create(
            key='update_me',
            value={'old': 'value'},
        )
        url = '/api/v1/settings/settings/update_me/'
        data = {'value': {'new': 'value'}, 'description': 'Updated'}
        response = admin_client.put(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['value'] == {'new': 'value'}


class TestStoreMode:
    """Test store mode endpoints."""

    def test_store_mode_toggle(self, admin_client):
        """Toggle store mode (admin only)."""
        url = '/api/v1/settings/store-mode/'
        data = {'current_mode': 'multi_vendor'}
        response = admin_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['current_mode'] == 'multi_vendor'

        # Reset back
        data = {'current_mode': 'single_store'}
        admin_client.post(url, data, format='json')


class TestFeatureFlags:
    """Test feature flag endpoints."""

    def test_feature_flag_list(self, admin_client):
        """List feature flags (admin only)."""
        from apps.settings_app.models import FeatureFlag
        FeatureFlag.objects.create(
            name='test_feature',
            is_enabled=True,
            description='Test feature flag',
        )
        url = '/api/v1/settings/feature-flags/'
        response = admin_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_feature_flag_list_unauthorized(self, auth_client):
        """Non-admin user cannot list feature flags."""
        url = '/api/v1/settings/feature-flags/'
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_403_FORBIDDEN

    def test_feature_flag_toggle(self, admin_client):
        """Toggle a feature flag (admin only)."""
        from apps.settings_app.models import FeatureFlag
        FeatureFlag.objects.create(
            name='toggle_feature',
            is_enabled=False,
        )
        url = '/api/v1/settings/feature-flags/toggle_feature/toggle/'
        data = {'enabled': True}
        response = admin_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['is_enabled'] is True
