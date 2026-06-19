"""
Product services
"""
from django.db import transaction
from .models import Product, ProductImage, Category

@transaction.atomic
def create_product(store, name, sku, price, category=None, **kwargs):
    """Create a new product"""
    return Product.objects.create(
        store=store,
        name=name,
        sku=sku,
        price=price,
        category=category,
        **kwargs
    )

@transaction.atomic
def update_product(product, **kwargs):
    """Update product"""
    for key, value in kwargs.items():
        if hasattr(product, key):
            setattr(product, key, value)
    product.save()
    return product

@transaction.atomic
def add_product_image(product, image, alt_text='', display_order=0):
    """Add image to product"""
    return ProductImage.objects.create(
        product=product,
        image=image,
        alt_text=alt_text,
        display_order=display_order
    )

@transaction.atomic
def create_category(name, parent=None, **kwargs):
    """Create category"""
    return Category.objects.create(name=name, parent=parent, **kwargs)
