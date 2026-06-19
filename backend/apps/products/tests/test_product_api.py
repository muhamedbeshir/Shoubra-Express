"""
Tests for products API endpoints.
"""
import pytest
from django.urls import reverse
from rest_framework import status


class TestProductList:
    """Test product listing and filtering."""

    def test_product_list(self, api_client, default_product):
        """List all active products."""
        url = reverse('product-list')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_product_detail(self, api_client, default_product):
        """Get a single product by ID."""
        url = reverse('product-detail', kwargs={'id': default_product.id})
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert response.data['name'] == default_product.name

    def test_product_detail_not_found(self, db, api_client):
        """Get a non-existent product returns 404."""
        url = reverse('product-detail', kwargs={'id': '00000000-0000-0000-0000-000000000000'})
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_404_NOT_FOUND

    def test_product_filter_by_store(self, api_client, default_product, default_store):
        """Filter products by store ID."""
        url = reverse('product-list')
        response = api_client.get(url, {'store': str(default_store.id)}, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_product_filter_by_category(self, api_client, default_product, default_category):
        """Filter products by category ID."""
        url = reverse('product-list')
        response = api_client.get(url, {'category': str(default_category.id)}, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_product_search(self, api_client, default_product):
        """Search products by name."""
        url = reverse('product-list')
        response = api_client.get(url, {'search': 'Test Product'}, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_product_search_no_results(self, db, api_client):
        """Search with non-matching term returns empty."""
        url = reverse('product-list')
        response = api_client.get(url, {'search': 'NonexistentXYZ'}, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) == 0


class TestProductCreate:
    """Test product creation (admin only)."""

    def test_create_product_as_admin(self, admin_client, default_store, default_category):
        """Admin can create a product."""
        url = reverse('product-create')
        data = {
            'store': str(default_store.id),
            'category': str(default_category.id),
            'name': 'New Product',
            'name_ar': 'منتج جديد',
            'sku': 'NEW-SKU-001',
            'price': '99.99',
        }
        response = admin_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_201_CREATED
        assert response.data['name'] == 'New Product'

    def test_create_product_unauthenticated(self, api_client, default_store):
        """Unauthenticated user cannot create a product."""
        url = reverse('product-create')
        data = {
            'store': str(default_store.id),
            'name': 'Unauthorized Product',
            'sku': 'UNAUTH-001',
            'price': '50.00',
        }
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED


class TestCategories:
    """Test category endpoints."""

    def test_category_list(self, api_client, default_category):
        """List all active categories."""
        url = reverse('category-list')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data['results']) >= 1

    def test_category_hierarchy(self, api_client, default_category):
        """Category list includes children structure."""
        from apps.products.models import Category
        Category.objects.create(
            name='Child Category',
            name_ar='فئة فرعية',
            parent=default_category,
            is_active=True,
        )
        url = reverse('category-list')
        response = api_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        categories = response.data['results']
        parent_found = any(
            cat['id'] == str(default_category.id) and len(cat.get('children', [])) > 0
            for cat in categories
        )
        assert parent_found


class TestReviews:
    """Test product reviews."""

    def test_create_review(self, auth_client, default_product):
        """Authenticated user can create a review."""
        url = reverse('product-reviews', kwargs={'product_id': default_product.id})
        data = {
            'rating': 5,
            'title': 'Great product!',
            'comment': 'Really loved this product.',
        }
        response = auth_client.post(url, data, format='json')
        if response.status_code != status.HTTP_201_CREATED:
            pytest.fail(f"Expected 201, got {response.status_code}: {response.data}")
        assert response.data['rating'] == 5

    def test_create_review_unauthenticated(self, api_client, default_product, db):
        """Unauthenticated user cannot create a review."""
        url = reverse('product-reviews', kwargs={'product_id': default_product.id})
        data = {'rating': 5, 'comment': 'Great!'}
        response = api_client.post(url, data, format='json')
        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_create_review_duplicate(self, auth_client, default_product):
        """User cannot create duplicate review for same product."""
        url = reverse('product-reviews', kwargs={'product_id': default_product.id})
        data = {'rating': 4, 'comment': 'Nice.'}
        response1 = auth_client.post(url, data, format='json')
        if response1.status_code != status.HTTP_201_CREATED:
            pytest.fail(f"First review failed: got {response1.status_code}: {response1.data}")

        response2 = auth_client.post(url, data, format='json')
        assert response2.status_code == status.HTTP_400_BAD_REQUEST

    def test_list_reviews(self, auth_client, default_product, customer_user):
        """List reviews for a product."""
        from apps.products.models import Review
        Review.objects.create(
            product=default_product,
            user=customer_user,
            rating=4,
            title='Nice',
            comment='Good product',
            is_approved=True,
        )
        url = reverse('product-reviews', kwargs={'product_id': default_product.id})
        response = auth_client.get(url, format='json')
        assert response.status_code == status.HTTP_200_OK
        assert len(response.data) >= 1
