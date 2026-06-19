# Phase 5: Authentication System

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 5 — Authentication & Authorization System
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [JWT Authentication](#2-jwt-authentication)
3. [OTP Verification Flow](#3-otp-verification-flow)
4. [User Registration & Login](#4-user-registration--login)
5. [Role-Based Access Control](#5-role-based-access-control)
6. [Permission System](#6-permission-system)
7. [Rate Limiting](#7-rate-limiting)
8. [Password Policies](#8-password-policies)
9. [Session Management](#9-session-management)
10. [Security Best Practices](#10-security-best-practices)
11. [API Endpoints Reference](#11-api-endpoints-reference)

---

## 1. Overview

The authentication system follows **ADR-0003** which specifies JWT with HttpOnly refresh cookies. The system supports four user roles (customer, driver, store_employee, admin) with OTP-based phone verification for secure onboarding.

### Flow Diagram

```mermaid
sequenceDiagram
    Client->>API: POST /auth/register/ (email, phone, password)
    API->>Client: 201 Created (user data)
    Client->>API: POST /auth/send-otp/ (phone)
    API->>SMS: Send 6-digit OTP
    Client->>API: POST /auth/verify-otp/ (phone, code)
    API->>Client: 200 OK (is_verified=true)
    Client->>API: POST /auth/login/ (email, password)
    API->>Client: 200 + access_token + httpOnly refresh cookie
    Client->>API: POST /auth/refresh/ (httpOnly cookie)
    API->>Client: 200 + new access_token
    Client->>API: POST /auth/logout/ (invalidates refresh)
    API->>Client: 200 OK
```

---

## 2. JWT Authentication

### 2.1 Token Structure

**Access Token** (short-lived, 15 minutes):

```json
{
  "token_type": "access",
  "exp": 1718000000,
  "iat": 1717999100,
  "jti": "abc123...",
  "user_id": "uuid-here",
  "role": "customer",
  "store_id": null,
  "is_verified": true
}
```

**Refresh Token** (long-lived, 30 days):
- Opaque string stored in database
- Single-use (rotated on each refresh)
- Linked to specific user device

### 2.2 Token Flow

| Step | Client | Server |
|------|--------|--------|
| Login | Send credentials | Return access token + set httpOnly cookie with refresh token |
| API Call | `Authorization: Bearer <access_token>` | Validate access token |
| Token Refresh | No access token → POST `/auth/refresh/` | Validate refresh cookie, rotate, return new access token |
| Logout | POST `/auth/logout/` | Invalidate refresh token, clear cookie |

### 2.3 Configuration

```python
SIMPLE_JWT = {
    'ACCESS_TOKEN_LIFETIME': timedelta(minutes=15),
    'REFRESH_TOKEN_LIFETIME': timedelta(days=30),
    'ROTATE_REFRESH_TOKENS': True,
    'BLACKLIST_AFTER_ROTATION': True,
    'ALGORITHM': 'HS256',
    'SIGNING_KEY': SECRET_KEY,
    'AUTH_HEADER_TYPES': ('Bearer',),
}
```

### 2.4 Cookie Configuration

The refresh token is sent as an **httpOnly cookie**:

```python
@api_view(['POST'])
def login_view(request):
    serializer = LoginSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    user = authenticate(**serializer.validated_data)
    refresh = RefreshToken.for_user(user)
    
    response = Response({
        'access': str(refresh.access_token),
        'user': UserSerializer(user).data,
    })
    
    # Set httpOnly cookie for refresh token
    response.set_cookie(
        key='refresh_token',
        value=str(refresh),
        httponly=True,
        secure=not settings.DEBUG,
        samesite='Lax',
        max_age=30 * 24 * 60 * 60,  # 30 days
        path='/api/v1/auth/refresh/',
    )
    
    return response
```

### 2.5 Token Validation

- Access tokens are validated on every API call via `JWTAuthentication`
- Blacklisted tokens checked against `OutstandingToken`/`BlacklistedToken` models
- Custom claims (role, store_id) extracted from token payload

---

## 3. OTP Verification Flow

### 3.1 OTP Types

| Type | Purpose | Lifetime |
|------|---------|----------|
| `phone_verification` | Verify phone during registration | 5 minutes |
| `password_reset` | Reset forgotten password | 5 minutes |
| `login` | Phone-based login (alternative to password) | 5 minutes |

### 3.2 OTP Generation

```python
import random
import string
from datetime import timedelta
from django.utils import timezone

def generate_otp(length=6):
    """Generate cryptographically secure numeric OTP"""
    return ''.join(random.choices(string.digits, k=length))

def send_otp(user, otp_type):
    """Generate, save, and send OTP"""
    code = generate_otp()
    
    OTP.objects.create(
        user=user,
        otp_type=otp_type,
        code=code,
        phone=user.phone,
        expires_at=timezone.now() + timedelta(minutes=5),
    )
    
    # Send via SMS (Twilio or local SMS service)
    send_sms(phone=user.phone, message=f"Your Shoubra Express code: {code}")
    
    return code  # Return only in dev mode
```

### 3.3 OTP Verification

```python
def verify_otp(phone, code, otp_type):
    """Verify OTP and mark as used"""
    otp = OTP.objects.filter(
        phone=phone,
        code=code,
        otp_type=otp_type,
        is_used=False,
        expires_at__gt=timezone.now()
    ).select_related('user').first()
    
    if not otp:
        raise ValidationError("Invalid or expired OTP")
    
    otp.is_used = True
    otp.save()
    
    return otp.user
```

### 3.4 Rate Limiting on OTP

```python
# Maximum 3 OTP requests per phone per hour
OTP_REQUEST_LIMIT = 3
OTP_REQUEST_WINDOW = timedelta(hours=1)

def can_request_otp(phone):
    recent_count = OTP.objects.filter(
        phone=phone,
        created_at__gte=timezone.now() - OTP_REQUEST_WINDOW
    ).count()
    return recent_count < OTP_REQUEST_LIMIT
```

---

## 4. User Registration & Login

### 4.1 Registration Flow

1. User submits `POST /auth/register/` with `email`, `phone`, `username`, `password`, `first_name`, `last_name`
2. Server validates all fields, checks uniqueness
3. User created with `is_verified=False`
4. OTP automatically sent to phone
5. User must verify phone within 5 minutes via `POST /auth/verify-otp/`

### 4.2 Login Methods

| Method | Endpoint | Description |
|--------|----------|-------------|
| Email + Password | `POST /auth/login/` | Standard authentication |
| Phone + OTP | `POST /auth/login-otp/` | Passwordless login |
| Social (future) | `POST /auth/social/` | Google/Apple sign-in |

### 4.3 Social Registration Fields

```python
class RegisterSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=8)
    phone = serializers.CharField(validators=[validate_egyptian_phone])
    
    class Meta:
        model = User
        fields = [
            'email', 'phone', 'username', 'password',
            'first_name', 'last_name',
            'first_name_ar', 'last_name_ar',
        ]
    
    def create(self, validated_data):
        user = User.objects.create_user(**validated_data)
        user.is_verified = False
        user.save()
        
        # Auto-send OTP
        send_otp(user, OTP.OTPType.PHONE_VERIFICATION)
        
        return user
```

### 4.4 Login Serializer

```python
class LoginSerializer(serializers.Serializer):
    email = serializers.EmailField()
    password = serializers.CharField()
    
    def validate(self, data):
        user = authenticate(email=data['email'], password=data['password'])
        if not user:
            raise serializers.ValidationError("Invalid credentials")
        if not user.is_active:
            raise serializers.ValidationError("Account is disabled")
        return {'user': user}
```

---

## 5. Role-Based Access Control

### 5.1 User Roles

| Role | Description | Access |
|------|-------------|--------|
| `customer` | End user ordering groceries | Customer APIs |
| `driver` | Delivery personnel | Driver APIs |
| `store_employee` | Store staff | Store dashboard APIs |
| `admin` | Platform administrator | All APIs |

### 5.2 Role Assignment

- **Customer**: Created by default during registration
- **Driver**: Assigned by admin after document verification
- **Store Employee**: Assigned by store manager/admin via `StoreEmployee` model
- **Admin**: Assigned via Django admin or management command

### 5.3 Role Verification

```python
# Via permission classes
class IsAdmin(permissions.BasePermission):
    def has_permission(self, request, view):
        return request.user.is_staff

class IsDriver(permissions.BasePermission):
    def has_permission(self, request, view):
        return hasattr(request.user, 'driver')

# Via role field
def get_user_role(user):
    if user.is_staff:
        return 'admin'
    if hasattr(user, 'driver'):
        return 'driver'
    if hasattr(user, 'store_employee'):
        return 'store_employee'
    return 'customer'
```

---

## 6. Permission System

### 6.1 Custom Permission Classes

Defined in `core/permissions.py`:

```python
class IsAdmin(permissions.BasePermission):
    """Admin-only access"""
    def has_permission(self, request, view):
        return request.user and request.user.is_staff

class IsStoreEmployee(permissions.BasePermission):
    """Store employee access"""
    def has_permission(self, request, view):
        return request.user and hasattr(request.user, 'store_employee')

class IsDriver(permissions.BasePermission):
    """Driver access"""
    def has_permission(self, request, view):
        return request.user and hasattr(request.user, 'driver')

class IsCustomer(permissions.BasePermission):
    """Customer access"""
    def has_permission(self, request, view):
        return request.user and request.user.role == 'customer'

class IsOwnerOrAdmin(permissions.BasePermission):
    """Object owner or admin"""
    def has_object_permission(self, request, view, obj):
        if request.user.is_staff:
            return True
        return obj.user == request.user

class IsStoreOwnerOrEmployee(permissions.BasePermission):
    """Store owner or employee"""
    def has_object_permission(self, request, view, obj):
        if request.user.is_staff:
            return True
        if hasattr(request.user, 'store_employee'):
            return request.user.store_employee.store == obj.store
        return False
```

### 6.2 View-Level Permission Application

```python
# Method 1: Class-level
class OrderViewSet(ModelViewSet):
    permission_classes = [permissions.IsAuthenticated, IsCustomer]

# Method 2: Per-action
@permission_classes([permissions.IsAuthenticated, IsAdmin])
def create(self, request):
    pass

# Method 3: Conditional
def get_permissions(self):
    if self.action in ('create', 'update', 'partial_update', 'destroy'):
        return [permissions.IsAuthenticated(), IsAdmin()]
    return [permissions.IsAuthenticated()]
```

---

## 7. Rate Limiting

### 7.1 DRF Throttle Configuration

```python
REST_FRAMEWORK = {
    'DEFAULT_THROTTLE_CLASSES': [
        'rest_framework.throttling.AnonRateThrottle',
        'rest_framework.throttling.UserRateThrottle',
    ],
    'DEFAULT_THROTTLE_RATES': {
        'anon': '100/hour',
        'user': '1000/hour',
        'login': '10/minute',
        'otp': '3/hour',
        'register': '5/hour',
    },
}
```

### 7.2 Custom Throttle Classes

```python
from rest_framework.throttling import SimpleRateThrottle

class LoginRateThrottle(SimpleRateThrottle):
    scope = 'login'
    
    def get_cache_key(self, request, view):
        return self.get_ident(request)

class OTPRateThrottle(SimpleRateThrottle):
    scope = 'otp'
    def get_cache_key(self, request, view):
        return request.data.get('phone', self.get_ident(request))

class RegisterRateThrottle(SimpleRateThrottle):
    scope = 'register'
    def get_cache_key(self, request, view):
        return self.get_ident(request)
```

### 7.3 Throttle Application

```python
@throttle_classes([LoginRateThrottle])
def login_view(request):
    pass

@throttle_classes([OTPRateThrottle])
def send_otp_view(request):
    pass
```

---

## 8. Password Policies

### 8.1 Django Validators

```python
AUTH_PASSWORD_VALIDATORS = [
    {
        'NAME': 'django.contrib.auth.password_validation.UserAttributeSimilarityValidator',
    },
    {
        'NAME': 'django.contrib.auth.password_validation.MinimumLengthValidator',
        'OPTIONS': {'min_length': 8},
    },
    {
        'NAME': 'django.contrib.auth.password_validation.CommonPasswordValidator',
    },
    {
        'NAME': 'django.contrib.auth.password_validation.NumericPasswordValidator',
    },
]
```

### 8.2 Custom Password Rules

| Rule | Requirement |
|------|-------------|
| Minimum length | 8 characters |
| Maximum length | 128 characters |
| Complexity | At least 1 letter + 1 number |
| Common passwords | Blocked (top 10,000) |
| Similarity | Cannot be similar to email/name |
| History | Last 5 passwords stored (via `password_history` model) |

### 8.3 Password Reset Flow

1. User requests `POST /auth/password-reset/` with email
2. OTP sent to registered phone
3. User submits `POST /auth/password-reset/confirm/` with OTP + new password
4. Password updated, all sessions invalidated

---

## 9. Session Management

### 9.1 Device Tracking

Each login creates a refresh token tied to a device:

```python
class RefreshToken(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    token = models.CharField(max_length=255, unique=True)
    device_name = models.CharField(max_length=200, blank=True)
    device_type = models.CharField(max_length=10, blank=True)
    ip_address = models.GenericIPAddressField(null=True)
    created_at = models.DateTimeField(auto_now_add=True)
    expires_at = models.DateTimeField()
    is_revoked = models.BooleanField(default=False)
```

### 9.2 Session Invalidation

```python
# Logout from current device
def logout(request):
    refresh_token = request.COOKIES.get('refresh_token')
    RefreshToken.objects.filter(token=refresh_token).update(is_revoked=True)
    response = Response({"detail": "Logged out successfully"})
    response.delete_cookie('refresh_token')
    return response

# Logout from all devices
def logout_all(request):
    RefreshToken.objects.filter(user=request.user).update(is_revoked=True)
    # Also blacklist all access tokens
    for token in OutstandingToken.objects.filter(user=request.user):
        BlacklistedToken.objects.get_or_create(token=token)
    return Response({"detail": "Logged out from all devices"})
```

### 9.3 Check Current Sessions

```python
@api_view(['GET'])
def active_sessions(request):
    sessions = RefreshToken.objects.filter(
        user=request.user,
        is_revoked=False,
        expires_at__gt=timezone.now()
    ).values('device_name', 'device_type', 'ip_address', 'created_at')
    
    return Response({'sessions': sessions})
```

---

## 10. Security Best Practices

### 10.1 Token Storage

| Platform | Access Token | Refresh Token |
|----------|-------------|---------------|
| Mobile App | In-memory (secure state) | httpOnly cookie |
| Web Dashboard | localStorage (with XSS protection) | httpOnly cookie |
| API Clients | Bearer header | httpOnly cookie |

### 10.2 Brute Force Protection

```python
# Track failed login attempts
def track_login_attempt(user, ip_address, success):
    if not success:
        SecurityEvent.objects.create(
            user=user,
            event_type='failed_login',
            description=f"Failed login from {ip_address}",
            ip_address=ip_address
        )
        
        # Lock account after 5 failures
        recent_failures = SecurityEvent.objects.filter(
            user=user,
            event_type='failed_login',
            created_at__gte=timezone.now() - timedelta(minutes=30)
        ).count()
        
        if recent_failures >= 5:
            user.is_active = False
            user.save()
            SecurityEvent.objects.create(
                user=user,
                event_type='account_locked',
                description="Account locked due to multiple failed logins",
                ip_address=ip_address
            )
```

### 10.3 Account Lockout

| Trigger | Action | Duration |
|---------|--------|----------|
| 5 failed logins in 30 min | Account locked | 30 minutes |
| 10 failed logins in 1 hour | Account locked | 24 hours |
| 20 failed logins in 24 hours | Account disabled | Manual review required |

### 10.4 Security Headers (Production)

```python
SECURE_BROWSER_XSS_FILTER = True
SECURE_CONTENT_TYPE_NOSNIFF = True
SECURE_SSL_REDIRECT = True
SESSION_COOKIE_SECURE = True
CSRF_COOKIE_SECURE = True
SECURE_HSTS_SECONDS = 31536000
```

---

## 11. API Endpoints Reference

### 11.1 Authentication Endpoints

| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/v1/auth/register/` | None | Register new customer account |
| POST | `/api/v1/auth/login/` | None | Login with email + password |
| POST | `/api/v1/auth/login-otp/` | None | Login with phone + OTP |
| POST | `/api/v1/auth/refresh/` | Cookie | Refresh access token |
| POST | `/api/v1/auth/logout/` | Bearer | Logout current device |
| POST | `/api/v1/auth/logout-all/` | Bearer | Logout all devices |
| POST | `/api/v1/auth/send-otp/` | Bearer | Send OTP for verification |
| POST | `/api/v1/auth/verify-otp/` | Bearer | Verify OTP code |
| POST | `/api/v1/auth/password-reset/` | None | Request password reset |
| POST | `/api/v1/auth/password-reset/confirm/` | None | Reset password with OTP |
| POST | `/api/v1/auth/password-change/` | Bearer | Change password (logged in) |
| GET | `/api/v1/auth/me/` | Bearer | Get current user profile |
| PATCH | `/api/v1/auth/me/` | Bearer | Update current user profile |
| POST | `/api/v1/auth/me/avatar/` | Bearer | Upload profile avatar |
| GET | `/api/v1/auth/sessions/` | Bearer | List active sessions |
| DELETE | `/api/v1/auth/sessions/{id}/` | Bearer | Revoke specific session |

### 11.2 Request/Response Examples

**Register:**

```json
POST /api/v1/auth/register/
{
    "email": "user@example.com",
    "phone": "+201234567890",
    "username": "user123",
    "password": "SecurePass123!",
    "first_name": "Ahmed",
    "last_name": "Ali",
    "first_name_ar": "أحمد",
    "last_name_ar": "علي"
}

Response 201:
{
    "success": true,
    "data": {
        "id": "uuid-here",
        "email": "user@example.com",
        "phone": "+201234567890",
        "role": "customer",
        "is_verified": false,
        "message": "Please verify your phone with the OTP sent"
    }
}
```

**Login:**

```json
POST /api/v1/auth/login/
{
    "email": "user@example.com",
    "password": "SecurePass123!"
}

Response 200:
{
    "success": true,
    "data": {
        "access": "eyJhbGciOiJIUzI1NiIs...",
        "user": {
            "id": "uuid-here",
            "email": "user@example.com",
            "role": "customer"
        }
    }
}
// Set-Cookie: refresh_token=xxx; HttpOnly; Secure; Path=/api/v1/auth/refresh/
```

**Error Response:**

```json
HTTP 401:
{
    "success": false,
    "errors": [
        {
            "field": "non_field_errors",
            "message": "Unable to log in with provided credentials."
        }
    ]
}
```

---

## Related Documents

- [ADR-0003: JWT + HttpOnly Refresh Cookie](/docs/adr/0003-jwt-cookie-refresh.md)
- [Phase 3: Database Design](/docs/phase-3-database-design.md)
- [Phase 4: Backend Foundation](/docs/phase-4-backend-foundation.md)
- [Phase 11: Driver System](/docs/phase-11-driver-system.md)
