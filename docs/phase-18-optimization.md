# Phase 18: Optimization

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 18 — Performance Optimization
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Database Query Optimization](#2-database-query-optimization)
3. [Caching Strategy](#3-caching-strategy)
4. [API Response Optimization](#4-api-response-optimization)
5. [Flutter App Performance](#5-flutter-app-performance)
6. [Image Optimization](#6-image-optimization)
7. [Lazy Loading](#7-lazy-loading)
8. [Pagination Strategy](#8-pagination-strategy)
9. [N+1 Query Prevention](#9-n1-query-prevention)

---

## 1. Overview

Performance optimization focuses on three areas: **database queries**, **API response times**, and **mobile app performance**. The goal is to keep API responses under 200ms (p95) and Flutter app UI frames under 16ms.

### Performance Targets

| Metric | Current Target | Measurement |
|--------|---------------|-------------|
| API p95 response time | < 200ms | New Relic / Sentry |
| Database query time | < 50ms | pg_stat_statements |
| Cache hit rate | > 80% | Redis INFO |
| Page load (Flutter) | < 2s | Firebase Performance |
| App size (Android) | < 30MB | Play Console |
| 60 FPS frame budget | > 99% | Flutter DevTools |

---

## 2. Database Query Optimization

### 2.1 Index Strategy

**Composite indexes** are the single most impactful optimization. All common query patterns are covered:

```sql
-- Order queries
CREATE INDEX idx_orders_user_status ON orders_order (user_id, status);
CREATE INDEX idx_orders_store_status ON orders_order (store_id, status);
CREATE INDEX idx_orders_driver_status ON orders_order (driver_id, status);
CREATE INDEX idx_orders_created_date ON orders_order (created_at);

-- Product queries
CREATE INDEX idx_products_store_active ON products_product (store_id, is_active);
CREATE INDEX idx_products_category_active ON products_product (category_id, is_active);
CREATE INDEX idx_products_search ON products_product USING gin (name gin_trgm_ops);

-- Partial indexes for common filters
CREATE INDEX idx_active_orders ON orders_order (store_id) WHERE status NOT IN ('delivered', 'cancelled');
CREATE INDEX idx_low_stock ON inventory_stock USING btree (quantity) WHERE quantity <= low_stock_threshold;
CREATE INDEX idx_unread_notifications ON notifications_notification (user_id, created_at) WHERE is_read = FALSE;
```

### 2.2 Query Optimization Techniques

```python
# ✅ Use select_related for FK relationships
Order.objects.select_related('user', 'store', 'driver')

# ✅ Use prefetch_related for reverse FK/M2M
Store.objects.prefetch_related('products', 'employees')

# ✅ Use only()/defer() to limit columns
Product.objects.only('id', 'name', 'price', 'main_image')

# ✅ Use values()/values_list() for read-only data
Order.objects.filter(status='delivered').values('id', 'total_amount')

# ✅ Use bulk_create/bulk_update for batch operations
OrderItem.objects.bulk_create(order_items, batch_size=500)

# ❌ Avoid N+1 queries
# Bad:
for order in Order.objects.all():
    print(order.user.email)  # N queries!

# Good:
for order in Order.objects.select_related('user').all():
    print(order.user.email)  # 1 query
```

### 2.3 PostgreSQL Tuning

```ini
# postgresql.conf optimizations
shared_buffers = 256MB          # 25% of RAM
effective_cache_size = 1GB      # 50% of RAM
work_mem = 16MB                 # Per-operation sort memory
maintenance_work_mem = 64MB     # For VACUUM, CREATE INDEX
random_page_cost = 1.1          # SSD optimization
effective_io_concurrency = 200  # SSD concurrent IO
wal_buffers = 16MB
max_connections = 50            # App-managed connection pool
```

---

## 3. Caching Strategy

### 3.1 Redis Cache Layers

| Layer | Cache Key Pattern | TTL | Data |
|-------|------------------|-----|------|
| Category tree | `categories:tree` | 1 hour | Hierarchical categories |
| Store details | `store:{id}` | 15 min | Store info + status |
| Product list | `products:{store}:{filter}` | 5 min | Product list pages |
| Product detail | `product:{id}` | 10 min | Single product details |
| User session | `session:{user_id}` | 30 days | Auth token data |
| Rate limit | `ratelimit:{ip}:{endpoint}` | Variable | Request counters |
| API responses | `api:{path}:{params}` | 2 min | Full API response |

### 3.2 Caching Implementation

```python
from django.core.cache import cache

def get_cached_categories():
    """Cache category tree for 1 hour"""
    cache_key = 'categories:tree'
    categories = cache.get(cache_key)
    
    if categories is None:
        categories = get_category_tree()
        cache.set(cache_key, categories, 3600)  # 1 hour
    
    return categories

def get_cached_product(product_id):
    """Cache product with automatic invalidation"""
    cache_key = f'product:{product_id}'
    product = cache.get(cache_key)
    
    if product is None:
        product = Product.objects.select_related(
            'store', 'category'
        ).prefetch_related('images').get(id=product_id)
        cache.set(cache_key, product, 600)  # 10 min
    
    return product

# Signal-based cache invalidation
@receiver(post_save, sender=Product)
def invalidate_product_cache(sender, instance, **kwargs):
    cache.delete(f'product:{instance.id}')
    cache.delete_pattern('products:*')
```

### 3.3 Cache Decorator

```python
from functools import wraps
from django.core.cache import cache

def cached(ttl=300, key_prefix=None):
    """Decorator for caching function results"""
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            # Build cache key from function name + args
            if key_prefix:
                cache_key = f"{key_prefix}:{hash(args)}:{hash(frozenset(kwargs.items()))}"
            else:
                cache_key = f"{func.__name__}:{hash(args)}:{hash(frozenset(kwargs.items()))}"
            
            result = cache.get(cache_key)
            if result is None:
                result = func(*args, **kwargs)
                cache.set(cache_key, result, ttl)
            return result
        return wrapper
    return decorator

# Usage
@cached(ttl=300, key_prefix='category')
def get_category_products(category_id, page=1):
    return Product.objects.filter(category_id=category_id, is_active=True)
```

---

## 4. API Response Optimization

### 4.1 Response Compression

```python
# Nginx gzip (already configured)
gzip on;
gzip_comp_level 6;
gzip_types application/json application/javascript text/plain text/css;
```

### 4.2 Selective Field Returns

```python
# Dynamic fields via query params
class ProductSerializer(serializers.ModelSerializer):
    class Meta:
        model = Product
        fields = '__all__'

class ProductListSerializer(serializers.ModelSerializer):
    """Lightweight serializer for list views"""
    class Meta:
        model = Product
        fields = ['id', 'name', 'name_ar', 'price', 'main_image', 'unit_type', 'is_on_sale']
```

### 4.3 API Response Times

| Endpoint Type | Current | Target | Strategy |
|--------------|---------|--------|----------|
| Home page | 800ms | < 150ms | Cache all sections |
| Product list | 300ms | < 100ms | Cached + paginated |
| Product detail | 200ms | < 80ms | Cached |
| Order creation | 500ms | < 300ms | Async inventory check |
| Cart operations | 150ms | < 50ms | In-memory cart |

### 4.4 Pagination Meta

```json
{
    "success": true,
    "data": [...],
    "meta": {
        "page": 1,
        "page_size": 20,
        "total": 1542,
        "total_pages": 78,
        "has_next": true,
        "has_previous": false
    }
}
```

---

## 5. Flutter App Performance

### 5.1 Build Optimization

```yaml
# pubspec.yaml - avoid unnecessary dependencies
dependencies:
  flutter:
    sdk: flutter
  
  # Core
  flutter_riverpod: ^2.5.0
  go_router: ^14.0.0
  dio: ^5.4.0
  
  # Only what's needed
  cached_network_image: ^3.3.0
  shimmer: ^3.0.0
  flutter_svg: ^2.0.0
  
dev_dependencies:
  flutter_test:
    sdk: flutter
  build_runner: ^2.4.0
  freezed: ^2.4.0
```

### 5.2 Performance Best Practices

```dart
// ✅ Use const widgets where possible
const SizedBox(height: 16);
const Icon(Icons.shopping_cart);

// ✅ Use ListView.builder for long lists
ListView.builder(
  itemCount: products.length,
  itemBuilder: (context, index) => ProductCard(product: products[index]),
);

// ✅ Use cacheNetworkImage with caching
CachedNetworkImage(
  imageUrl: product.mainImage,
  placeholder: (_, __) => Shimmer(...),
  errorWidget: (_, __, ___) => Icon(Icons.error),
);

// ✅ Minimize widget rebuilds with select()
final cartCount = ref.watch(cartProvider.select((state) => state.items.length));

// ❌ Avoid rebuilding entire screen on every state change
// Bad:
final cartState = ref.watch(cartProvider); // Rebuilds on any cart change

// Good:
final cartTotal = ref.watch(cartProvider.select((state) => state.total));
```

### 5.3 Image Loading Strategy

```dart
// Thumbnail for lists, full for detail
class ProductImage extends StatelessWidget {
  final String imageUrl;
  final ImageSize size;
  
  @override
  Widget build(BuildContext context) {
    final url = size == ImageSize.thumbnail
        ? '${imageUrl}?w=150&h=150&fit=cover'  // Thumbnail
        : imageUrl;  // Full resolution
    
    return CachedNetworkImage(
      imageUrl: url,
      cacheKey: url,
      fadeInDuration: Duration(milliseconds: 200),
    );
  }
}
```

---

## 6. Image Optimization

### 6.1 Server-Side Processing

```python
from PIL import Image
from io import BytesIO
from django.core.files.base import ContentFile

def process_product_image(uploaded_file):
    """Process and resize uploaded image"""
    img = Image.open(uploaded_file)
    
    # Convert to RGB if necessary
    if img.mode in ('RGBA', 'P'):
        img = img.convert('RGB')
    
    sizes = {
        'thumbnail': (150, 150),   # List views
        'medium': (400, 400),      # Product detail
        'large': (800, 800),       # Full screen
        'original': (1200, 1200),  # Max display
    }
    
    versions = {}
    for name, size in sizes.items():
        resized = img.copy()
        resized.thumbnail(size, Image.LANCZOS)
        
        buffer = BytesIO()
        resized.save(buffer, format='JPEG', quality=85, optimize=True)
        versions[name] = ContentFile(buffer.getvalue())
    
    return versions
```

### 6.2 Image Delivery

- **Format**: WebP for modern browsers, JPEG fallback
- **CDN**: CloudFront/Cloudflare CDN for all media
- **Lazy loading**: Intersection Observer on web, `Image.network` loading on mobile
- **Preloading**: Preload hero images, banner images on splash

---

## 7. Lazy Loading

### 7.1 Backend Lazy Loading

```python
# Defer loading of expensive related data until needed
class ProductQuerySet(models.QuerySet):
    def with_inventory(self):
        return self.select_related('inventory')
    
    def with_images(self):
        return self.prefetch_related('images')
    
    def with_reviews_summary(self):
        return self.annotate(
            avg_rating=Avg('reviews__rating'),
            review_count=Count('reviews')
        )
```

### 7.2 Flutter Lazy Loading

```dart
// Infinite scroll pagination
class ProductList extends ConsumerStatefulWidget {
  @override
  ConsumerState<ProductList> createState() => _ProductListState();
}

class _ProductListState extends ConsumerState<ProductList> {
  final _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }
  
  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(productListProvider.notifier).loadNextPage();
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productListProvider);
    
    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200) {
          ref.read(productListProvider.notifier).loadNextPage();
        }
        return false;
      },
      child: ListView.builder(
        controller: _scrollController,
        itemCount: products.length + 1,
        itemBuilder: (context, index) {
          if (index >= products.length) {
            return const Center(child: CircularProgressIndicator());
          }
          return ProductCard(product: products[index]);
        },
      ),
    );
  }
}
```

---

## 8. Pagination Strategy

### 8.1 Cursor vs Page Pagination

| Type | Backend | Flutter | Use Case |
|------|---------|---------|----------|
| Page-based | DRF `PageNumberPagination` | Simple | Admin dashboards |
| Cursor-based | Custom cursor pagination | Infinite scroll | Product lists, orders |

### 8.2 Backend Implementation

```python
# Cursor-based pagination for infinite scroll
from rest_framework.pagination import CursorPagination

class ProductCursorPagination(CursorPagination):
    page_size = 20
    ordering = '-created_at'
    cursor_query_param = 'cursor'
    
class OrderCursorPagination(CursorPagination):
    page_size = 10
    ordering = '-created_at'
```

---

## 9. N+1 Query Prevention

### 9.1 Detection

```python
# Enable Django query logging in dev
LOGGING = {
    'loggers': {
        'django.db.backends': {
            'level': 'DEBUG',
        },
    },
}

# Use django-debug-toolbar in development
INSTALLED_APPS += ['debug_toolbar']
MIDDLEWARE = ['debug_toolbar.middleware.DebugToolbarMiddleware'] + MIDDLEWARE
```

### 9.2 Common Patterns & Fixes

```python
# ❌ N+1: Loading related data in loop
orders = Order.objects.all()
for order in orders:
    print(order.user.email)  # Hits DB for each order!

# ✅ Fix: Use select_related
orders = Order.objects.select_related('user').all()

# ❌ N+1: Reverse FK in loop
stores = Store.objects.all()
for store in stores:
    products = store.products.all()  # Hits DB for each store!

# ✅ Fix: Use prefetch_related
stores = Store.objects.prefetch_related('products').all()

# ❌ N+1: Conditional related data
orders = Order.objects.all()
for order in orders:
    if order.status == 'delivered':
        print(order.driver.name)  # Hits DB only for delivered

# ✅ Fix: Conditional prefetch
from django.db.models import Prefetch
orders = Order.objects.prefetch_related(
    Prefetch('driver', queryset=Driver.objects.only('name'))
).all()

# ✅ Fix 2: Use subqueries
from django.db.models import Subquery, OuterRef
orders = Order.objects.annotate(
    driver_name=Subquery(
        Driver.objects.filter(id=OuterRef('driver_id')).values('name')[:1]
    )
)
```

### 9.3 Automated Detection in CI

```yaml
# Use nplusone library to detect N+1 in tests
# backend/requirements/dev.in
nplusone>=1.0,<1.1

# pytest.ini
addopts = --nplusone --nplusone-ignore=...
```

---

## Related Documents

- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 17: Testing](/docs/phase-17-testing.md)
- [Phase 19: Deployment](/docs/phase-19-deployment.md)
