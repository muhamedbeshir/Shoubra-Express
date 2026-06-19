# Phase 4: Backend Foundation

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 4 — Backend Foundation Implementation
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Project Structure](#1-project-structure)
2. [Clean Architecture Implementation](#2-clean-architecture-implementation)
3. [Settings Configuration](#3-settings-configuration)
4. [Core Components](#4-core-components)
5. [App Registration & URL Routing](#5-app-registration--url-routing)
6. [Swagger/OpenAPI Configuration](#6-swaggeropenapi-configuration)
7. [CORS, CSRF & Security Middleware](#7-cors-csrf--security-middleware)
8. [Error Handling](#8-error-handling)
9. [Logging Configuration](#9-logging-configuration)
10. [Management Commands](#10-management-commands)

---

## 1. Project Structure

The backend follows a **monorepo** pattern within `/backend/`:

```
backend/
├── config/                     # Django project configuration
│   ├── __init__.py
│   ├── settings/               # Environment-specific settings
│   │   ├── __init__.py
│   │   ├── common.py           # Shared settings
│   │   ├── dev.py              # Development overrides
│   │   ├── prod.py             # Production overrides
│   │   └── test.py             # Test overrides
│   ├── urls.py                 # Root URL configuration
│   ├── wsgi.py                 # WSGI entry point
│   └── asgi.py                 # ASGI entry point
│
├── core/                       # Shared infrastructure
│   ├── models.py               # BaseModel, TimestampModel
│   ├── permissions.py          # Role-based permissions
│   ├── pagination.py           # Custom pagination classes
│   ├── middleware.py            # StoreMode, AuditLog middleware
│   ├── exceptions.py           # Custom exception handling
│   ├── validators.py           # Phone, address validators
│   ├── maps/                   # Maps abstraction layer
│   │   ├── base.py             # MapsService interface
│   │   ├── openmaps.py         # OpenMaps provider
│   │   └── google.py           # Google Maps provider
│   ├── urls.py                 # Core app URLs
│   └── health_urls.py          # Health check endpoints
│
├── apps/                       # Django applications
│   ├── accounts/               # User & authentication
│   ├── addresses/              # Address management
│   ├── audit/                  # Audit logging
│   ├── cart/                   # Shopping cart
│   ├── cms/                    # Content management
│   ├── coupons/                # Discount coupons
│   ├── drivers/                # Driver management
│   ├── inventory/              # Stock & inventory
│   ├── notifications/          # Push & in-app notifications
│   ├── orders/                 # Order management
│   ├── payments/               # Payments & wallets
│   ├── products/               # Products & categories
│   ├── settings_app/           # Platform settings
│   └── stores/                 # Store management
│
├── requirements/               # Dependency files
│   ├── base.in                 # Production dependencies
│   └── dev.in                  # Development dependencies
│
├── Dockerfile                  # Production multi-stage build
├── Dockerfile.dev              # Development Dockerfile
├── Dockerfile.celery           # Celery worker Dockerfile
├── manage.py                   # Django management script
├── pytest.ini                  # Pytest configuration
└── pyproject.toml              # Python project metadata
```

---

## 2. Clean Architecture Implementation

### 2.1 Layering Pattern

Each Django app follows a strict **Clean Architecture** layering pattern, inspired by CQRS-lite:

```
┌─────────────────────────────────────────────┐
│                 API Layer                    │
│  urls.py → views.py (thin controllers)      │
├─────────────────────────────────────────────┤
│             Service Layer                    │
│  services.py (write operations, business)    │
├─────────────────────────────────────────────┤
│            Selector Layer                    │
│  selectors.py (read operations, queries)     │
├─────────────────────────────────────────────┤
│           Serializer Layer                   │
│  serializers.py (I/O contracts, validation)  │
├─────────────────────────────────────────────┤
│            Model Layer                       │
│  models.py (domain entities, ORM)            │
└─────────────────────────────────────────────┘
```

### 2.2 Layer Rules

| Layer | Responsibility | Can Import |
|-------|---------------|------------|
| `models.py` | Domain entities, fields, constraints | Django ORM, core models |
| `serializers.py` | Input/output validation, DRF serializers | Models, core |
| `selectors.py` | Read queries, filtering, prefetching | Models, core pagination |
| `services.py` | Business logic, state changes, transactions | Models, selectors, serializers |
| `api/views.py` | HTTP handling, request parsing, response | Services, selectors, serializers |
| `api/urls.py` | Route definitions | Views |
| `permissions.py` | App-specific access control | Core permissions |
| `constants.py` | Enums, choices, app constants | None |
| `exceptions.py` | App-specific error classes | None |
| `signals.py` | Domain event handlers | Services |
| `tasks.py` | Celery async tasks | Services |

**Enforcement:**
- Views **never** contain business logic
- Views validate input → call service/selector → return response
- Services are the **only** place that mutates state
- Selectors return querysets or plain objects, never raise validation errors
- Cross-app calls go through target app's selectors/services, not directly to models

### 2.3 Import Pattern

```python
# ✅ Correct: Cross-app call through service
from apps.products.services import get_product_by_id

# ❌ Incorrect: Direct model access from another app
from apps.products.models import Product
```

### 2.4 Service Pattern

```python
# apps/orders/services.py
from django.db import transaction
from apps.orders.selectors import get_order_by_id
from apps.products.services import update_stock

@transaction.atomic
def create_order_from_cart(user, cart, address_id):
    """Create order from cart with inventory locking"""
    # 1. Validate cart
    if not cart.items.exists():
        raise ValidationError("Cart is empty")
    
    # 2. Check inventory for all items
    for item in cart.items.all():
        check_stock_availability(item.product, item.quantity)
    
    # 3. Create order
    order = Order.objects.create(
        user=user,
        store=cart.store,
        address_id=address_id,
        subtotal=cart.subtotal,
        delivery_fee=cart.store.delivery_fee,
        total_amount=cart.total_with_delivery
    )
    
    # 4. Create order items (with price snapshots)
    for cart_item in cart.items.all():
        OrderItem.objects.create(
            order=order,
            product=cart_item.product,
            product_name=cart_item.product.name,
            product_name_ar=cart_item.product.name_ar,
            quantity=cart_item.quantity,
            unit_price=cart_item.unit_price,
            total_price=cart_item.total_price
        )
    
    # 5. Reserve inventory
    reserve_inventory(order)
    
    # 6. Mark cart as inactive
    cart.is_active = False
    cart.save()
    
    # 7. Create status log
    OrderStatusLog.objects.create(
        order=order,
        to_status='pending'
    )
    
    return order
```

### 2.5 Selector Pattern

```python
# apps/orders/selectors.py
from django.db.models import Q, Prefetch

def get_store_orders(store_id, status=None, page=1, page_size=20):
    """Get orders for a store with optional status filter"""
    queryset = Order.objects.filter(store_id=store_id)
    
    if status:
        queryset = queryset.filter(status=status)
    
    queryset = queryset.select_related('user', 'driver', 'address')
    queryset = queryset.prefetch_related(
        Prefetch('items', queryset=OrderItem.objects.all()),
        Prefetch('status_logs', queryset=OrderStatusLog.objects.order_by('-created_at'))
    )
    
    return queryset.order_by('-created_at')

def get_order_detail(order_id, user):
    """Get single order with all related data"""
    return Order.objects.filter(
        Q(id=order_id),
        Q(user=user) | Q(store__employees__user=user) | Q(driver__user=user)
    ).select_related(
        'user', 'store', 'driver', 'address', 'payment_method'
    ).prefetch_related(
        'items', 'status_logs'
    ).first()
```

---

## 3. Settings Configuration

### 3.1 Environment Settings Files

The project uses **three settings tiers**, all inheriting from `common.py`:

```
config/settings/
├── common.py    # Base settings shared across all environments
├── dev.py       # Development overrides (DEBUG=True, console email)
├── prod.py      # Production overrides (DEBUG=False, S3 storage)
└── test.py      # Test overrides (fast hasher, in-memory storage)
```

### 3.2 Common Settings (`common.py`)

```python
from pathlib import Path
from decouple import config

# Paths
BASE_DIR = Path(__file__).resolve().parent.parent

# Security
SECRET_KEY = config('SECRET_KEY', default='dev-secret-key')
DEBUG = config('DEBUG', default=True, cast=bool)
ALLOWED_HOSTS = config('ALLOWED_HOSTS', default='localhost,127.0.0.1').split(',')

# Database
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        'NAME': config('DB_NAME', default='shoubra_express'),
        'USER': config('DB_USER', default='shoubra'),
        'PASSWORD': config('DB_PASSWORD', default='shoubra'),
        'HOST': config('DB_HOST', default='localhost'),
        'PORT': config('DB_PORT', default='5432'),
    }
}

# Custom User Model
AUTH_USER_MODEL = 'accounts.User'

# Internationalization
LANGUAGE_CODE = 'ar'
TIME_ZONE = 'Africa/Cairo'
USE_I18N = True
USE_TZ = True
```

### 3.3 Development Settings (`dev.py`)

```python
from .common import *

DEBUG = True
EMAIL_BACKEND = 'django.core.mail.backends.console.EmailBackend'
DEFAULT_FILE_STORAGE = 'django.core.files.storage.FileSystemStorage'
CORS_ALLOW_ALL_ORIGINS = True
```

### 3.4 Production Settings (`prod.py`)

```python
from .common import *

DEBUG = False

# Security hardening
SECURE_BROWSER_XSS_FILTER = True
SECURE_CONTENT_TYPE_NOSNIFF = True
SECURE_SSL_REDIRECT = True
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
SECURE_HSTS_SECONDS = 31536000
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_HSTS_PRELOAD = True

# S3 Storage
DEFAULT_FILE_STORAGE = 'storages.backends.s3boto3.S3Boto3Storage'

# SMTP Email
EMAIL_BACKEND = 'django.core.mail.backends.smtp.EmailBackend'
```

### 3.5 Test Settings (`test.py`)

```python
from .common import *

DEBUG = False

# Fast password hashing for tests
PASSWORD_HASHERS = ['django.contrib.auth.hashers.MD5PasswordHasher']

# In-memory storage
DEFAULT_FILE_STORAGE = 'django.core.files.storage.InMemoryStorage'

# SQLite for faster tests (or keep PostgreSQL)
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': ':memory:',
    }
}
```

---

## 4. Core Components

### 4.1 BaseModel (`core/models.py`)

Provides shared fields for all domain models:

```python
class BaseModel(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    is_deleted = models.BooleanField(default=False)

    class Meta:
        abstract = True
        ordering = ['-created_at']

    def soft_delete(self):
        self.is_deleted = True
        self.save(update_fields=['is_deleted', 'updated_at'])
    
    def restore(self):
        self.is_deleted = False
        self.save(update_fields=['is_deleted', 'updated_at'])

class TimestampModel(models.Model):
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        abstract = True
```

### 4.2 Permission Classes (`core/permissions.py`)

| Permission Class | Description |
|-----------------|-------------|
| `IsAdmin` | Staff users only |
| `IsStoreEmployee` | Users with `store_employee` attribute |
| `IsDriver` | Users with `driver` attribute |
| `IsCustomer` | Regular customers (default role) |
| `IsOwnerOrAdmin` | Object owner or staff |
| `IsStoreOwnerOrEmployee` | Store employee/owner for specific store |
| `ReadOnly` | Safe methods only (GET, HEAD, OPTIONS) |

### 4.3 Middleware (`core/middleware.py`)

**StoreModeMiddleware:**
Injects `request.store_mode` (either `'single_store'` or `'multi_vendor'`) from `StoreMode` model on every request:

```python
class StoreModeMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        from apps.settings_app.services import get_current_store_mode
        request.store_mode = get_current_store_mode()
        return self.get_response(request)
```

**AuditLogMiddleware:**
Automatically logs create/update/delete operations via API:

```python
class AuditLogMiddleware:
    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        response = self.get_response(request)
        if request.method in ('POST', 'PUT', 'PATCH', 'DELETE'):
            # Log to audit table asynchronously
            log_audit_entry(request, response)
        return response
```

### 4.4 Pagination (`core/pagination.py`)

| Class | Page Size | Max | Use Case |
|-------|-----------|-----|----------|
| `StandardResultsSetPagination` | 20 | 100 | Default API endpoints |
| `LargeResultsSetPagination` | 100 | 1000 | Admin exports, reports |
| `SmallResultsSetPagination` | 10 | 50 | Search results, recommendations |

### 4.5 Validators (`core/validators.py`)

```python
from django.core.exceptions import ValidationError
import re

def validate_egyptian_phone(value):
    """Validate Egyptian phone numbers"""
    pattern = r'^(\+20|0020)?1[0-2,5]{1}[0-9]{8}$'
    if not re.match(pattern, value):
        raise ValidationError(
            'Enter a valid Egyptian phone number (e.g., +201XXXXXXXXX)'
        )

def validate_arabic_text(value):
    """Validate text contains Arabic characters"""
    arabic_pattern = re.compile(r'[\u0600-\u06FF\s]+')
    if value and not arabic_pattern.search(value):
        raise ValidationError('Text must contain Arabic characters')
```

### 4.6 Exception Handler (`core/exceptions.py`)

```python
from rest_framework.views import exception_handler

def custom_exception_handler(exc, context):
    response = exception_handler(exc, context)
    
    if response is not None:
        # Standardize error format
        errors = []
        for field, messages in response.data.items():
            if isinstance(messages, list):
                for message in messages:
                    errors.append({
                        'field': field,
                        'message': str(message),
                    })
            else:
                errors.append({
                    'field': field,
                    'message': str(messages),
                })
        response.data = {
            'success': False,
            'errors': errors,
        }
    
    return response
```

### 4.7 Maps Abstraction (`core/maps/`)

Provider-agnostic maps service with two implementations:

**Interface** (`base.py`):
```python
from abc import ABC, abstractmethod

class MapsService(ABC):
    @abstractmethod
    def geocode(self, address: str) -> tuple[float, float]:
        pass

    @abstractmethod
    def reverse_geocode(self, lat: float, lng: float) -> str:
        pass

    @abstractmethod
    def calculate_route(self, origin, destination) -> dict:
        pass
```

**Providers:**
- `OpenMapsProvider`: Free, OSM-based
- `GoogleMapsProvider`: Google Maps API (paid)

**Factory** (in `settings_app/services.py`):
```python
def get_maps_service() -> MapsService:
    setting = get_platform_setting()
    if setting.maps_provider == 'google':
        return GoogleMapsProvider(api_key=settings.GOOGLE_MAPS_API_KEY)
    return OpenMapsProvider()
```

---

## 5. App Registration & URL Routing

### 5.1 App Registration (`common.py`)

```python
DJANGO_APPS = [
    'django.contrib.admin',
    'django.contrib.auth',
    'django.contrib.contenttypes',
    'django.contrib.sessions',
    'django.contrib.messages',
    'django.contrib.staticfiles',
]

THIRD_PARTY_APPS = [
    'rest_framework',
    'rest_framework_simplejwt',
    'corsheaders',
    'django_filters',
    'drf_spectacular',
    'storages',
]

LOCAL_APPS = [
    'core',
    'apps.accounts',
    'apps.stores',
    'apps.inventory',
    'apps.products',
    'apps.cart',
    'apps.orders',
    'apps.payments',
    'apps.drivers',
    'apps.notifications',
    'apps.coupons',
    'apps.addresses',
    'apps.settings_app',
    'apps.audit',
    'apps.cms',
]

INSTALLED_APPS = DJANGO_APPS + THIRD_PARTY_APPS + LOCAL_APPS
```

### 5.2 Root URL Configuration (`config/urls.py`)

```python
from django.contrib import admin
from django.urls import path, include

urlpatterns = [
    path('admin/', admin.site.urls),
    
    # API v1
    path('api/v1/auth/', include('apps.accounts.api.urls')),
    path('api/v1/stores/', include('apps.stores.api.urls')),
    path('api/v1/inventory/', include('apps.inventory.api.urls')),
    path('api/v1/products/', include('apps.products.api.urls')),
    path('api/v1/cart/', include('apps.cart.api.urls')),
    path('api/v1/orders/', include('apps.orders.api.urls')),
    path('api/v1/payments/', include('apps.payments.api.urls')),
    path('api/v1/drivers/', include('apps.drivers.api.urls')),
    path('api/v1/notifications/', include('apps.notifications.api.urls')),
    path('api/v1/coupons/', include('apps.coupons.api.urls')),
    path('api/v1/addresses/', include('apps.addresses.api.urls')),
    path('api/v1/settings/', include('apps.settings_app.api.urls')),
    path('api/v1/audit/', include('apps.audit.api.urls')),
    path('api/v1/cms/', include('apps.cms.api.urls')),
    
    # Health check
    path('api/v1/health/', include('core.health_urls')),
    
    # OpenAPI Schema
    path('api/schema/', SpectacularAPIView.as_view(), name='schema'),
    path('api/docs/', SpectacularSwaggerView.as_view(url_name='schema'), name='swagger-ui'),
    path('api/redoc/', SpectacularRedocView.as_view(url_name='schema'), name='redoc'),
]
```

### 5.3 API Versioning Strategy

- URL path versioning: `/api/v1/`
- Version in URL path = explicit, cacheable, simple
- Future versions: `/api/v2/` with backward compatibility period
- Deprecated versions served for 6 months minimum

---

## 6. Swagger/OpenAPI Configuration

### 6.1 Setup

Using **drf-spectacular** for OpenAPI 3.0 schema generation:

```python
# common.py
SPECTACULAR_SETTINGS = {
    'TITLE': 'Shoubra Express API',
    'DESCRIPTION': 'Hyperlocal Grocery Delivery Platform API',
    'VERSION': '1.0.0',
    'SERVE_INCLUDE_SCHEMA': False,
    
    # Auth
    'SECURITY': [{'Bearer': []}],
    'COMPONENT_SPLIT_REQUEST': True,
    
    # Swagger UI
    'SWAGGER_UI_SETTINGS': {
        'deepLinking': True,
        'persistAuthorization': True,
        'displayOperationsList': True,
    },
    
    # Tags
    'TAGS': [
        'Auth', 'Users', 'Stores', 'Products', 'Cart',
        'Orders', 'Payments', 'Drivers', 'Notifications',
        'Coupons', 'Addresses', 'CMS', 'Settings', 'Admin'
    ],
}
```

### 6.2 URL Endpoints

| URL | Description |
|-----|-------------|
| `/api/schema/` | OpenAPI schema (JSON) |
| `/api/docs/` | Swagger UI (interactive) |
| `/api/redoc/` | ReDoc (documentation) |

### 6.3 View Decorators

```python
from drf_spectacular.utils import extend_schema, extend_schema_view

@extend_schema_view(
    list=extend_schema(description='List all products', tags=['Products']),
    retrieve=extend_schema(description='Get product details', tags=['Products']),
    create=extend_schema(description='Create a product (admin/store)', tags=['Products']),
)
class ProductViewSet(ModelViewSet):
    queryset = Product.objects.filter(is_deleted=False, is_active=True)
    serializer_class = ProductSerializer
```

---

## 7. CORS, CSRF & Security Middleware

### 7.1 CORS Configuration

```python
# common.py
CORS_ALLOWED_ORIGINS = config(
    'CORS_ALLOWED_ORIGINS',
    default='http://localhost:3000,http://localhost:8080'
).split(',')
CORS_ALLOW_CREDENTIALS = True

# dev.py
CORS_ALLOW_ALL_ORIGINS = True
```

### 7.2 CSRF Configuration

```python
# common.py
CSRF_TRUSTED_ORIGINS = config(
    'CSRF_TRUSTED_ORIGINS',
    default='http://localhost:3000,http://localhost:8080'
).split(',')
```

### 7.3 Production Security Headers

```python
# prod.py
SECURE_BROWSER_XSS_FILTER = True
SECURE_CONTENT_TYPE_NOSNIFF = True
SECURE_SSL_REDIRECT = True
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
SECURE_HSTS_SECONDS = 31536000
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_HSTS_PRELOAD = True
```

### 7.4 Middleware Stack

```python
MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',
    'corsheaders.middleware.CorsMiddleware',           # Must be early
    'django.contrib.sessions.middleware.SessionMiddleware',
    'django.middleware.common.CommonMiddleware',
    'django.middleware.csrf.CsrfViewMiddleware',
    'django.contrib.auth.middleware.AuthenticationMiddleware',
    'django.contrib.messages.middleware.MessageMiddleware',
    'django.middleware.clickjacking.XFrameOptionsMiddleware',
    'core.middleware.StoreModeMiddleware',              # Custom
    'core.middleware.AuditLogMiddleware',               # Custom
]
```

---

## 8. Error Handling

### 8.1 DRF Exception Handler

All API errors follow a consistent format:

```json
{
    "success": false,
    "errors": [
        {
            "field": "email",
            "message": "This field is required."
        }
    ]
}
```

### 8.2 HTTP Error Codes

| Code | Description |
|------|-------------|
| 400 | Bad Request (validation error) |
| 401 | Unauthorized (no auth token) |
| 403 | Forbidden (insufficient permissions) |
| 404 | Not Found |
| 409 | Conflict (duplicate, state violation) |
| 422 | Unprocessable Entity (business logic error) |
| 429 | Too Many Requests (rate limited) |
| 500 | Internal Server Error |

### 8.3 App-Specific Exceptions

Each app can define custom exceptions in `exceptions.py`:

```python
# apps/orders/exceptions.py

class OrderNotFoundException(Exception):
    pass

class InvalidOrderStatusTransition(Exception):
    pass

class OrderAlreadyCancelled(Exception):
    pass

class InsufficientStockException(Exception):
    pass
```

---

## 9. Logging Configuration

### 9.1 Development Logging

```python
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'console': {
            'class': 'logging.StreamHandler',
            'formatter': 'verbose',
        },
    },
    'root': {
        'handlers': ['console'],
        'level': 'INFO',
    },
}
```

### 9.2 Production Logging

```python
LOGGING = {
    'version': 1,
    'disable_existing_loggers': False,
    'formatters': {
        'verbose': {
            'format': '{levelname} {asctime} {module} {process:d} {thread:d} {message}',
            'style': '{',
        },
    },
    'handlers': {
        'file': {
            'class': 'logging.handlers.RotatingFileHandler',
            'filename': '/var/log/shoubra-express/django.log',
            'maxBytes': 1024 * 1024 * 5,  # 5 MB
            'backupCount': 5,
            'formatter': 'verbose',
        },
    },
    'root': {
        'handlers': ['file'],
        'level': 'WARNING',
    },
}
```

---

## 10. Management Commands

### 10.1 Built-in Commands

```bash
# Development
python manage.py runserver 0.0.0.0:8000
python manage.py shell_plus   # If django-extensions installed

# Database
python manage.py makemigrations
python manage.py migrate
python manage.py showmigrations

# Admin
python manage.py createsuperuser
python manage.py collectstatic

# Testing
python manage.py test
python manage.py test apps.accounts.tests
```

### 10.2 Custom Management Commands

```bash
# Seed data for development
python manage.py seed_data

# Generate sample products
python manage.py generate_products --count 100

# Cleanup expired OTPs
python manage.py cleanup_otps

# Reset user password
python manage.py reset_password --email user@example.com

# Check platform health
python manage.py health_check --full
```

---

## Related Documents

- [ADR-0002: Clean Architecture](/docs/adr/0002-clean-architecture.md)
- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 5: Authentication System](/docs/phase-5-authentication-system.md)
- [Phase 2: System Architecture](/docs/phase-2-system-architecture.md)
