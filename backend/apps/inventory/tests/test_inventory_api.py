"""
Tests for inventory API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status
from decimal import Decimal


class TestStockLevel:
    """Test stock level retrieval."""

    def test_stock_level(self, auth_client, default_store, default_product):
        """Get stock level for a product in a store."""
        from apps.inventory.models import StockMovement
        StockMovement.objects.create(
            product=default_product,
            store=default_store,
            quantity_change=50,
            movement_type='purchase',
            created_by=auth_client.handler._force_user,
        )

        url = reverse('stock-level')
        data = {
            'product_id': str(default_product.id),
            'store_id': str(default_store.id),
        }
        response = auth_client.get(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['current_stock'] == 50

    def test_stock_level_no_params(self, auth_client):
        """Stock level requires product_id and store_id."""
        url = reverse('stock-level')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestStockAdjustment:
    """Test stock adjustment."""

    def test_stock_adjustment(self, auth_client, default_store, default_product):
        """Adjust stock level for a product."""
        url = reverse('stock-adjust')
        data = {
            'product_id': str(default_product.id),
            'quantity_change': 50,
            'movement_type': 'purchase',
            'store_id': str(default_store.id),
            'note': 'Purchased 50 units',
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['quantity_change'] == 50

    def test_stock_adjustment_no_store_id(self, auth_client, default_product):
        """Stock adjustment requires store_id."""
        url = reverse('stock-adjust')
        data = {
            'product_id': str(default_product.id),
            'quantity_change': 10,
            'movement_type': 'purchase',
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestStockMovementList:
    """Test stock movement listing."""

    def test_stock_movement_list(self, auth_client, default_store, default_product):
        """List stock movements for a product in a store."""
        from apps.inventory.models import StockMovement
        StockMovement.objects.create(
            product=default_product,
            store=default_store,
            quantity_change=100,
            movement_type='purchase',
        )

        url = reverse('stock-movements')
        params = {
            'product_id': str(default_product.id),
            'store_id': str(default_store.id),
        }
        response = auth_client.get(url, params, format='json')
        assert response.status_code == status.HTTP_200_OK


class TestLowStockAlert:
    """Test low stock alerts."""

    def test_low_stock_alert(self, auth_client, default_store, default_product):
        """Create and list inventory alerts."""
        from apps.inventory.models import StockMovement
        from apps.inventory.services import set_alert_threshold, adjust_stock

        # Add stock first
        StockMovement.objects.create(
            product=default_product,
            store=default_store,
            quantity_change=100,
            movement_type='purchase',
        )

        # Set a threshold
        set_alert_threshold(default_product, default_store, 20)

        # Reduce stock below threshold (stock goes from 100 to 85)
        adjust_stock(
            product=default_product,
            store=default_store,
            quantity_change=-15,
            movement_type='sale',
        )

        url = reverse('inventory-alerts')
        params = {'store_id': str(default_store.id)}
        response = auth_client.get(url, params, format='json')
        assert response.status_code == status.HTTP_200_OK

    def test_low_stock_alert_create(self, auth_client, default_store, default_product):
        """Create a new inventory alert."""
        url = reverse('inventory-alert-create')
        data = {
            'product_id': str(default_product.id),
            'store_id': str(default_store.id),
            'threshold': 10,
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['threshold'] == 10
