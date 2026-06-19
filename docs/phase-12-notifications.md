# Phase 12: Notifications

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 12 — Notification System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Firebase Cloud Messaging Integration](#2-firebase-cloud-messaging-integration)
3. [Push Notification Types](#3-push-notification-types)
4. [Device Registration](#4-device-registration)
5. [In-App Notification Center](#5-in-app-notification-center)
6. [Bulk Notifications](#6-bulk-notifications)
7. [Notification Templates](#7-notification-templates)
8. [API Endpoints Reference](#8-api-endpoints-reference)

---

## 1. Overview

The Notification system provides multi-channel communication to users via push notifications (Firebase Cloud Messaging), in-app notification center, and SMS (for OTP). It handles real-time order updates, promotional messages, system alerts, and more.

### Architecture

```
┌──────────────┐     ┌────────────────┐     ┌─────────────────┐
│  API Trigger │────▶│  Notification  │────▶│  Firebase Admin │
│  (Order,     │     │  Service       │     │  SDK (FCM)      │
│   Payment)   │     │                │     └─────────────────┘
└──────────────┘     │                │     ┌─────────────────┐
                     │  - Templates   │────▶│  In-App         │
┌──────────────┐     │  - Queue       │     │  Notification   │
│  Celery Beat │────▶│  - Bulk        │     │  (DB)           │
│  (Scheduled) │     └────────────────┘     └─────────────────┘
└──────────────┘
```

---

## 2. Firebase Cloud Messaging Integration

### 2.1 Setup

Firebase Admin SDK is initialized once at app startup:

```python
# config/settings/common.py
FIREBASE_PROJECT_ID = config('FIREBASE_PROJECT_ID', default='')
FIREBASE_PRIVATE_KEY = config('FIREBASE_PRIVATE_KEY', default='')
FIREBASE_CLIENT_EMAIL = config('FIREBASE_CLIENT_EMAIL', default='')

# core/firebase.py
import firebase_admin
from firebase_admin import credentials, messaging

def initialize_firebase():
    """Initialize Firebase Admin SDK"""
    if not firebase_admin._apps:
        cred = credentials.Certificate({
            'type': 'service_account',
            'project_id': settings.FIREBASE_PROJECT_ID,
            'private_key': settings.FIREBASE_PRIVATE_KEY.replace('\\n', '\n'),
            'client_email': settings.FIREBASE_CLIENT_EAMIL,
        })
        firebase_admin.initialize_app(cred)
```

### 2.2 Send Push Notification

```python
def send_push_notification(user, title, body, data=None, image_url=None):
    """Send push notification to all user's devices"""
    devices = Device.objects.filter(user=user, is_active=True)
    
    if not devices.exists():
        return
    
    message = messaging.MulticastMessage(
        notification=messaging.Notification(
            title=title,
            body=body,
            image=image_url,
        ),
        data=data or {},
        tokens=list(devices.values_list('fcm_token', flat=True)),
        android=messaging.AndroidConfig(
            priority='high',
            notification=messaging.AndroidNotification(
                channel_id='default',
                sound='default',
            ),
        ),
        apns=messaging.APNSConfig(
            payload=messaging.APNSPayload(
                aps=messaging.Aps(
                    sound='default',
                    badge=1,
                    content_available=True,
                ),
            ),
        ),
    )
    
    try:
        response = messaging.send_multicast(message)
        # Handle invalid tokens
        if response.failure_count > 0:
            for idx, result in enumerate(response.responses):
                if not result.success:
                    # Deactivate invalid token
                    Device.objects.filter(
                        fcm_token=devices[idx].fcm_token
                    ).update(is_active=False)
        return response
    except Exception as e:
        logger.error(f"FCM send failed: {e}")
        return None
```

---

## 3. Push Notification Types

### 3.1 Notification Types

| Type | Channel | Trigger | Audience |
|------|---------|---------|----------|
| `order` | Push + In-app | Order status changes | Customer, Store, Driver |
| `promotion` | Push + In-app | Admin creates campaign | All customers |
| `system` | Push + In-app | System events | All users |
| `driver` | Push | New order, assignment | Driver |
| `wallet` | Push + In-app | Transaction events | All users |
| `announcement` | In-app | Admin creates | Targeted roles |

### 3.2 Order Notifications

| Event | Title Template | Body Template | Recipients |
|-------|---------------|---------------|------------|
| Order Placed | "Order Confirmed!" | "Order #{} has been placed successfully" | Customer |
| Order Confirmed | "Order Confirmed" | "{} has confirmed your order" | Customer |
| Preparing | "Getting Ready" | "Your order is being prepared" | Customer |
| Ready for Pickup | "Ready!" | "Your order is ready for pickup" | Customer, Store |
| Driver Assigned | "Driver on the Way!" | "{} is heading to the store" | Customer |
| Out for Delivery | "On Its Way!" | "Your order is out for delivery" | Customer |
| Delivered | "Delivered!" | "Your order has been delivered!" | Customer |
| New Order | "New Order!" | "Order #{} - {:.2f} EGP" | Store |
| New Delivery | "Delivery Available" | "Order #{} - {:.1f} km away" | Drivers |

### 3.3 Wallet Notifications

| Event | Title | Body |
|-------|-------|------|
| Payment | "Payment Successful" | "EGP {amount} deducted for order #{order}" |
| Refund | "Refund Processed" | "EGP {amount} refunded to your wallet" |
| Deposit | "Wallet Top Up" | "EGP {amount} added to your wallet" |
| Withdrawal | "Withdrawal" | "EGP {amount} withdrawn from your wallet" |
| Driver Earnings | "New Earnings" | "EGP {amount} earned for delivery #{order}" |

---

## 4. Device Registration

### 4.1 Device Model

```python
class Device(BaseModel):
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='devices')
    fcm_token = models.TextField(unique=True)
    device_type = models.CharField(max_length=10, choices=[
        ('ios', 'iOS'),
        ('android', 'Android'),
        ('web', 'Web'),
    ])
    device_name = models.CharField(max_length=200, blank=True)
    is_active = models.BooleanField(default=True)
    last_used_at = models.DateTimeField(auto_now=True)
```

### 4.2 Registration Endpoint

```python
@api_view(['POST'])
@permission_classes([IsAuthenticated])
def register_device(request):
    serializer = DeviceSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    # Upsert device
    device, created = Device.objects.update_or_create(
        fcm_token=serializer.validated_data['fcm_token'],
        defaults={
            'user': request.user,
            'device_type': serializer.validated_data['device_type'],
            'device_name': serializer.validated_data.get('device_name', ''),
            'is_active': True,
        }
    )
    
    return Response(DeviceSerializer(device).data, status=201 if created else 200)
```

### 4.3 Device Cleanup

```python
@shared_task
def cleanup_inactive_devices():
    """Remove devices not used for 90 days"""
    cutoff = timezone.now() - timedelta(days=90)
    deleted, _ = Device.objects.filter(
        Q(last_used_at__lte=cutoff) | Q(is_active=False)
    ).delete()
    return f"Cleaned up {deleted} inactive devices"
```

---

## 5. In-App Notification Center

### 5.1 Notification Model

```python
class Notification(BaseModel):
    class NotificationType(models.TextChoices):
        ORDER = 'order', 'Order'
        PROMOTION = 'promotion', 'Promotion'
        SYSTEM = 'system', 'System'
        DRIVER = 'driver', 'Driver'
        WALLET = 'wallet', 'Wallet'
    
    user = models.ForeignKey(User, on_delete=models.CASCADE, related_name='notifications')
    notification_type = models.CharField(max_length=30, choices=NotificationType.choices)
    title = models.CharField(max_length=200)
    title_ar = models.CharField(max_length=200, blank=True)
    body = models.TextField()
    body_ar = models.TextField(blank=True)
    data = models.JSONField(default=dict, blank=True)
    image_url = models.URLField(blank=True)
    is_read = models.BooleanField(default=False)
    read_at = models.DateTimeField(null=True, blank=True)
    sent_at = models.DateTimeField(null=True, blank=True)
```

### 5.2 Notification Queries

```python
def get_user_notifications(user, page=1, unread_only=False):
    """Get paginated in-app notifications"""
    qs = Notification.objects.filter(user=user)
    
    if unread_only:
        qs = qs.filter(is_read=False)
    
    return qs.order_by('-created_at')

def mark_notification_read(notification_id, user):
    """Mark single notification as read"""
    notification = get_object_or_404(Notification, id=notification_id, user=user)
    notification.is_read = True
    notification.read_at = timezone.now()
    notification.save()
    return notification

def mark_all_read(user):
    """Mark all notifications as read"""
    updated = Notification.objects.filter(user=user, is_read=False).update(
        is_read=True,
        read_at=timezone.now()
    )
    return updated

def get_unread_count(user):
    """Get unread notification count"""
    return Notification.objects.filter(user=user, is_read=False).count()
```

---

## 6. Bulk Notifications

### 6.1 Bulk Send Service

```python
def send_bulk_notification(title, body, user_ids=None, roles=None, notification_type='promotion'):
    """Send notification to multiple users (async for large groups)"""
    users = User.objects.all()
    
    if user_ids:
        users = users.filter(id__in=user_ids)
    elif roles:
        if 'admin' in roles:
            users = users.filter(is_staff=True)
        else:
            users = users.filter(role__in=roles)
    
    # Create in-app notifications
    notifications = [
        Notification(
            user=user,
            notification_type=notification_type,
            title=title,
            body=body,
        )
        for user in users.iterator()
    ]
    
    Notification.objects.bulk_create(notifications, batch_size=1000)
    
    # Send push notifications asynchronously
    send_bulk_push.delay(title, body, list(users.values_list('id', flat=True)))
    
    return len(notifications)

@shared_task
def send_bulk_push(title, body, user_ids):
    """Send push notifications to bulk users"""
    for user_id in user_ids:
        user = User.objects.get(id=user_id)
        send_push_notification(user, title, body)
```

### 6.2 Announcement Model

```python
class Announcement(BaseModel):
    class Priority(models.TextChoices):
        LOW = 'low', 'Low'
        MEDIUM = 'medium', 'Medium'
        HIGH = 'high', 'High'
        CRITICAL = 'critical', 'Critical'
    
    title = models.CharField(max_length=200)
    title_ar = models.CharField(max_length=200, blank=True)
    message = models.TextField()
    message_ar = models.TextField(blank=True)
    priority = models.CharField(max_length=10, choices=Priority.choices, default='medium')
    target_role = models.CharField(max_length=20, null=True, blank=True)
    is_active = models.BooleanField(default=True)
    valid_from = models.DateTimeField(null=True, blank=True)
    valid_until = models.DateTimeField(null=True, blank=True)
```

---

## 7. Notification Templates

### 7.1 Template Management

```python
class NotificationTemplate(BaseModel):
    name = models.CharField(max_length=100, unique=True)
    notification_type = models.CharField(max_length=30, choices=Notification.NotificationType.choices)
    title_template = models.CharField(max_length=200)
    title_template_ar = models.CharField(max_length=200, blank=True)
    body_template = models.TextField()
    body_template_ar = models.TextField(blank=True)
    variables = models.JSONField(default=list, blank=True)  # e.g., ["order_number", "amount"]
```

### 7.2 Template Rendering

```python
from string import Template

def render_notification(template_name, context, locale='en'):
    """Render notification from template with variables"""
    template = get_object_or_404(NotificationTemplate, name=template_name)
    
    if locale == 'ar':
        title = Template(template.title_template_ar or template.title_template)
        body = Template(template.body_template_ar or template.body_template)
    else:
        title = Template(template.title_template)
        body = Template(template.body_template)
    
    return {
        'title': title.safe_substitute(**context),
        'body': body.safe_substitute(**context),
    }
```

### 7.3 Predefined Templates

| Name | Type | Title | Body |
|------|------|-------|------|
| `order_placed` | order | "Order Confirmed!" | "Your order #${order_number} of EGP ${amount} has been placed" |
| `order_delivered` | order | "Delivered!" | "Your order #${order_number} has been delivered" |
| `wallet_deposit` | wallet | "Wallet Top Up" | "EGP ${amount} added to your wallet. Balance: EGP ${balance}" |
| `driver_new_order` | driver | "New Delivery" | "Order #${order_number} - ${distance} km away - Earn EGP ${fee}" |
| `promotion_general` | promotion | "${title}" | "${message}" |

---

## 8. API Endpoints Reference

### 8.1 Device Registration

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/v1/notifications/devices/` | Bearer | Register device token |
| DELETE | `/api/v1/notifications/devices/{id}/` | Bearer | Unregister device |

### 8.2 In-App Notifications

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/v1/notifications/` | Bearer | List my notifications |
| GET | `/api/v1/notifications/{id}/` | Bearer | Notification detail |
| POST | `/api/v1/notifications/{id}/read/` | Bearer | Mark as read |
| POST | `/api/v1/notifications/read-all/` | Bearer | Mark all as read |
| GET | `/api/v1/notifications/unread-count/` | Bearer | Get unread count |

### 8.3 Admin Notification Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/v1/notifications/send/` | Admin | Send notification to user |
| POST | `/api/v1/notifications/bulk/` | Admin | Send bulk notification |
| GET | `/api/v1/notifications/templates/` | Admin | List templates |
| POST | `/api/v1/notifications/templates/` | Admin | Create template |
| PATCH | `/api/v1/notifications/templates/{id}/` | Admin | Update template |
| POST | `/api/v1/notifications/test/` | Admin | Test push (send to self) |

### 8.5 Response Examples

**Notification List:**

```json
GET /api/v1/notifications/
{
    "success": true,
    "data": [
        {
            "id": "notif-uuid",
            "type": "order",
            "title": "Order Confirmed!",
            "title_ar": "تم تأكيد الطلب!",
            "body": "Your order #SE-20260619-00001 of EGP 181.00 has been placed",
            "body_ar": "تم وضع طلبك رقم SE-20260619-00001 بقيمة ١٨١٫٠٠ جنيه",
            "data": {
                "order_id": "uuid",
                "order_number": "SE-20260619-00001",
                "type": "order_placed"
            },
            "is_read": false,
            "created_at": "2026-06-19T18:30:00+02:00"
        }
    ],
    "meta": {
        "unread_count": 3,
        "page": 1,
        "page_size": 20
    }
}
```

---

## Related Documents

- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 9: Orders System](/docs/phase-9-orders-system.md)
- [Phase 15: Flutter Customer App](/docs/phase-15-flutter-customer-app.md)
- [Phase 16: Flutter Driver App](/docs/phase-16-flutter-driver-app.md)
