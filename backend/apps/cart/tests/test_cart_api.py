"""
Tests for cart API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status
from decimal import Decimal


class TestCartView:
    """Test cart retrieval."""

    def test_get_cart_empty(self, auth_client, default_store):
        """Get an empty cart."""
        url = reverse('cart-detail')
        response = auth_client.get(url, {'store': str(default_store.id)}, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['total_items'] == 0
        assert len(response.data['items']) == 0

    def test_get_cart_unauthenticated(self, api_client):
        """Unauthenticated user cannot access cart."""
        url = reverse('cart-detail')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_get_cart_without_store(self, auth_client):
        """Cart requires store_id parameter."""
        url = reverse('cart-detail')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestAddToCart:
    """Test adding items to cart."""

    def test_add_to_cart(self, auth_client, default_store, default_product):
        """Add an item to the cart."""
        url = reverse('cart-add')
        data = {
            'product_id': str(default_product.id),
            'quantity': 2,
            'store_id': str(default_store.id),
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['total_items'] == 1

    def test_add_to_cart_increase_quantity(self, auth_client, customer_user, default_store, default_product):
        """Adding same product again increases quantity."""
        from apps.cart.services import get_or_create_cart, add_to_cart
        cart = get_or_create_cart(customer_user, default_store)
        add_to_cart(cart, default_product, quantity=1)

        url = reverse('cart-add')
        data = {
            'product_id': str(default_product.id),
            'quantity': 3,
            'store_id': str(default_store.id),
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED

    def test_add_to_cart_unavailable_product(self, auth_client, default_store, default_product):
        """Adding an unavailable product should fail."""
        default_product.is_available = False
        default_product.save()

        url = reverse('cart-add')
        data = {
            'product_id': str(default_product.id),
            'quantity': 1,
            'store_id': str(default_store.id),
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestUpdateCartItem:
    """Test updating cart item quantity."""

    def test_update_cart_item(self, auth_client, default_cart_item, default_store):
        """Update quantity of a cart item."""
        url = reverse('cart-item-update', kwargs={'item_id': default_cart_item.id})
        data = {'quantity': 5, 'store_id': str(default_store.id)}
        response = auth_client.patch(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK

    def test_update_cart_item_set_zero(self, auth_client, default_cart_item, default_store):
        """Setting quantity to zero removes the item."""
        url = reverse('cart-item-update', kwargs={'item_id': default_cart_item.id})
        data = {'quantity': 0, 'store_id': str(default_store.id)}
        response = auth_client.patch(url, data, format='json')
        assert response.status_code == status.HTTP_200_OK


class TestRemoveFromCart:
    """Test removing items from cart."""

    def test_remove_from_cart(self, auth_client, default_cart_item, default_store):
        """Remove an item from cart."""
        url = reverse('cart-item-remove', kwargs={'item_id': default_cart_item.id})
        url_with_query = f"{url}?store={default_store.id}"
        response = auth_client.delete(url_with_query, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data

    def test_remove_nonexistent_item(self, auth_client, default_store):
        """Remove a non-existent item returns 404."""
        url = reverse('cart-item-remove', kwargs={
            'item_id': '00000000-0000-0000-0000-000000000000'
        })
        url_with_query = f"{url}?store={default_store.id}"
        response = auth_client.delete(url_with_query, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND


class TestClearCart:
    """Test clearing the cart."""

    def test_clear_cart(self, auth_client, default_cart_item, default_store):
        """Clear all items from cart."""
        url = reverse('cart-clear')
        url_with_query = f"{url}?store={default_store.id}"
        response = auth_client.delete(url_with_query, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert 'message' in response.data

    def test_clear_cart_without_store(self, auth_client):
        """Clear cart without store param fails."""
        url = reverse('cart-clear')
        response = auth_client.delete(url, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestCartSummary:
    """Test cart with multiple items."""

    def test_cart_summary_with_multiple_items(self, auth_client, default_store,
                                              default_product, default_category):
        """Cart with multiple items shows correct totals."""
        from apps.products.models import Product
        product2 = Product.objects.create(
            store=default_store,
            category=default_category,
            name='Product 2',
            sku='SKU-002',
            price=30.00,
            is_active=True,
            is_available=True,
        )

        url = reverse('cart-add')
        data = {
            'product_id': str(default_product.id),
            'quantity': 2,
            'store_id': str(default_store.id),
        }
        auth_client.post(url, data, format='json')

        data2 = {
            'product_id': str(product2.id),
            'quantity': 3,
            'store_id': str(default_store.id),
        }
        auth_client.post(url, data2, format='json')

        cart_url = reverse('cart-detail')
        response = auth_client.get(cart_url, {'store': str(default_store.id)}, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['total_items'] == 2
