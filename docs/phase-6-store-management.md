# Phase 6: Store Management

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 6 — Store Management System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Store CRUD Operations](#2-store-crud-operations)
3. [Single Store vs Multi Vendor Mode](#3-single-store-vs-multi-vendor-mode)
4. [Store Employees & Roles](#4-store-employees--roles)
5. [Operating Hours](#5-operating-hours)
6. [Service Areas with GeoJSON](#6-service-areas-with-geojson)
7. [Mode Switching via Admin Dashboard](#7-mode-switching-via-admin-dashboard)
8. [API Endpoints Reference](#8-api-endpoints-reference)

---

## 1. Overview

The Store Management system supports **two operational modes**: Single Store (warehouse-owned) and Multi Vendor (marketplace). The platform defaults to Single Store mode and can be toggled via the admin dashboard without code changes.

### Core Models

| Model | Purpose |
|-------|---------|
| `Store` | Store entity with location, hours, settings |
| `StoreEmployee` | Links users to stores with roles |
| `OperatingHour` | Per-day operating schedule |
| `ServiceArea` | GeoJSON delivery zones |

---

## 2. Store CRUD Operations

### 2.1 Store Model Fields

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `name` | CharField(200) | Yes | English display name |
| `name_ar` | CharField(200) | No | Arabic display name |
| `description` | TextField | No | English description |
| `description_ar` | TextField | No | Arabic description |
| `phone` | CharField(20) | Yes | Contact phone |
| `email` | EmailField | No | Contact email |
| `address` | TextField | Yes | Full address |
| `latitude` | Decimal(9,6) | No | GPS latitude |
| `longitude` | Decimal(9,6) | No | GPS longitude |
| `opening_time` | TimeField | Yes | Default opening |
| `closing_time` | TimeField | Yes | Default closing |
| `is_active` | BooleanField | Default=True | Active/inactive |
| `delivery_radius_km` | Decimal(5,2) | Default=5.0 | Service radius |
| `minimum_order` | Decimal(10,2) | Default=30.0 | Min order amount |
| `delivery_fee` | Decimal(10,2) | Default=10.0 | Flat delivery fee |
| `free_delivery_threshold` | Decimal(10,2) | No | Free delivery above |
| `commission_rate` | Decimal(5,2) | Default=10.0 | Multi-vendor % |
| `logo` | ImageField | No | Store logo |
| `cover_image` | ImageField | No | Cover photo |
| `owner` | FK(User) | No | Store owner |

### 2.2 Store Properties

```python
@property
def is_open(self):
    """Check if store is currently open based on operating hours"""
    now = timezone.now().time()
    return self.opening_time <= now <= self.closing_time

def is_deliverable(self, lat, lng):
    """Check if coordinates are within delivery radius"""
    from geopy.distance import distance
    if self.latitude and self.longitude:
        store_point = (float(self.latitude), float(self.longitude))
        customer_point = (float(lat), float(lng))
        return distance(store_point, customer_point).km <= float(self.delivery_radius_km)
    return True
```

### 2.3 Store Creation Flow

1. **Single Store Mode**: Store created during initial setup. Admin manages it directly.
2. **Multi Vendor Mode**: Vendors submit store registration request → Admin approves → Store becomes active.
3. **Auto-creation**: In Single Store mode, the default store is created during `bootstrap.sh`.

---

## 3. Single Store vs Multi Vendor Mode

### 3.1 Mode Comparison

| Aspect | Single Store | Multi Vendor |
|--------|-------------|--------------|
| **Stores** | 1 (system-owned) | Multiple (vendor-owned) |
| **Commission** | N/A | Percentage per order |
| **Products** | Single catalog | Per-store catalog |
| **Cart** | Single store | Cross-store carts (future) |
| **Delivery** | Centralized | Per-store or centralized |
| **Customers** | Unified | Unified |
| **Pricing** | Fixed | Vendor-set with platform caps |

### 3.2 Mode Detection in Code

```python
# Via middleware injection
def get_commission(order):
    """Calculate platform commission based on mode"""
    if order.store_mode == 'multi_vendor':
        return order.subtotal * (order.store.commission_rate / 100)
    return 0

# In views
class StoreViewSet(ModelViewSet):
    def get_queryset(self):
        if self.request.store_mode == 'single_store':
            return Store.objects.filter(id=DEFAULT_STORE_ID)
        return Store.objects.filter(is_active=True)
```

### 3.3 Mode-Dependent Behavior

| Feature | Single Store | Multi Vendor |
|---------|-------------|--------------|
| Store listing | Show single store | Show all active stores |
| Product search | Across catalog | Per-store + global |
| Order assignment | Auto-assign store | Assign to correct vendor |
| Commission | 0 | `order.subtotal × commission_rate` |
| Cart validation | Any product | Products from same store only |
| Store creation | Admin only | Vendor self-service + approval |

---

## 4. Store Employees & Roles

### 4.1 Employee Roles

| Role | Code | Permissions |
|------|------|-------------|
| Manager | `manager` | Full store access, employee management |
| Cashier | `cashier` | View orders, process payments |
| Picker | `picker` | View & pick order items |
| Packer | `packer` | Pack orders, mark as ready |

### 4.2 Employee CRUD

```python
class StoreEmployeeSerializer(serializers.ModelSerializer):
    email = serializers.EmailField(write_only=True)
    
    class Meta:
        model = StoreEmployee
        fields = ['id', 'email', 'role', 'is_active', 'created_at']
    
    def create(self, validated_data):
        email = validated_data.pop('email')
        user = get_object_or_404(User, email=email)
        return StoreEmployee.objects.create(user=user, **validated_data)
```

### 4.3 Permission Mapping

```python
STORE_PERMISSIONS = {
    'manager': ['view_store', 'edit_store', 'manage_employees', 
                'view_orders', 'manage_orders', 'view_products', 
                'manage_products', 'view_reports'],
    'cashier': ['view_orders', 'process_payments'],
    'picker': ['view_orders', 'view_products', 'pick_items'],
    'packer': ['view_orders', 'pack_items', 'mark_ready'],
}
```

---

## 5. Operating Hours

### 5.1 Per-Day Hours

The `OperatingHour` model allows different hours for each day of the week:

```python
class OperatingHour(BaseModel):
    class DayOfWeek(models.IntegerChoices):
        MONDAY = 0, 'Monday'
        TUESDAY = 1, 'Tuesday'
        WEDNESDAY = 2, 'Wednesday'
        THURSDAY = 3, 'Thursday'
        FRIDAY = 4, 'Friday'
        SATURDAY = 5, 'Saturday'
        SUNDAY = 6, 'Sunday'
    
    store = models.ForeignKey(Store, on_delete=models.CASCADE, related_name='operating_hours')
    day_of_week = models.IntegerField(choices=DayOfWeek.choices)
    opening_time = models.TimeField()
    closing_time = models.TimeField()
    is_closed = models.BooleanField(default=False)
```

### 5.2 Is-Open Check

```python
def is_store_open_now(store):
    """Check if store is open based on operating hours"""
    from django.utils import timezone
    now = timezone.now()
    today = now.weekday()
    current_time = now.time()
    
    try:
        oh = store.operating_hours.get(day_of_week=today)
        if oh.is_closed:
            return False
        return oh.opening_time <= current_time <= oh.closing_time
    except OperatingHour.DoesNotExist:
        # Fall back to default hours
        return store.opening_time <= current_time <= store.closing_time
```

### 5.3 Holiday/Special Hours

```python
class SpecialHour(BaseModel):
    """Special operating hours for holidays"""
    store = models.ForeignKey(Store, on_delete=models.CASCADE, related_name='special_hours')
    date = models.DateField()
    opening_time = models.TimeField(null=True, blank=True)  # null = closed
    closing_time = models.TimeField(null=True, blank=True)
    reason = models.CharField(max_length=200, blank=True)
```

---

## 6. Service Areas with GeoJSON

### 6.1 Service Area Model

```python
class ServiceArea(BaseModel):
    store = models.ForeignKey(Store, on_delete=models.CASCADE, related_name='service_areas')
    name = models.CharField(max_length=100)
    name_ar = models.CharField(max_length=100, blank=True)
    boundary = models.JSONField()  # GeoJSON Polygon/MultiPolygon
    delivery_fee = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
```

### 6.2 GeoJSON Format

```json
{
    "type": "Polygon",
    "coordinates": [[
        [31.200, 30.100],
        [31.300, 30.100],
        [31.300, 30.200],
        [31.200, 30.200],
        [31.200, 30.100]
    ]]
}
```

### 6.3 Delivery Check with PostGIS

```python
# Using PostGIS (if enabled)
from django.contrib.gis.geos import GEOSGeometry, Point

def is_in_service_area(store_id, lat, lng):
    """Check if customer location is in any service area"""
    point = Point(float(lng), float(lat), srid=4326)
    return ServiceArea.objects.filter(
        store_id=store_id,
        boundary__contains=point
    ).exists()
```

---

## 7. Mode Switching via Admin Dashboard

### 7.1 StoreMode Model

```python
class StoreMode(BaseModel):
    class ModeType(models.TextChoices):
        SINGLE_STORE = 'single_store', 'Single Store'
        MULTI_VENDOR = 'multi_vendor', 'Multi Vendor'
    
    current_mode = models.CharField(max_length=20, choices=ModeType.choices, default='single_store')
    allow_mode_switch = models.BooleanField(default=True)
    default_commission_rate = models.DecimalField(max_digits=5, decimal_places=2, default=10.00)
```

### 7.2 Mode Switch Validation

```python
def switch_mode(new_mode, user):
    """Switch store mode with validation"""
    if not user.is_staff:
        raise PermissionError("Only admins can switch store mode")
    
    mode = StoreMode.get_current()
    
    if not mode.allow_mode_switch:
        raise ValidationError("Mode switching is currently disabled")
    
    if new_mode == 'multi_vendor' and not Store.objects.filter(is_active=True).count() > 1:
        raise ValidationError("Need at least 2 active stores for multi-vendor mode")
    
    mode.current_mode = new_mode
    mode.save()
    
    # Log the change
    AuditLog.objects.create(
        user=user,
        action='update',
        resource_type='store_mode',
        resource_id=str(mode.id),
        changes={'from': mode.current_mode, 'to': new_mode}
    )
    
    return mode
```

### 7.3 Admin Dashboard UI

The admin dashboard provides a toggle interface for mode switching with:

1. **Current mode badge** (active/inactive)
2. **Switch button** with confirmation dialog
3. **Pre-switch validation** (required stores, products)
4. **Post-switch notification** to all store owners (in multi-vendor)

---

## 8. API Endpoints Reference

### 8.1 Store Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/stores/` | Bearer | List stores (mode-aware) |
| GET | `/api/v1/stores/{id}/` | Bearer | Store detail |
| POST | `/api/v1/stores/` | Admin | Create store |
| PATCH | `/api/v1/stores/{id}/` | Admin/Manager | Update store |
| DELETE | `/api/v1/stores/{id}/` | Admin | Soft-delete store |
| POST | `/api/v1/stores/{id}/restore/` | Admin | Restore store |

### 8.2 Employee Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/stores/{id}/employees/` | Admin/Manager | List employees |
| POST | `/api/v1/stores/{id}/employees/` | Admin/Manager | Add employee |
| PATCH | `/api/v1/stores/{id}/employees/{eid}/` | Admin/Manager | Update role |
| DELETE | `/api/v1/stores/{id}/employees/{eid}/` | Admin/Manager | Remove employee |

### 8.3 Operating Hours Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/stores/{id}/hours/` | Bearer | Get operating hours |
| PUT | `/api/v1/stores/{id}/hours/` | Admin/Manager | Bulk update hours |
| POST | `/api/v1/stores/{id}/hours/special/` | Admin/Manager | Set special hours |

### 8.4 Service Area Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/stores/{id}/areas/` | Bearer | List service areas |
| POST | `/api/v1/stores/{id}/areas/` | Admin/Manager | Add service area |
| PATCH | `/api/v1/stores/{id}/areas/{aid}/` | Admin/Manager | Update area |
| DELETE | `/api/v1/stores/{id}/areas/{aid}/` | Admin/Manager | Remove area |
| POST | `/api/v1/stores/{id}/check-delivery/` | Bearer | Check if address delivers |

### 8.5 Store Mode Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/settings/store-mode/` | Admin | Get current mode |
| POST | `/api/v1/settings/store-mode/switch/` | Admin | Switch mode |

### 8.6 Response Examples

**Store List (Single Store Mode):**

```json
GET /api/v1/stores/
{
    "success": true,
    "data": [
        {
            "id": "uuid-here",
            "name": "Shoubra Main Store",
            "name_ar": "فرع شبرا الرئيسي",
            "is_open": true,
            "delivery_fee": "10.00",
            "minimum_order": "30.00",
            "logo": "https://cdn.example.com/stores/logos/main.png"
        }
    ],
    "meta": {
        "mode": "single_store"
    }
}
```

**Check Delivery Availability:**

```json
POST /api/v1/stores/{id}/check-delivery/
{
    "latitude": 30.1219,
    "longitude": 31.2565
}

Response 200:
{
    "success": true,
    "data": {
        "deliverable": true,
        "delivery_fee": "10.00",
        "estimated_time": "30-45 minutes",
        "area_name": "Shoubra El Kheima"
    }
}
```

---

## Related Documents

- [ADR-0004: Store Mode Toggle](/docs/adr/0004-store-mode-toggle.md)
- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 7: Product Management](/docs/phase-7-product-management.md)
- [Phase 13: Admin Dashboard APIs](/docs/phase-13-admin-dashboard-apis.md)
