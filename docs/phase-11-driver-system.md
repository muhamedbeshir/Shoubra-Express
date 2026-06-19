# Phase 11: Driver System

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 11 — Driver Management System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Driver Profile Management](#2-driver-profile-management)
3. [Online/Offline Toggle](#3-onlineoffline-toggle)
4. [Location Tracking](#4-location-tracking)
5. [Order Acceptance Workflow](#5-order-acceptance-workflow)
6. [Shift Management](#6-shift-management)
7. [Earnings Calculation](#7-earnings-calculation)
8. [Driver Performance Metrics](#8-driver-performance-metrics)
9. [API Endpoints Reference](#9-api-endpoints-reference)

---

## 1. Overview

The Driver System manages the complete delivery workforce lifecycle — from registration and document verification through real-time location tracking, order acceptance, and earnings management.

### Core Models

| Model | Purpose |
|-------|---------|
| `Driver` | Driver profile linked to User |
| `DriverShift` | Shift tracking for earnings |
| `DriverLocation` | Real-time GPS location history |
| `DriverEarning` | Per-order earnings |

---

## 2. Driver Profile Management

### 2.1 Driver Model

```python
class Driver(BaseModel):
    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name='driver')
    store = models.ForeignKey('stores.Store', on_delete=models.CASCADE, null=True, related_name='drivers')
    phone = models.CharField(max_length=20)
    
    # Status
    is_online = models.BooleanField(default=False)
    is_available = models.BooleanField(default=True)
    
    # Live location
    current_latitude = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    current_longitude = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    
    # Vehicle
    class VehicleType(models.TextChoices):
        MOTORCYCLE = 'motorcycle', 'Motorcycle'
        BICYCLE = 'bicycle', 'Bicycle'
        CAR = 'car', 'Car'
        ON_FOOT = 'on_foot', 'On Foot'
    
    vehicle_type = models.CharField(max_length=20, choices=VehicleType.choices, default=VehicleType.MOTORCYCLE)
    vehicle_plate = models.CharField(max_length=20, blank=True)
    
    # Documents
    license_number = models.CharField(max_length=50, blank=True)
    license_expiry = models.DateField(null=True, blank=True)
    id_number = models.CharField(max_length=20, blank=True)
    is_verified = models.BooleanField(default=False)
    
    # Metrics
    rating = models.DecimalField(max_digits=3, decimal_places=2, default=0.0)
    total_deliveries = models.IntegerField(default=0)
    total_earnings = models.DecimalField(max_digits=12, decimal_places=2, default=0.0)
```

### 2.2 Registration Flow

1. Admin creates user with `role='driver'`
2. Driver logs in and completes profile (vehicle, documents)
3. Admin verifies uploaded documents
4. `is_verified` set to `True`
5. Driver can now go online and accept orders

### 2.3 Document Upload

```python
class DriverDocument(BaseModel):
    class DocumentType(models.TextChoices):
        LICENSE = 'license', 'Driving License'
        ID_CARD = 'id_card', 'National ID'
        VEHICLE_REGISTRATION = 'vehicle_registration', 'Vehicle Registration'
        PROFILE_PHOTO = 'profile_photo', 'Profile Photo'
    
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, related_name='documents')
    document_type = models.CharField(max_length=30, choices=DocumentType.choices)
    file = models.FileField(upload_to='driver_documents/')
    is_verified = models.BooleanField(default=False)
    verified_at = models.DateTimeField(null=True, blank=True)
    rejection_reason = models.TextField(blank=True)
```

---

## 3. Online/Offline Toggle

### 3.1 Toggle Service

```python
@transaction.atomic
def toggle_driver_online_status(driver, go_online):
    """Toggle driver online/offline status"""
    if go_online:
        if not driver.is_verified:
            raise ValidationError("Driver documents not verified")
        if not driver.store or not driver.store.is_active:
            raise ValidationError("No active store assigned")
        
        driver.is_online = True
        driver.is_available = True
        
        # Start shift
        DriverShift.objects.create(driver=driver, status='active')
        
    else:
        driver.is_online = False
        driver.is_available = False
        
        # End active shift
        active_shift = driver.shifts.filter(status='active').first()
        if active_shift:
            active_shift.end_time = timezone.now()
            active_shift.status = 'completed'
            active_shift.save()
    
    driver.save()
    return driver
```

### 3.2 Online Status Rules

| Condition | Can Go Online? |
|-----------|---------------|
| Documents verified | Yes |
| Active shift not exceeded 8 hours | Yes |
| Currently on delivery | No (auto-offline after delivery) |
| No store assigned | No |
| Account suspended | No |

---

## 4. Location Tracking

### 4.1 Location Update

```python
class DriverLocation(BaseModel):
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, related_name='locations')
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)
    accuracy = models.FloatField(null=True, blank=True)
    bearing = models.FloatField(null=True, blank=True)
    speed = models.FloatField(null=True, blank=True)
    timestamp = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        indexes = [
            models.Index(fields=['driver', 'timestamp']),
            models.Index(fields=['timestamp']),
        ]
```

### 4.2 Location Update Endpoint

```python
@api_view(['POST'])
@permission_classes([IsAuthenticated, IsDriver])
def update_location(request):
    serializer = DriverLocationSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    driver = request.user.driver
    
    # Save location history
    DriverLocation.objects.create(
        driver=driver,
        **serializer.validated_data
    )
    
    # Update driver's current location
    driver.current_latitude = serializer.validated_data['latitude']
    driver.current_longitude = serializer.validated_data['longitude']
    driver.save(update_fields=['current_latitude', 'current_longitude', 'updated_at'])
    
    # Publish to Redis for real-time tracking
    publish_driver_location(driver)
    
    return Response({'status': 'updated'})
```

### 4.3 Location Cleanup Task

```python
@shared_task
def cleanup_old_locations():
    """Delete location history older than 7 days"""
    cutoff = timezone.now() - timedelta(days=7)
    deleted, _ = DriverLocation.objects.filter(timestamp__lt=cutoff).delete()
    return f"Cleaned up {deleted} old location records"
```

---

## 5. Order Acceptance Workflow

### 5.1 Flow

```mermaid
sequenceDiagram
    System->>Driver: Push notification: New order available
    Driver->>System: GET /orders/driver/available/
    Driver->>System: POST /orders/{id}/accept/
    System->>Driver: Order assigned (60s timeout)
    alt Accepted
        Driver->>Store: Navigate to store
        Driver->>System: POST /orders/{id}/pickup/
        Driver->>Customer: Navigate to customer
        Driver->>System: POST /orders/{id}/deliver/
    else Rejected / Timeout
        System->>Next Driver: Offer to next closest driver
    end
```

### 5.2 Acceptance Logic

```python
@transaction.atomic
def accept_order(driver, order_id):
    """Driver accepts an order delivery"""
    order = get_object_or_404(Order, id=order_id, status='ready')
    
    if order.driver is not None:
        raise ValidationError("Order already assigned to another driver")
    
    if not driver.is_online or not driver.is_available:
        raise ValidationError("You must be online and available")
    
    # Assign driver
    order.driver = driver
    order.status = 'assigned'
    order.save()
    
    driver.is_available = False
    driver.save()
    
    # Notify store and customer
    notify_driver_assigned(order, driver)
    
    return order
```

### 5.3 Acceptance Timeout

```python
# Celery task to handle acceptance timeout
@shared_task(bind=True, max_retries=3)
def handle_driver_timeout(self, order_id, driver_id):
    """Handle case where driver doesn't respond in time"""
    order = Order.objects.filter(id=order_id, status='ready').first()
    if not order:
        return  # Already assigned
    
    # Offer to next available driver
    next_driver = find_next_available_driver(order.store_id)
    if next_driver:
        notify_new_order_available(next_driver, order)
```

---

## 6. Shift Management

### 6.1 Shift Model

```python
class DriverShift(BaseModel):
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, related_name='shifts')
    start_time = models.DateTimeField(auto_now_add=True)
    end_time = models.DateTimeField(null=True, blank=True)
    status = models.CharField(max_length=20, choices=[
        ('active', 'Active'),
        ('completed', 'Completed'),
        ('cancelled', 'Cancelled'),
    ], default='active')
    orders_delivered = models.IntegerField(default=0)
    earnings = models.DecimalField(max_digits=12, decimal_places=2, default=0)
```

### 6.2 Shift Rules

- Maximum shift duration: **8 hours**
- Mandatory break after 4 hours: **30 minutes**
- Minimum gap between shifts: **8 hours**
- Drivers can have multiple shifts per day (with breaks)

### 6.3 Shift Summary

```python
def get_shift_summary(driver_id, days=7):
    """Get shift summary for a driver"""
    since = timezone.now() - timedelta(days=days)
    
    shifts = DriverShift.objects.filter(
        driver_id=driver_id,
        start_time__gte=since,
        status='completed'
    )
    
    return shifts.aggregate(
        total_hours=Sum(
            Extract('end_time', 'epoch') - Extract('start_time', 'epoch')
        ) / 3600,
        total_orders=Sum('orders_delivered'),
        total_earnings=Sum('earnings'),
        shift_count=Count('id'),
        avg_orders_per_shift=Avg('orders_delivered'),
    )
```

---

## 7. Earnings Calculation

### 7.1 Earnings Components

| Component | Description | Amount |
|-----------|-------------|--------|
| Delivery Fee | Per-order delivery charge | Store-configured |
| Tips | Customer tips (optional) | Variable |
| Bonuses | Performance bonuses | Admin-set |
| Surge Multiplier | Peak hours (1.2x-2x) | Dynamic |

### 7.2 Earnings Breakdown

```python
def get_driver_earnings(driver_id, start_date=None, end_date=None):
    """Get detailed earnings breakdown for a driver"""
    earnings = DriverEarning.objects.filter(driver_id=driver_id)
    
    if start_date:
        earnings = earnings.filter(created_at__gte=start_date)
    if end_date:
        earnings = earnings.filter(created_at__lte=end_date)
    
    return earnings.aggregate(
        total_delivery_fees=Sum('delivery_fee'),
        total_tips=Sum('tip_amount'),
        total_bonuses=Sum('bonus_amount'),
        total_earnings=Sum('total_earning'),
        delivery_count=Count('id'),
    )
```

---

## 8. Driver Performance Metrics

### 8.1 Key Metrics

| Metric | Calculation | Target |
|--------|-------------|--------|
| Acceptance Rate | Accepted / Total Offered | > 80% |
| On-Time Rate | Delivered on time / Total Delivered | > 95% |
| Rating | Average customer rating | > 4.5 |
| Avg Delivery Time | Average from pickup to delivered | < 30 min |
| Shifts per Week | Weekly shift count | 5-7 |
| Orders per Shift | Avg orders per shift | 8-12 |

### 8.2 Performance Query

```python
def get_driver_performance(driver_id, days=30):
    """Get comprehensive driver performance metrics"""
    since = timezone.now() - timedelta(days=days)
    
    orders = Order.objects.filter(driver_id=driver_id, created_at__gte=since)
    delivered = orders.filter(status='delivered')
    
    return {
        'total_offered': orders.count(),
        'total_accepted': orders.exclude(driver__isnull=True).count(),
        'total_delivered': delivered.count(),
        'acceptance_rate': calculate_rate(
            orders.exclude(driver__isnull=True).count(), 
            orders.count()
        ),
        'average_rating': Driver.objects.filter(id=driver_id).values_list('rating', flat=True).first(),
        'average_delivery_time': calculate_avg_delivery_time(delivered),
        'total_earnings': DriverEarning.objects.filter(
            driver_id=driver_id, 
            created_at__gte=since
        ).aggregate(total=Sum('total_earning'))['total'] or 0,
        'orders_per_shift': calculate_orders_per_shift(driver_id, since),
    }
```

---

## 9. API Endpoints Reference

### 9.1 Driver Profile Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/drivers/me/` | Driver | Get my driver profile |
| PATCH | `/api/v1/drivers/me/` | Driver | Update profile |
| POST | `/api/v1/drivers/me/documents/` | Driver | Upload document |
| GET | `/api/v1/drivers/me/documents/` | Driver | List documents |

### 9.2 Driver Status Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/v1/drivers/me/go-online/` | Driver | Go online |
| POST | `/api/v1/drivers/me/go-offline/` | Driver | Go offline |
| GET | `/api/v1/drivers/me/status/` | Driver | Get current status |

### 9.3 Location Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/v1/drivers/me/location/` | Driver | Update location |
| GET | `/api/v1/drivers/{id}/location/` | Bearer | Get driver's current location (for customer tracking) |

### 9.4 Order Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/orders/driver/available/` | Driver | Available orders for pickup |
| GET | `/api/v1/orders/driver/active/` | Driver | My active deliveries |
| POST | `/api/v1/orders/driver/{id}/accept/` | Driver | Accept delivery |
| POST | `/api/v1/orders/driver/{id}/pickup/` | Driver | Mark as picked up |
| POST | `/api/v1/orders/driver/{id}/deliver/` | Driver | Mark as delivered |

### 9.5 Shift & Earnings Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/drivers/me/shifts/` | Driver | Shift history |
| GET | `/api/v1/drivers/me/shifts/current/` | Driver | Current shift |
| GET | `/api/v1/drivers/me/earnings/` | Driver | Earnings history |
| GET | `/api/v1/drivers/me/earnings/summary/` | Driver | Earnings summary |
| GET | `/api/v1/drivers/me/performance/` | Driver | Performance metrics |

### 9.6 Response Examples

**Available Orders:**

```json
GET /api/v1/orders/driver/available/
{
    "success": true,
    "data": [
        {
            "id": "order-uuid",
            "order_number": "SE-20260619-00001",
            "store": {
                "name": "Shoubra Main Store",
                "address": "Shoubra El Kheima",
                "latitude": 30.1219,
                "longitude": 31.2565
            },
            "total_amount": "181.00",
            "delivery_fee": "10.00",
            "estimated_distance_km": 2.5,
            "created_at": "2026-06-19T18:30:00+02:00"
        }
    ]
}
```

**Earnings Summary:**

```json
GET /api/v1/drivers/me/earnings/summary/
{
    "success": true,
    "data": {
        "today": {
            "deliveries": 8,
            "earnings": "160.00",
            "tips": "35.00"
        },
        "this_week": {
            "deliveries": 45,
            "earnings": "900.00",
            "tips": "180.00"
        },
        "this_month": {
            "deliveries": 180,
            "earnings": "3600.00",
            "tips": "720.00"
        },
        "lifetime": {
            "total_deliveries": 1240,
            "total_earnings": "24800.00",
            "average_rating": 4.7
        }
    }
}
```

---

## Related Documents

- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 9: Orders System](/docs/phase-9-orders-system.md)
- [Phase 10: Payments](/docs/phase-10-payments.md)
- [Phase 16: Flutter Driver App](/docs/phase-16-flutter-driver-app.md)
