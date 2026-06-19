"""
Tests for orders API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status
from decimal import Decimal


class TestCreateOrder:
    """Test order creation from cart."""

    def test_create_order_from_cart(self, auth_client, customer_user, default_store,
                                    default_product, default_address, default_payment_method):
        """Create a valid order."""
        url = reverse('order-create')
        data = {
            'store_id': str(default_store.id),
            'items': [
                {
                    'product_id': str(default_product.id),
                    'quantity': 2,
                    'unit_price': '50.00',
                }
            ],
            'delivery_address_id': str(default_address.id),
            'payment_method_id': str(default_payment_method.id),
            'delivery_fee': '10.00',
            'notes': 'Please deliver quickly',
        }
        response = auth_client.post(url, data, format='json')
        if response.status_code != status.HTTP_201_CREATED:
            pytest.fail(f"Expected 201, got {response.status_code}: {response.data}")
        assert response.data['status'] == 'pending'
        assert Decimal(response.data['total']) == Decimal('110.00')

    def test_create_order_invalid_address(self, auth_client, default_store,
                                          default_product, default_payment_method, customer_user):
        """Create order with address not belonging to user should fail."""
        from apps.addresses.models import Address
        from django.contrib.auth import get_user_model
        User = get_user_model()
        other_user = User.objects.create_user(
            username='other@example.com',
            email='other@example.com',
            phone='+201009999998',
            password='testpass123',
        )
        other_address = Address.objects.create(
            user=other_user,
            label='home',
            governorate='Cairo',
            city='Cairo',
            street='Other Street',
            phone='+201009999998',
        )

        url = reverse('order-create')
        data = {
            'store_id': str(default_store.id),
            'items': [
                {
                    'product_id': str(default_product.id),
                    'quantity': 1,
                    'unit_price': '50.00',
                }
            ],
            'delivery_address_id': str(other_address.id),
            'payment_method_id': str(default_payment_method.id),
        }
        response = auth_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST


class TestOrderList:
    """Test order listing."""

    def test_order_list_user(self, auth_client, customer_user, default_store, default_address,
                             default_payment_method, default_product):
        """User can list own orders."""
        from apps.orders.services import create_order

        order = create_order(
            user=customer_user,
            store=default_store,
            items_data=[{
                'product_id': default_product.id,
                'quantity': 1,
                'unit_price': default_product.price,
            }],
            delivery_address=default_address,
            payment_method=default_payment_method,
            delivery_fee=Decimal('10.00'),
        )

        url = reverse('order-list')
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1


class TestOrderDetail:
    """Test order detail retrieval."""

    def test_order_detail(self, auth_client, customer_user, default_store, default_address,
                          default_payment_method, default_product):
        """User can view own order detail."""
        from apps.orders.services import create_order
        order = create_order(
            user=customer_user,
            store=default_store,
            items_data=[{
                'product_id': default_product.id,
                'quantity': 1,
                'unit_price': default_product.price,
            }],
            delivery_address=default_address,
            payment_method=default_payment_method,
        )
        url = reverse('order-detail', kwargs={'order_id': order.id})
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['order_number'] == order.order_number


class TestOrderStatusUpdate:
    """Test order status transitions."""

    def test_order_status_update(self, auth_client, customer_user, default_store,
                                 default_address, default_payment_method, default_product):
        """Update order status to confirmed."""
        from apps.orders.services import create_order
        from apps.orders.models import Order

        order = create_order(
            user=customer_user,
            store=default_store,
            items_data=[{
                'product_id': default_product.id,
                'quantity': 1,
                'unit_price': default_product.price,
            }],
            delivery_address=default_address,
            payment_method=default_payment_method,
        )

        url = reverse('order-status-update', kwargs={'order_id': order.id})
        data = {'status': Order.Status.CONFIRMED, 'note': 'Confirmed by store'}
        response = auth_client.patch(url, data, format='json')
        if response.status_code != status.HTTP_200_OK:
            pytest.fail(f"Expected 200, got {response.status_code}: {response.data}")
        assert response.data['status'] == Order.Status.CONFIRMED

    def test_order_cancel(self, auth_client, customer_user, default_store,
                          default_address, default_payment_method, default_product):
        """Cancel an order."""
        from apps.orders.services import create_order
        from apps.orders.models import Order

        order = create_order(
            user=customer_user,
            store=default_store,
            items_data=[{
                'product_id': default_product.id,
                'quantity': 1,
                'unit_price': default_product.price,
            }],
            delivery_address=default_address,
            payment_method=default_payment_method,
        )

        url = reverse('order-status-update', kwargs={'order_id': order.id})
        data = {'status': Order.Status.CANCELLED, 'note': 'Customer requested cancellation'}
        response = auth_client.patch(url, data, format='json')
        if response.status_code != status.HTTP_200_OK:
            pytest.fail(f"Expected 200, got {response.status_code}: {response.data}")
        assert response.data['status'] == Order.Status.CANCELLED

    def test_order_status_invalid_transition(self, auth_client, customer_user, default_store,
                                             default_address, default_payment_method, default_product):
        """Invalid status transition should fail."""
        from apps.orders.services import create_order
        from apps.orders.models import Order

        order = create_order(
            user=customer_user,
            store=default_store,
            items_data=[{
                'product_id': default_product.id,
                'quantity': 1,
                'unit_price': default_product.price,
            }],
            delivery_address=default_address,
            payment_method=default_payment_method,
        )

        url = reverse('order-status-update', kwargs={'order_id': order.id})
        data = {'status': Order.Status.DELIVERED}
        response = auth_client.patch(url, data, format='json')
        assert response.status_code == status.HTTP_400_BAD_REQUEST

    def test_order_number_format(self, auth_client, customer_user, default_store,
                                 default_address, default_payment_method, default_product):
        """Order number follows expected format."""
        from apps.orders.services import create_order

        order = create_order(
            user=customer_user,
            store=default_store,
            items_data=[{
                'product_id': default_product.id,
                'quantity': 1,
                'unit_price': default_product.price,
            }],
            delivery_address=default_address,
            payment_method=default_payment_method,
        )

        assert order.order_number.startswith('ORD-')
        assert len(order.order_number) == 14
