# Phase 7: Product Management

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 7 — Product Management System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Category Hierarchy](#2-category-hierarchy)
3. [Product CRUD](#3-product-crud)
4. [Product Images](#4-product-images)
5. [Inventory/Stock Management](#5-inventorystock-management)
6. [Stock Movements](#6-stock-movements)
7. [Low Stock Alerts](#7-low-stock-alerts)
8. [Reviews & Ratings](#8-reviews--ratings)
9. [Bulk Operations](#9-bulk-operations)
10. [API Endpoints Reference](#10-api-endpoints-reference)

---

## 1. Overview

The Product Management system handles the complete product lifecycle — from category definition and product creation through inventory tracking and customer reviews. It supports Arabic/English bilingual content, multiple unit types, and comprehensive stock management.

### Core Models

| Model | App | Purpose |
|-------|-----|---------|
| `Category` | products | Hierarchical product categories |
| `Product` | products | Product entity with pricing, metadata |
| `ProductImage` | products | Gallery images |
| `Review` | products | Customer ratings & reviews |
| `InventoryStock` | inventory | Current stock levels |
| `StockMovement` | inventory | Stock change log |
| `InventoryAlert` | inventory | Low stock notifications |

---

## 2. Category Hierarchy

### 2.1 Self-Referential Structure

Categories support **unlimited nesting** via a self-referential foreign key:

```python
class Category(BaseModel):
    name = models.CharField(max_length=200)
    name_ar = models.CharField(max_length=200, blank=True)
    description = models.TextField(blank=True)
    description_ar = models.TextField(blank=True)
    parent = models.ForeignKey(
        'self', on_delete=models.CASCADE, 
        null=True, blank=True, related_name='children'
    )
    image = models.ImageField(upload_to='categories/', null=True, blank=True)
    is_active = models.BooleanField(default=True)
    display_order = models.IntegerField(default=0)
    
    class Meta:
        verbose_name_plural = 'categories'
        ordering = ['display_order', 'name']
```

### 2.2 Example Hierarchy

```
Root Categories
├── Vegetables & Fruits
│   ├── Fresh Vegetables
│   │   ├── Leafy Greens
│   │   ├── Root Vegetables
│   │   └── Tomatoes & Cucumbers
│   └── Fresh Fruits
│       ├── Citrus
│       ├── Tropical
│       └── Berries
├── Dairy & Eggs
├── Meat & Poultry
├── Beverages
│   ├── Soft Drinks
│   ├── Juices
│   └── Water
└── Snacks
    ├── Chips & Crisps
    ├── Chocolate & Candy
    └── Nuts & Seeds
```

### 2.3 Category Tree API

```python
def get_category_tree(parent=None):
    """Return hierarchical category tree"""
    categories = Category.objects.filter(parent=parent, is_active=True)
    return [
        {
            'id': cat.id,
            'name': cat.name,
            'name_ar': cat.name_ar,
            'children': get_category_tree(cat),
            'product_count': cat.products.filter(is_active=True).count()
        }
        for cat in categories
    ]
```

---

## 3. Product CRUD

### 3.1 Product Model

```python
class Product(BaseModel):
    class UnitType(models.TextChoices):
        PIECE = 'piece', 'Piece'
        KG = 'kg', 'Kilogram'
        GRAM = 'gram', 'Gram'
        LITER = 'liter', 'Liter'
        ML = 'ml', 'Milliliter'
        DOZEN = 'dozen', 'Dozen'
    
    store = models.ForeignKey('stores.Store', on_delete=models.CASCADE, related_name='products')
    category = models.ForeignKey(Category, on_delete=models.SET_NULL, null=True, blank=True, related_name='products')
    name = models.CharField(max_length=200)
    name_ar = models.CharField(max_length=200, blank=True)
    description = models.TextField(blank=True)
    description_ar = models.TextField(blank=True)
    sku = models.CharField(max_length=50, unique=True)
    barcode = models.CharField(max_length=50, null=True, blank=True)
    
    price = models.DecimalField(max_digits=10, decimal_places=2)
    compare_at_price = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    cost_price = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    
    unit_type = models.CharField(max_length=20, choices=UnitType.choices, default=UnitType.PIECE)
    unit_value = models.DecimalField(max_digits=10, decimal_places=2, default=1)
    weight = models.DecimalField(max_digits=10, decimal_places=3, null=True, blank=True)
    
    is_active = models.BooleanField(default=True)
    is_featured = models.BooleanField(default=False)
    is_available = models.BooleanField(default=True)
    
    main_image = models.ImageField(upload_to='products/main/', null=True, blank=True)
    metadata = models.JSONField(default=dict, blank=True)
    views_count = models.IntegerField(default=0)
    orders_count = models.IntegerField(default=0)
```

### 3.2 Computed Properties

| Property | Formula | Purpose |
|----------|---------|---------|
| `discount_percentage` | `(compare_at_price - price) / compare_at_price × 100` | Sale badge |
| `is_on_sale` | `discount_percentage > 0` | Sale flag |
| `average_rating` | `avg(reviews.rating)` | Star display |
| `review_count` | `count(reviews)` | Review count |
| `stock_quantity` | `inventory.quantity` | Stock display |

### 3.3 Product Filtering

```python
class ProductFilter(django_filters.FilterSet):
    min_price = django_filters.NumberFilter(field_name='price', lookup_expr='gte')
    max_price = django_filters.NumberFilter(field_name='price', lookup_expr='lte')
    category = django_filters.UUIDFilter(field_name='category_id')
    on_sale = django_filters.BooleanFilter(method='filter_on_sale')
    is_featured = django_filters.BooleanFilter()
    search = django_filters.CharFilter(method='filter_search')
    
    class Meta:
        model = Product
        fields = ['store', 'category', 'is_active', 'is_featured', 'unit_type']
    
    def filter_on_sale(self, queryset, name, value):
        if value:
            return queryset.filter(compare_at_price__gt=F('price'))
        return queryset
    
    def filter_search(self, queryset, name, value):
        return queryset.filter(
            Q(name__icontains=value) | 
            Q(name_ar__contains=value) |
            Q(description__icontains=value) |
            Q(sku__icontains=value)
        )
```

### 3.4 Product Creation Service

```python
@transaction.atomic
def create_product(data, images=None):
    """Create product with initial stock and images"""
    # Create product
    product = Product.objects.create(**data)
    
    # Create initial inventory
    InventoryStock.objects.create(product=product, quantity=0)
    
    # Process images
    if images:
        for idx, image in enumerate(images):
            ProductImage.objects.create(
                product=product,
                image=image,
                display_order=idx
            )
        # Set first image as main
        product.main_image = images[0]
        product.save(update_fields=['main_image'])
    
    return product
```

---

## 4. Product Images

### 4.1 Image Model

```python
class ProductImage(BaseModel):
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name='images')
    image = models.ImageField(upload_to='products/')
    alt_text = models.CharField(max_length=200, blank=True)
    display_order = models.IntegerField(default=0)
    
    class Meta:
        ordering = ['display_order']
```

### 4.2 Image Upload Flow

1. **Upload**: Images uploaded via multipart form or base64 JSON
2. **Processing**: Image resized to 3 variants (thumbnail 150×150, medium 400×400, full 1200×1200)
3. **Storage**: Stored in S3/MinIO with CDN prefix
4. **Main Image**: First image in gallery set as `main_image`

### 4.3 Image Optimization

```python
# In-celery task for image processing
@shared_task
def process_product_image(image_id):
    from PIL import Image
    from io import BytesIO
    
    image = ProductImage.objects.get(id=image_id)
    
    # Create thumbnail
    thumbnail = create_thumbnail(image.image, 150, 150)
    # Create medium
    medium = create_thumbnail(image.image, 400, 400)
    # Create full
    full = create_thumbnail(image.image, 1200, 1200)
    
    # Store with suffixes
    image.image = full
    image.thumbnail = thumbnail
    image.medium = medium
    image.save()
```

---

## 5. Inventory/Stock Management

### 5.1 Inventory Model

```python
class InventoryStock(BaseModel):
    product = models.OneToOneField(Product, on_delete=models.CASCADE, related_name='inventory')
    quantity = models.DecimalField(max_digits=12, decimal_places=3, default=0)
    reserved_quantity = models.DecimalField(max_digits=12, decimal_places=3, default=0)
    low_stock_threshold = models.DecimalField(max_digits=12, decimal_places=3, default=10)
    reorder_point = models.DecimalField(max_digits=12, decimal_places=3, null=True, blank=True)
    warehouse_location = models.CharField(max_length=100, blank=True)
    
    @property
    def available_quantity(self):
        return self.quantity - self.reserved_quantity
    
    @property
    def is_low_stock(self):
        return self.available_quantity <= self.low_stock_threshold
    
    @property
    def is_out_of_stock(self):
        return self.available_quantity <= 0
```

### 5.2 Stock Availability

Stock availability is computed as: `available = on_hand - reserved`

- `on_hand`: Physical stock in warehouse
- `reserved`: Items in confirmed/preparing/ready orders (not yet picked)
- `available`: Can be ordered now

---

## 6. Stock Movements

### 6.1 Movement Types

| Type | Sign | Description |
|------|------|-------------|
| `in` | + | Stock received from supplier |
| `out` | - | Stock removed (damage, expired) |
| `adjustment` | +/- | Inventory count correction |
| `return` | + | Customer/order return |
| `order` | - | Reserved for customer order |

### 6.2 Stock Movement Model

```python
class StockMovement(BaseModel):
    class MovementType(models.TextChoices):
        IN = 'in', 'Stock In'
        OUT = 'out', 'Stock Out'
        ADJUSTMENT = 'adjustment', 'Adjustment'
        RETURN = 'return', 'Return'
        ORDER_RESERVATION = 'order_reservation', 'Order Reservation'
    
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name='stock_movements')
    movement_type = models.CharField(max_length=20, choices=MovementType.choices)
    quantity = models.DecimalField(max_digits=12, decimal_places=3)
    reference_type = models.CharField(max_length=50, blank=True)
    reference_id = models.CharField(max_length=100, blank=True)
    notes = models.TextField(blank=True)
    created_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, blank=True)
```

### 6.3 Stock Adjustment Service

```python
@transaction.atomic
def adjust_stock(product, quantity, movement_type, notes="", user=None, reference=None):
    """Record stock movement and update balance"""
    inventory = product.inventory
    
    # Record movement
    movement = StockMovement.objects.create(
        product=product,
        movement_type=movement_type,
        quantity=quantity,
        notes=notes,
        created_by=user,
        reference_type=reference['type'] if reference else '',
        reference_id=reference['id'] if reference else '',
    )
    
    # Update inventory
    if movement_type in ('in', 'return'):
        inventory.quantity += quantity
    elif movement_type == 'out':
        inventory.quantity -= quantity
    elif movement_type == 'adjustment':
        inventory.quantity = quantity  # Absolute value
    elif movement_type == 'order_reservation':
        inventory.reserved_quantity += quantity
    
    inventory.save()
    
    # Check for low stock
    if inventory.is_low_stock:
        create_inventory_alert(product, 'low_stock', inventory)
    
    return movement
```

---

## 7. Low Stock Alerts

### 7.1 Alert Model

```python
class InventoryAlert(BaseModel):
    class AlertType(models.TextChoices):
        LOW_STOCK = 'low_stock', 'Low Stock'
        OUT_OF_STOCK = 'out_of_stock', 'Out of Stock'
        EXPIRING_SOON = 'expiring_soon', 'Expiring Soon'
    
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name='inventory_alerts')
    alert_type = models.CharField(max_length=30, choices=AlertType.choices)
    message = models.TextField()
    is_resolved = models.BooleanField(default=False)
    resolved_at = models.DateTimeField(null=True, blank=True)
```

### 7.2 Alert Trigger Conditions

1. **Low Stock**: When `available_quantity <= low_stock_threshold`
2. **Out of Stock**: When `available_quantity <= 0`
3. **Expiring Soon**: Products with expiry within 7 days (future)

### 7.3 Background Check Task

```python
@shared_task
def check_inventory_alerts():
    """Periodic task to check and create inventory alerts"""
    # Low stock
    low_stock = InventoryStock.objects.filter(
        quantity__lte=F('low_stock_threshold'),
        quantity__gt=0
    ).select_related('product')
    
    for stock in low_stock:
        create_inventory_alert(stock.product, 'low_stock', stock)
    
    # Out of stock
    out_of_stock = InventoryStock.objects.filter(quantity__lte=0)
    for stock in out_of_stock:
        create_inventory_alert(stock.product, 'out_of_stock', stock)
```

---

## 8. Reviews & Ratings

### 8.1 Review Model

```python
class Review(BaseModel):
    product = models.ForeignKey(Product, on_delete=models.CASCADE, related_name='reviews')
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='reviews')
    order = models.ForeignKey('orders.Order', on_delete=models.SET_NULL, null=True, blank=True)
    rating = models.IntegerField(choices=[(i, str(i)) for i in range(1, 6)])
    title = models.CharField(max_length=200, blank=True)
    comment = models.TextField(blank=True)
    is_approved = models.BooleanField(default=False)
    
    class Meta:
        unique_together = ['user', 'product']
        ordering = ['-created_at']
```

### 8.2 Rating Aggregation

```python
def update_product_rating(product_id):
    """Recalculate product average rating"""
    reviews = Review.objects.filter(product_id=product_id, is_approved=True)
    stats = reviews.aggregate(
        avg_rating=Avg('rating'),
        review_count=Count('id')
    )
    Product.objects.filter(id=product_id).update(
        average_rating=stats['avg_rating'] or 0,
        review_count=stats['review_count'] or 0
    )
```

### 8.3 Review Lifecycle

1. Customer can review only after order is **delivered**
2. One review per product per customer
3. Reviews are **not auto-approved** — admin must approve
4. Approved reviews affect product rating
5. Customer can edit their review within 7 days

---

## 9. Bulk Operations

### 9.1 Bulk Product Create

```python
@transaction.atomic
def bulk_create_products(products_data, store_id):
    """Create multiple products with inventory"""
    products = []
    for data in products_data:
        images = data.pop('images', [])
        product = Product.objects.create(store_id=store_id, **data)
        InventoryStock.objects.create(product=product, quantity=0)
        products.append(product)
    return products
```

### 9.2 Bulk Price Update

```python
@api_view(['POST'])
@permission_classes([IsAdmin | IsStoreEmployee])
def bulk_price_update(request):
    serializer = BulkPriceUpdateSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    products = Product.objects.filter(id__in=serializer.validated_data['product_ids'])
    
    for product in products:
        if serializer.validated_data['operation'] == 'percentage':
            product.price *= (1 + serializer.validated_data['value'] / 100)
        elif serializer.validated_data['operation'] == 'fixed':
            product.price += serializer.validated_data['value']
        product.save()
    
    return Response({'updated': products.count()})
```

---

## 10. API Endpoints Reference

### 10.1 Category Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/products/categories/` | Bearer | List categories (tree) |
| GET | `/api/v1/products/categories/{id}/` | Bearer | Category detail |
| POST | `/api/v1/products/categories/` | Admin/Store | Create category |
| PATCH | `/api/v1/products/categories/{id}/` | Admin/Store | Update category |
| DELETE | `/api/v1/products/categories/{id}/` | Admin | Delete category |

### 10.2 Product Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/products/` | Bearer | List products (filtered, paginated) |
| GET | `/api/v1/products/{id}/` | Bearer | Product detail with images |
| POST | `/api/v1/products/` | Admin/Store | Create product |
| PATCH | `/api/v1/products/{id}/` | Admin/Store | Update product |
| DELETE | `/api/v1/products/{id}/` | Admin/Store | Soft-delete product |
| POST | `/api/v1/products/bulk/` | Admin/Store | Bulk create products |
| POST | `/api/v1/products/bulk-price/` | Admin/Store | Bulk price update |

### 10.3 Product Images Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/products/{id}/images/` | Bearer | List product images |
| POST | `/api/v1/products/{id}/images/` | Admin/Store | Upload image |
| DELETE | `/api/v1/products/{id}/images/{img_id}/` | Admin/Store | Remove image |
| POST | `/api/v1/products/{id}/images/reorder/` | Admin/Store | Reorder images |

### 10.4 Inventory Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/inventory/` | Admin/Store | List inventory |
| GET | `/api/v1/inventory/{id}/` | Admin/Store | Product stock detail |
| POST | `/api/v1/inventory/adjust/` | Admin/Store | Adjust stock |
| GET | `/api/v1/inventory/movements/` | Admin/Store | Stock movement history |
| GET | `/api/v1/inventory/alerts/` | Admin/Store | List inventory alerts |

### 10.5 Review Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/products/{id}/reviews/` | Bearer | List product reviews |
| POST | `/api/v1/products/{id}/reviews/` | Customer | Create review |
| PATCH | `/api/v1/products/{id}/reviews/{rid}/` | Owner | Edit review |
| DELETE | `/api/v1/products/{id}/reviews/{rid}/` | Owner | Delete review |

### 10.6 Response Examples

**Product Detail:**

```json
GET /api/v1/products/{id}/
{
    "success": true,
    "data": {
        "id": "uuid-here",
        "name": "Fresh Tomato - 1kg",
        "name_ar": "طماطم طازجة - ١ كجم",
        "price": "25.00",
        "compare_at_price": "30.00",
        "discount_percentage": 16.67,
        "is_on_sale": true,
        "unit_type": "kg",
        "inventory": {
            "available_quantity": 150,
            "is_low_stock": false,
            "is_out_of_stock": false
        },
        "category": {
            "id": "uuid",
            "name": "Fresh Vegetables"
        },
        "images": [
            {"id": "uuid", "url": "https://cdn.example.com/...", "display_order": 0}
        ],
        "reviews": {
            "average_rating": 4.5,
            "total_count": 128
        }
    }
}
```

---

## Related Documents

- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 6: Store Management](/docs/phase-6-store-management.md)
- [Phase 8: Cart System](/docs/phase-8-cart-system.md)
- [Phase 17: Testing](/docs/phase-17-testing.md)
