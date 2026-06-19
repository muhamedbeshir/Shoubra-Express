"""
Product selectors
"""
from django.db.models import Q, Avg
from .models import Product, Category

def get_active_products(store=None, category=None, search=None):
    """Get active products with filters"""
    queryset = Product.objects.filter(is_active=True, is_deleted=False)
    if store:
        queryset = queryset.filter(store=store)
    if category:
        queryset = queryset.filter(category=category)
    if search:
        queryset = queryset.filter(Q(name__icontains=search) | Q(description__icontains=search))
    return queryset

def get_product_by_id(product_id):
    """Get product by ID"""
    return Product.objects.get(id=product_id, is_deleted=False)

def get_categories(parent=None, is_active=True):
    """Get categories"""
    queryset = Category.objects.filter(is_deleted=False)
    if parent is not None:
        queryset = queryset.filter(parent=parent)
    if is_active is not None:
        queryset = queryset.filter(is_active=is_active)
    return queryset

def get_featured_products(store=None, limit=10):
    """Get featured products"""
    queryset = Product.objects.filter(is_active=True, is_featured=True, is_deleted=False)
    if store:
        queryset = queryset.filter(store=store)
    return queryset[:limit]

def get_product_reviews(product):
    """Get approved reviews for product"""
    return product.reviews.filter(is_approved=True, is_deleted=False)

def get_product_average_rating(product):
    """Get average rating for product"""
    result = product.reviews.filter(is_approved=True, is_deleted=False).aggregate(avg=Avg('rating'))
    return result['avg'] or 0
