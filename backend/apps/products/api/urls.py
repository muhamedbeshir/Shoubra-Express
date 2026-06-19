"""
Product API URLs
"""
from django.urls import path
from .views import ProductListView, ProductDetailView, ProductCreateView, CategoryListView, ProductReviewsView

urlpatterns = [
    path('', ProductListView.as_view(), name='product-list'),
    path('create/', ProductCreateView.as_view(), name='product-create'),
    path('categories/', CategoryListView.as_view(), name='category-list'),
    path('<uuid:id>/', ProductDetailView.as_view(), name='product-detail'),
    path('<uuid:product_id>/reviews/', ProductReviewsView.as_view(), name='product-reviews'),
]
