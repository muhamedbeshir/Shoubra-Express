"""
Product serializers
"""
from rest_framework import serializers
from .models import Product, Category, ProductImage, Review

class CategorySerializer(serializers.ModelSerializer):
    children = serializers.SerializerMethodField()
    
    class Meta:
        model = Category
        fields = ['id', 'name', 'name_ar', 'description', 'image', 'parent', 'display_order', 'children']
    
    def get_children(self, obj):
        children = obj.children.filter(is_active=True, is_deleted=False)
        return CategorySerializer(children, many=True).data

class ProductImageSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProductImage
        fields = ['id', 'image', 'alt_text', 'display_order']

class ProductSerializer(serializers.ModelSerializer):
    images = ProductImageSerializer(many=True, read_only=True)
    discount_percentage = serializers.ReadOnlyField()
    is_on_sale = serializers.ReadOnlyField()
    category_name = serializers.CharField(source='category.name', read_only=True)
    
    class Meta:
        model = Product
        fields = [
            'id', 'store', 'category', 'category_name', 'name', 'name_ar',
            'description', 'description_ar', 'sku', 'barcode', 'price',
            'compare_at_price', 'unit_type', 'unit_value', 'weight',
            'is_active', 'is_featured', 'main_image', 'images',
            'discount_percentage', 'is_on_sale', 'created_at'
        ]
        read_only_fields = ['id', 'created_at']

class ProductListSerializer(serializers.ModelSerializer):
    discount_percentage = serializers.ReadOnlyField()
    
    class Meta:
        model = Product
        fields = ['id', 'name', 'name_ar', 'price', 'compare_at_price', 'main_image', 'discount_percentage', 'sku']

class ReviewSerializer(serializers.ModelSerializer):
    user_name = serializers.CharField(source='user.full_name', read_only=True)
    
    class Meta:
        model = Review
        fields = ['id', 'product', 'user', 'user_name', 'rating', 'title', 'comment', 'is_verified', 'created_at']
        read_only_fields = ['id', 'user', 'product', 'created_at']
