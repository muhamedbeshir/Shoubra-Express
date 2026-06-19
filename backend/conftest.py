"""
Root conftest for Shoubra Express tests.
Provides shared fixtures and configuration.
"""
import pytest
from rest_framework.test import APIClient
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import get_user_model

User = get_user_model()


def pytest_configure():
    """Set Django settings to test module."""
    from django.conf import settings
    if not settings.configured:
        import os
        os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'config.settings.test')


@pytest.fixture
def api_client():
    """Return an unauthenticated DRF API client."""
    return APIClient()


@pytest.fixture
def customer_user(db):
    """Create a regular customer user."""
    user = User.objects.create_user(
        username='customer@example.com',
        email='customer@example.com',
        phone='+201001234567',
        password='testpass123',
        role=User.Role.CUSTOMER,
        first_name='Ahmed',
        last_name='Ali',
    )
    return user


@pytest.fixture
def admin_user(db):
    """Create a superuser admin."""
    user = User.objects.create_superuser(
        username='admin@example.com',
        email='admin@example.com',
        phone='+201009876543',
        password='adminpass123',
    )
    return user


@pytest.fixture
def auth_client(customer_user):
    """Return an authenticated API client for a regular customer."""
    client = APIClient()
    refresh = RefreshToken.for_user(customer_user)
    client.credentials(HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}')
    return client


@pytest.fixture
def admin_client(admin_user):
    """Return an authenticated API client for an admin user."""
    client = APIClient()
    refresh = RefreshToken.for_user(admin_user)
    client.credentials(HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}')
    return client


@pytest.fixture
def store_owner_user(db):
    """Create a store owner user."""
    user = User.objects.create_user(
        username='owner@example.com',
        email='owner@example.com',
        phone='+201005551111',
        password='ownerpass123',
        role=User.Role.CUSTOMER,
        first_name='Mohamed',
        last_name='Sayed',
    )
    return user


@pytest.fixture
def default_store(db):
    """Create a basic store."""
    from apps.stores.models import Store
    import datetime
    store = Store.objects.create(
        name='Test Store',
        name_ar='متجر اختبار',
        phone='+201001234567',
        email='store@example.com',
        address='123 Test Street, Cairo',
        opening_time=datetime.time(8, 0),
        closing_time=datetime.time(22, 0),
        is_active=True,
        delivery_radius_km=10.0,
        minimum_order=30.0,
        delivery_fee=10.0,
    )
    return store


@pytest.fixture
def default_category(db):
    """Create a product category."""
    from apps.products.models import Category
    return Category.objects.create(
        name='Test Category',
        name_ar='فئة اختبار',
        is_active=True,
    )


@pytest.fixture
def default_product(db, default_store, default_category):
    """Create a basic product."""
    from apps.products.models import Product
    return Product.objects.create(
        store=default_store,
        category=default_category,
        name='Test Product',
        name_ar='منتج اختبار',
        sku='TST-001',
        price=50.00,
        is_active=True,
        is_available=True,
    )


@pytest.fixture
def default_cart(db, customer_user, default_store):
    """Create a cart for the customer."""
    from apps.cart.models import Cart
    cart, _ = Cart.objects.get_or_create(user=customer_user, store=default_store)
    return cart


@pytest.fixture
def default_cart_item(db, default_cart, default_product):
    """Create a cart item."""
    from apps.cart.models import CartItem
    return CartItem.objects.create(
        cart=default_cart,
        product=default_product,
        quantity=2,
        unit_price=default_product.price,
    )


@pytest.fixture
def default_address(db, customer_user):
    """Create a delivery address."""
    from apps.addresses.models import Address
    return Address.objects.create(
        user=customer_user,
        label='home',
        governorate='Cairo',
        city='Cairo',
        district='Maadi',
        street='Test Street',
        building='10',
        apartment='5',
        is_default=True,
        phone='+201001234567',
    )


@pytest.fixture
def default_payment_method(db):
    """Create a payment method."""
    from apps.payments.models import PaymentMethod
    return PaymentMethod.objects.create(
        name='Cash on Delivery',
        method_type='cod',
        is_active=True,
        display_order=1,
    )
