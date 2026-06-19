"""
Product admin
"""
from django.contrib import admin
from .models import Product, Category, ProductImage, Review

@admin.register(Category)
class CategoryAdmin(admin.ModelAdmin):
    list_display = ['name', 'parent', 'is_active', 'display_order']
    list_filter = ['is_active']

@admin.register(Product)
class ProductAdmin(admin.ModelAdmin):
    list_display = ['name', 'sku', 'store', 'price', 'is_active', 'is_featured']
    list_filter = ['is_active', 'is_featured', 'store']
    search_fields = ['name', 'sku', 'barcode']

@admin.register(ProductImage)
class ProductImageAdmin(admin.ModelAdmin):
    list_display = ['product', 'display_order']

@admin.register(Review)
class ReviewAdmin(admin.ModelAdmin):
    list_display = ['product', 'user', 'rating', 'is_approved']
    list_filter = ['rating', 'is_approved']
