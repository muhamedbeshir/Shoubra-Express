# Phase 3: Database Design

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 3 — Database Schema Design
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Design Principles](#1-design-principles)
2. [Entity Relationship Overview](#2-entity-relationship-overview)
3. [Core Models](#3-core-models)
4. [Store & Product Models](#4-store--product-models)
5. [Cart & Order Models](#5-cart--order-models)
6. [Payment Models](#6-payment-models)
7. [Driver Models](#7-driver-models)
8. [Notification Models](#8-notification-models)
9. [CMS Models](#9-cms-models)
10. [Audit & Settings Models](#10-audit--settings-models)
11. [Indexes & Performance](#11-indexes--performance)
12. [Migration Strategy](#12-migration-strategy)
13. [Key Design Decisions](#13-key-design-decisions)

---

## 1. Design Principles

### 1.1 UUID Primary Keys

All entities use **UUID v4** as primary keys instead of auto-incrementing integers. This provides:

- **Security**: No sequential ID leakage (e.g., `/api/users/1`, `/api/users/2`)
- **Distribution**: IDs can be generated client-side or in distributed systems without collision
- **Merging**: Simplifies data merging across environments
- **Sharding**: Future-proof for horizontal scaling

Implemented via `core/models.py`:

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
```

### 1.2 Soft Delete Pattern

Rather than permanent deletion, all major entities support **soft delete** via the `is_deleted` flag. This enables:

- Data recovery within 30-day window
- Audit trail preservation
- Referential integrity without cascading deletes
- Historical reporting accuracy

### 1.3 Arabic-First Localization

All content models include both English and Arabic fields (`name_ar`, `description_ar`, etc.). The platform defaults to Arabic (`LANGUAGE_CODE = 'ar'`) but supports seamless switching.

### 1.4 Timestamps

Every model includes `created_at` and `updated_at` for auditing, debugging, and analytics. Select transactional models use the lightweight `TimestampModel` (without soft delete) for performance.

---

## 2. Entity Relationship Overview

```
┌─────────────┐     ┌──────────────┐     ┌──────────────────┐
│    User     │────▶│    Store     │────▶│ StoreEmployee    │
└─────────────┘     └──────────────┘     └──────────────────┘
       │                   │
       │                   ▼
       │            ┌──────────────┐     ┌──────────────────┐
       │            │  Category    │────▶│    Product       │
       │            └──────────────┘     └──────────────────┘
       │                   │                   │
       │                   │              ┌────┴────┐
       │                   │              │         │
       │              ┌────┴────┐    ┌─────────┐  ┌──────────┐
       │              │         │    │Product  │  │ Inventory│
       │         ┌─────────┐  ┌───┴┐  │ Images  │  │ Stock    │
       │         │  Cart   │  │Cart│  └─────────┘  └──────────┘
       │         │         │  │Item│
       │         └─────────┘  └────┘         ┌──────────────────┐
       │              │                      │   OrderItem      │
       │              ▼                      └──────────────────┘
       │         ┌──────────┐                       ▲
       ├────────▶│  Order   │───────────────────────┘
       │         └──────────┘
       │              │
       │         ┌────┴─────┐
       │         │ Order    │
       │         │StatusLog │
       │         └──────────┘
       │              │
       ├──────────────┼──────────────────┐
       │              │                  │
       ▼              ▼                  ▼
┌──────────┐  ┌──────────────┐  ┌──────────────┐
│ Address  │  │ Transaction  │  │   Wallet     │
└──────────┘  └──────────────┘  └──────────────┘
       │
       ├──────────────────┬──────────────┬──────────────┐
       ▼                  ▼              ▼              ▼
┌──────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│ Driver   │  │  DriverShift │  │DriverLocation│  │  Review      │
└──────────┘  └──────────────┘  └──────────────┘  └──────────────┘
```

---

## 3. Core Models

### 3.1 User (`apps/accounts/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK, default=uuid4 | Primary key |
| `email` | EmailField | unique, not null | Login identifier |
| `phone` | CharField(20) | validated | Egyptian phone format |
| `username` | CharField(150) | unique, not null | Django requirement |
| `password` | CharField(128) | not null | Hashed password |
| `role` | CharField(20) | choices, default='customer' | `customer`, `driver`, `store_employee`, `admin` |
| `first_name` | CharField(150) | blank | English first name |
| `last_name` | CharField(150) | blank | English last name |
| `first_name_ar` | CharField(100) | blank | Arabic first name |
| `last_name_ar` | CharField(100) | blank | Arabic last name |
| `profile_image` | ImageField | null, blank | Avatar |
| `is_active` | BooleanField | default=True | Account active flag |
| `is_verified` | BooleanField | default=False | Phone verified |
| `is_staff` | BooleanField | default=False | Admin access |
| `is_superuser` | BooleanField | default=False | Superuser |
| `date_joined` | DateTimeField | auto_now_add | Registration date |
| `last_login` | DateTimeField | null | Last login timestamp |
| `created_at` | DateTimeField | auto_now_add | Record created |
| `updated_at` | DateTimeField | auto_now | Record updated |

**Indexes:**
- `email` (unique)
- `phone` (unique)
- `role`

**Key Decisions:**
- Uses `AbstractUser` from Django for built-in auth support
- `USERNAME_FIELD = 'email'` — login via email
- `REQUIRED_FIELDS = ['username', 'phone']`
- Role field for RBAC (not Django groups for simplicity)

### 3.2 OTP (`apps/accounts/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | FK(User) | CASCADE | Related user |
| `otp_type` | CharField(30) | choices | `phone_verification`, `password_reset`, `login` |
| `code` | CharField(6) | not null | 6-digit OTP |
| `phone` | CharField(20) | not null | Phone sent to |
| `is_used` | BooleanField | default=False | Already consumed |
| `expires_at` | DateTimeField | not null | Expiration timestamp |
| `created_at` | DateTimeField | auto_now_add | Inherited from BaseModel |

**Indexes:**
- (`user`, `otp_type`, `is_used`) — composite for lookup efficiency
- `expires_at` — for cleanup jobs

---

## 4. Store & Product Models

### 4.1 Store (`apps/stores/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `name` | CharField(200) | not null | English name |
| `name_ar` | CharField(200) | blank | Arabic name |
| `description` | TextField | blank | English description |
| `description_ar` | TextField | blank | Arabic description |
| `phone` | CharField(20) | not null | Contact phone |
| `email` | EmailField | blank | Contact email |
| `address` | TextField | not null | Physical address |
| `latitude` | Decimal(9,6) | null, blank | GPS latitude |
| `longitude` | Decimal(9,6) | null, blank | GPS longitude |
| `opening_time` | TimeField | not null | Opening hour |
| `closing_time` | TimeField | not null | Closing hour |
| `is_active` | BooleanField | default=True | Active flag |
| `delivery_radius_km` | Decimal(5,2) | default=5.0 | Service radius |
| `minimum_order` | Decimal(10,2) | default=30.0 | Min order amount |
| `delivery_fee` | Decimal(10,2) | default=10.0 | Flat delivery fee |
| `free_delivery_threshold` | Decimal(10,2) | null | Orders above this get free delivery |
| `commission_rate` | Decimal(5,2) | default=10.0 | Multi-vendor commission % |
| `logo` | ImageField | null, blank | Store logo |
| `cover_image` | ImageField | null, blank | Cover photo |
| `owner` | FK(User) | null, SET_NULL | Store owner (multi-vendor) |

**Indexes:**
- `is_active`
- `name`

**Key Properties:**
- `is_open`: Returns `True` if current time falls between `opening_time` and `closing_time`

### 4.2 StoreEmployee (`apps/stores/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | OneToOneField(User) | CASCADE | User account |
| `store` | FK(Store) | CASCADE | Assigned store |
| `role` | CharField(20) | choices | `manager`, `cashier`, `picker`, `packer` |
| `is_active` | BooleanField | default=True | Employment status |

**Indexes:**
- (`store`, `is_active`) — composite

### 4.3 OperatingHour (`apps/stores/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `store` | FK(Store) | CASCADE | Related store |
| `day_of_week` | IntegerField | choices | 0=Monday through 6=Sunday |
| `opening_time` | TimeField | not null | Opening time for day |
| `closing_time` | TimeField | not null | Closing time for day |
| `is_closed` | BooleanField | default=False | Closed all day |

### 4.4 ServiceArea (`apps/stores/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `store` | FK(Store) | CASCADE | Related store |
| `name` | CharField(100) | not null | Area name |
| `name_ar` | CharField(100) | blank | Arabic name |
| `boundary` | JSONField | not null | GeoJSON polygon |
| `delivery_fee` | Decimal(10,2) | null | Override fee for area |

### 4.5 Category (`apps/products/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `name` | CharField(200) | not null | English name |
| `name_ar` | CharField(200) | blank | Arabic name |
| `description` | TextField | blank | English description |
| `description_ar` | TextField | blank | Arabic description |
| `parent` | FK(self) | null, CASCADE | Self-referential parent |
| `image` | ImageField | null, blank | Category image |
| `is_active` | BooleanField | default=True | Visibility |
| `display_order` | IntegerField | default=0 | Sort order |

### 4.6 Product (`apps/products/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `store` | FK(Store) | CASCADE | Owning store |
| `category` | FK(Category) | null, SET_NULL | Product category |
| `name` | CharField(200) | not null | English name |
| `name_ar` | CharField(200) | blank | Arabic name |
| `description` | TextField | blank | Description |
| `description_ar` | TextField | blank | Arabic description |
| `sku` | CharField(50) | unique | Stock keeping unit |
| `barcode` | CharField(50) | null | Barcode |
| `price` | Decimal(10,2) | not null | Selling price |
| `compare_at_price` | Decimal(10,2) | null | Original/comparison price |
| `cost_price` | Decimal(10,2) | null | Purchase cost |
| `unit_type` | CharField(20) | choices | `piece`, `kg`, `gram`, `liter`, `ml`, `dozen` |
| `unit_value` | Decimal(10,2) | default=1 | Quantity per unit |
| `weight` | Decimal(10,3) | null | Product weight |
| `is_active` | BooleanField | default=True | Active flag |
| `is_featured` | BooleanField | default=False | Featured flag |
| `is_available` | BooleanField | default=True | In stock |
| `main_image` | ImageField | null | Primary image |
| `metadata` | JSONField | default=dict | Extensible metadata |
| `views_count` | IntegerField | default=0 | View counter |
| `orders_count` | IntegerField | default=0 | Order counter |

**Indexes:**
- (`store`, `is_active`) — composite
- (`category`, `is_active`) — composite
- `sku` (unique)

**Properties:**
- `discount_percentage`: Computed from `compare_at_price` vs `price`
- `is_on_sale`: True if `discount_percentage > 0`

### 4.7 ProductImage (`apps/products/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `product` | FK(Product) | CASCADE | Related product |
| `image` | ImageField | not null | Image file |
| `alt_text` | CharField(200) | blank | SEO alt text |
| `display_order` | IntegerField | default=0 | Sort order |

### 4.8 Inventory & Stock Models (`apps/inventory/models.py`)

#### InventoryStock

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `product` | OneToOneField(Product) | CASCADE | Related product |
| `quantity` | Decimal(12,3) | default=0 | Current stock |
| `reserved_quantity` | Decimal(12,3) | default=0 | Reserved for active orders |
| `low_stock_threshold` | Decimal(12,3) | default=10 | Alert threshold |
| `reorder_point` | Decimal(12,3) | null | Auto-reorder level |
| `warehouse_location` | CharField(100) | blank | Physical location |

**Indexes:**
- `product` (unique)
- `quantity` (for low-stock queries)

#### StockMovement

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `product` | FK(Product) | CASCADE | Related product |
| `movement_type` | CharField(20) | choices | `in`, `out`, `adjustment`, `return` |
| `quantity` | Decimal(12,3) | not null | Signed quantity |
| `reference_type` | CharField(50) | blank | Source type |
| `reference_id` | CharField(100) | blank | Source ID |
| `notes` | TextField | blank | Reason/notes |
| `created_by` | FK(User) | null, SET_NULL | Who performed |

#### InventoryAlert

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `product` | FK(Product) | CASCADE | Related product |
| `alert_type` | CharField(30) | choices | `low_stock`, `out_of_stock`, `expiring_soon` |
| `message` | TextField | not null | Alert message |
| `is_resolved` | BooleanField | default=False | Resolved flag |
| `resolved_at` | DateTimeField | null | When resolved |

### 4.9 Review (`apps/products/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `product` | FK(Product) | CASCADE | Related product |
| `user` | FK(User) | CASCADE | Review author |
| `order` | FK(Order) | null, SET_NULL | Related order |
| `rating` | IntegerField | 1-5 | Star rating |
| `title` | CharField(200) | blank | Review title |
| `comment` | TextField | blank | Review text |
| `is_approved` | BooleanField | default=False | Moderation status |

**Indexes:**
- (`product`, `is_approved`)
- (`user`, `product`) — unique together

---

## 5. Cart & Order Models

### 5.1 Cart (`apps/cart/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | FK(User) | CASCADE | Cart owner |
| `store` | FK(Store) | CASCADE | Store cart belongs to |
| `notes` | TextField | blank | Order notes |
| `coupon` | FK(Coupon) | null, SET_NULL | Applied coupon |
| `is_active` | BooleanField | default=True | Active/inactive |

**Constraints:**
- One active cart per user per store

### 5.2 CartItem (`apps/cart/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `cart` | FK(Cart) | CASCADE | Parent cart |
| `product` | FK(Product) | CASCADE | Product |
| `quantity` | Decimal(12,3) | not null | Quantity |
| `unit_price` | Decimal(10,2) | not null | Price at time of add |
| `total_price` | Decimal(12,2) | computed | `quantity * unit_price` |

**Constraints:**
- Unique product per cart

### 5.3 Order (`apps/orders/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `order_number` | CharField(20) | unique | Human-readable number |
| `user` | FK(User) | CASCADE | Customer |
| `store` | FK(Store) | CASCADE | Store |
| `driver` | FK(Driver) | null, SET_NULL | Assigned driver |
| `address` | FK(Address) | null, SET_NULL | Delivery address |
| `status` | CharField(20) | choices | Order status |
| `subtotal` | Decimal(12,2) | not null | Items total |
| `delivery_fee` | Decimal(10,2) | default=0 | Delivery charge |
| `discount_amount` | Decimal(12,2) | default=0 | Coupon discount |
| `tax_amount` | Decimal(12,2) | default=0 | Tax |
| `total_amount` | Decimal(12,2) | not null | Final total |
| `payment_method` | FK(PaymentMethod) | null | How paid |
| `payment_status` | CharField(20) | choices | `pending`, `paid`, `failed`, `refunded` |
| `coupon` | FK(Coupon) | null, SET_NULL | Applied coupon |
| `notes` | TextField | blank | Customer notes |
| `admin_notes` | TextField | blank | Internal notes |
| `cancellation_reason` | TextField | blank | Why cancelled |
| `scheduled_at` | DateTimeField | null | Scheduled delivery |
| `delivered_at` | DateTimeField | null | Actual delivery |
| `estimated_delivery_time` | IntegerField | null | Minutes estimate |

**Status Choices:**
```python
PENDING = 'pending'
CONFIRMED = 'confirmed'
PREPARING = 'preparing'
READY = 'ready'
ASSIGNED = 'assigned'
PICKED_UP = 'picked_up'
IN_TRANSIT = 'in_transit'
DELIVERED = 'delivered'
CANCELLED = 'cancelled'
```

**Indexes:**
- `order_number` (unique)
- (`user`, `status`)
- (`store`, `status`)
- (`driver`, `status`)
- `created_at`
- `status`

### 5.4 OrderItem (`apps/orders/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `order` | FK(Order) | CASCADE | Parent order |
| `product` | FK(Product) | null, SET_NULL | Product snapshot |
| `product_name` | CharField(200) | not null | Snapshot name |
| `product_name_ar` | CharField(200) | blank | Snapshot Arabic name |
| `product_image` | URLField | blank | Snapshot image |
| `quantity` | Decimal(12,3) | not null | Ordered quantity |
| `unit_price` | Decimal(10,2) | not null | Price snapshot |
| `total_price` | Decimal(12,2) | not null | `quantity * unit_price` |

### 5.5 OrderStatusLog (`apps/orders/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `order` | FK(Order) | CASCADE | Related order |
| `from_status` | CharField(20) | null | Previous status |
| `to_status` | CharField(20) | not null | New status |
| `changed_by` | FK(User) | null, SET_NULL | Who changed |
| `notes` | TextField | blank | Reason |
| `created_at` | DateTimeField | auto_now_add | Timestamp |

### 5.6 Address (`apps/addresses/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | FK(User) | CASCADE | Address owner |
| `label` | CharField(50) | not null | e.g., "Home", "Work" |
| `label_ar` | CharField(50) | blank | Arabic label |
| `full_address` | TextField | not null | Full address text |
| `full_address_ar` | TextField | blank | Arabic address |
| `apartment` | CharField(50) | blank | Apartment/floor |
| `latitude` | Decimal(9,6) | null | GPS latitude |
| `longitude` | Decimal(9,6) | null | GPS longitude |
| `is_default` | BooleanField | default=False | Default address |
| `delivery_instructions` | TextField | blank | Special instructions |
| `contact_phone` | CharField(20) | blank | Alternate phone |

**Indexes:**
- (`user`, `is_default`)

---

## 6. Payment Models

### 6.1 Wallet (`apps/payments/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | OneToOneField(User) | CASCADE | Wallet owner |
| `balance` | Decimal(12,2) | default=0 | Current balance |

### 6.2 Transaction (`apps/payments/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `wallet` | FK(Wallet) | CASCADE | Related wallet |
| `transaction_type` | CharField(20) | choices | `deposit`, `withdrawal`, `payment`, `refund`, `transfer`, `commission` |
| `amount` | Decimal(12,2) | not null | Transaction amount |
| `status` | CharField(20) | choices | `pending`, `completed`, `failed`, `cancelled` |
| `description` | TextField | blank | Human-readable |
| `reference` | CharField(100) | blank | External reference |
| `order` | FK(Order) | null, SET_NULL | Related order |
| `completed_at` | DateTimeField | null | Completion timestamp |

**Indexes:**
- (`wallet`, `status`)
- `transaction_type`
- `created_at`

### 6.3 PaymentMethod (`apps/payments/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `name` | CharField(50) | not null | Display name |
| `method_type` | CharField(30) | choices | `cod`, `vodafone_cash`, `instapay`, `wallet` |
| `is_active` | BooleanField | default=True | Active flag |
| `display_order` | IntegerField | default=0 | Sort order |
| `config` | JSONField | default=dict | Method-specific config |

### 6.4 Coupon (`apps/coupons/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `code` | CharField(20) | unique | Coupon code |
| `description` | TextField | blank | Description |
| `discount_type` | CharField(10) | choices | `percentage`, `fixed` |
| `discount_value` | Decimal(10,2) | not null | Amount or % |
| `minimum_order` | Decimal(10,2) | default=0 | Min order value |
| `maximum_discount` | Decimal(10,2) | null | Max discount cap |
| `usage_limit` | IntegerField | null | Total uses limit |
| `user_usage_limit` | IntegerField | default=1 | Per-user limit |
| `used_count` | IntegerField | default=0 | Times used |
| `is_active` | BooleanField | default=True | Active flag |
| `valid_from` | DateTimeField | not null | Start date |
| `valid_until` | DateTimeField | not null | End date |
| `store` | FK(Store) | null, CASCADE | Store-specific coupon |

### 6.5 CouponUsage (`apps/coupons/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `coupon` | FK(Coupon) | CASCADE | Used coupon |
| `user` | FK(User) | CASCADE | Who used it |
| `order` | FK(Order) | CASCADE | Applied to order |
| `discount_amount` | Decimal(12,2) | not null | Amount saved |

---

## 7. Driver Models

### 7.1 Driver (`apps/drivers/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | OneToOneField(User) | CASCADE | User account |
| `store` | FK(Store) | null, CASCADE | Primary store |
| `phone` | CharField(20) | not null | Contact phone |
| `is_online` | BooleanField | default=False | Online/offline |
| `is_available` | BooleanField | default=True | Accepting orders |
| `current_latitude` | Decimal(9,6) | null | Live location |
| `current_longitude` | Decimal(9,6) | null | Live location |
| `vehicle_type` | CharField(20) | choices | `motorcycle`, `bicycle`, `car`, `on_foot` |
| `vehicle_plate` | CharField(20) | blank | License plate |
| `license_number` | CharField(50) | blank | Driving license |
| `license_expiry` | DateField | null | License expiry |
| `id_number` | CharField(20) | blank | National ID |
| `is_verified` | BooleanField | default=False | Documents verified |
| `rating` | Decimal(3,2) | default=0.0 | Average rating |
| `total_deliveries` | IntegerField | default=0 | Completed deliveries |
| `total_earnings` | Decimal(12,2) | default=0 | Lifetime earnings |
| `wallet` | OneToOneField(Wallet) | CASCADE | Earnings wallet |

**Indexes:**
- `is_online`
- (`store`, `is_online`)

### 7.2 DriverShift (`apps/drivers/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `driver` | FK(Driver) | CASCADE | Related driver |
| `start_time` | DateTimeField | not null | Shift start |
| `end_time` | DateTimeField | null | Shift end |
| `status` | CharField(20) | choices | `active`, `completed`, `cancelled` |
| `orders_delivered` | IntegerField | default=0 | During shift |
| `earnings` | Decimal(12,2) | default=0 | Shift earnings |

### 7.3 DriverLocation (`apps/drivers/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `driver` | FK(Driver) | CASCADE | Related driver |
| `latitude` | Decimal(9,6) | not null | GPS latitude |
| `longitude` | Decimal(9,6) | not null | GPS longitude |
| `accuracy` | FloatField | null | GPS accuracy |
| `bearing` | FloatField | null | Direction |
| `speed` | FloatField | null | Speed |
| `timestamp` | DateTimeField | auto_now_add | Location time |

**Index:**
- `timestamp` (for cleanup)
- (`driver`, `timestamp`)

---

## 8. Notification Models

### 8.1 Notification (`apps/notifications/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | FK(User) | CASCADE | Recipient |
| `notification_type` | CharField(30) | choices | `order`, `promotion`, `system`, `driver`, `wallet` |
| `title` | CharField(200) | not null | Notification title |
| `title_ar` | CharField(200) | blank | Arabic title |
| `body` | TextField | not null | Notification body |
| `body_ar` | TextField | blank | Arabic body |
| `data` | JSONField | default=dict | Payload data |
| `image_url` | URLField | blank | Optional image |
| `is_read` | BooleanField | default=False | Read status |
| `read_at` | DateTimeField | null | When read |
| `sent_at` | DateTimeField | null | When sent via FCM |

**Indexes:**
- (`user`, `is_read`)
- (`user`, `created_at`)
- `notification_type`

### 8.2 Device (`apps/notifications/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | FK(User) | CASCADE | Device owner |
| `fcm_token` | TextField | not null | Firebase token |
| `device_type` | CharField(10) | choices | `ios`, `android`, `web` |
| `device_name` | CharField(200) | blank | Device model |
| `is_active` | BooleanField | default=True | Active token |
| `last_used_at` | DateTimeField | auto_now | Last notification |

**Index:**
- `fcm_token` (unique)

---

## 9. CMS Models

### 9.1 Banner (`apps/cms/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `title` | CharField(200) | not null | Banner title |
| `title_ar` | CharField(200) | blank | Arabic title |
| `subtitle` | CharField(500) | blank | Subtitle |
| `subtitle_ar` | CharField(500) | blank | Arabic subtitle |
| `image` | ImageField | not null | Image file |
| `image_ar` | ImageField | null, blank | RTL variant |
| `link_url` | URLField | blank | Click target |
| `link_type` | CharField(50) | choices | `product`, `category`, `store`, `external`, `none` |
| `position` | CharField(30) | choices | `home_top`, `home_middle`, `category_top`, `store_top` |
| `display_order` | IntegerField | default=0 | Sort order |
| `is_active` | BooleanField | default=True | Active flag |
| `valid_from` | DateTimeField | null | Schedule start |
| `valid_until` | DateTimeField | null | Schedule end |

**Index:**
- (`position`, `is_active`)

### 9.2 StaticPage (`apps/cms/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `slug` | SlugField(100) | unique | URL slug |
| `title` | CharField(200) | not null | Page title |
| `title_ar` | CharField(200) | blank | Arabic title |
| `content` | TextField | not null | Page content |
| `content_ar` | TextField | blank | Arabic content |
| `meta_description` | CharField(500) | blank | SEO meta |
| `is_published` | BooleanField | default=True | Published flag |
| `show_in_menu` | BooleanField | default=False | Menu visibility |
| `display_order` | IntegerField | default=0 | Menu sort |

### 9.3 FAQ (`apps/cms/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `question` | CharField(500) | not null | English question |
| `question_ar` | CharField(500) | blank | Arabic question |
| `answer` | TextField | not null | Answer |
| `answer_ar` | TextField | blank | Arabic answer |
| `category` | CharField(100) | blank | FAQ category |
| `display_order` | IntegerField | default=0 | Sort |
| `is_active` | BooleanField | default=True | Active |

### 9.4 Announcement (`apps/cms/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `title` | CharField(200) | not null | Title |
| `title_ar` | CharField(200) | blank | Arabic title |
| `message` | TextField | not null | Body |
| `message_ar` | TextField | blank | Arabic body |
| `priority` | CharField(10) | choices | `low`, `medium`, `high`, `critical` |
| `target_role` | CharField(20) | null, blank | Role-specific |
| `is_active` | BooleanField | default=True | Active |
| `valid_from` | DateTimeField | null | Schedule |
| `valid_until` | DateTimeField | null | Expiry |

---

## 10. Audit & Settings Models

### 10.1 AuditLog (`apps/audit/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | FK(User) | null, SET_NULL | Who performed |
| `action` | CharField(30) | choices | `create`, `update`, `delete`, `login`, `logout`, `password_change`, `permission_change` |
| `resource_type` | CharField(100) | not null | Affected model |
| `resource_id` | CharField(100) | not null | Affected record ID |
| `changes` | JSONField | default=dict | Field changes |
| `ip_address` | GenericIPAddressField | null | Request IP |
| `user_agent` | TextField | blank | Browser info |

**Indexes:**
- (`user`, `action`)
- (`resource_type`, `resource_id`)
- `created_at`

### 10.2 SecurityEvent (`apps/audit/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `user` | FK(User) | CASCADE | Affected user |
| `event_type` | CharField(30) | choices | `failed_login`, `account_locked`, `suspicious_activity`, `brute_force` |
| `description` | TextField | not null | Event details |
| `ip_address` | GenericIPAddressField | not null | Source IP |
| `user_agent` | TextField | blank | Browser info |
| `is_resolved` | BooleanField | default=False | Resolved status |

### 10.3 PlatformSetting (`apps/settings_app/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `key` | CharField(100) | unique | Setting key |
| `value` | JSONField | default=dict | Setting value |
| `description` | TextField | blank | Description |

### 10.4 StoreMode (`apps/settings_app/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `current_mode` | CharField(20) | choices | `single_store`, `multi_vendor` |
| `allow_mode_switch` | BooleanField | default=True | Toggle allowed |
| `default_commission_rate` | Decimal(5,2) | default=10.0 | Default commission % |

### 10.5 FeatureFlag (`apps/settings_app/models.py`)

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| `id` | UUID | PK | Primary key |
| `name` | CharField(100) | unique | Flag name |
| `is_enabled` | BooleanField | default=False | On/off |
| `description` | TextField | blank | Description |
| `rollout_percentage` | IntegerField | default=100 | Gradual rollout % |

---

## 11. Indexes & Performance

### 11.1 Composite Index Strategy

| Table | Index | Reason |
|-------|-------|--------|
| `orders` | (`user`, `status`) | Customer order history filtered by status |
| `orders` | (`store`, `status`) | Store dashboard order list |
| `orders` | (`driver`, `status`) | Driver active deliveries |
| `order_items` | (`order`) | Order detail loading |
| `products` | (`store`, `is_active`) | Store product listing |
| `products` | (`category`, `is_active`) | Category product listing |
| `cart` | (`user`, `is_active`) | Active cart lookup |
| `inventory_stock` | (`quantity`) | Low stock queries |
| `notifications` | (`user`, `is_read`) | Unread count |

### 11.2 Partial Indexes

PostgreSQL partial indexes for common filtered queries:

```sql
-- Active orders only
CREATE INDEX idx_active_orders ON orders_order (store_id, status) 
WHERE status NOT IN ('delivered', 'cancelled');

-- Low stock products
CREATE INDEX idx_low_stock ON inventory_stock (product_id, quantity)
WHERE quantity <= low_stock_threshold;

-- Read notifications
CREATE INDEX idx_unread_notifications ON notifications_notification (user_id, created_at)
WHERE is_read = FALSE;
```

### 11.3 JSON Field Indexing

For `metadata` JSONField on Product:

```sql
-- GIN index for JSON queries
CREATE INDEX idx_product_metadata_gin ON products_product USING GIN (metadata);

-- Example queries:
-- Product::objects::filter(metadata__brand='Nestle')
-- Product::objects::filter(metadata__organic=True)
```

---

## 12. Migration Strategy

### 12.1 Initial Migration

1. All migrations are generated via `python manage.py makemigrations`
2. Initial migration creates all 25+ tables in a single migration batch
3. Data migrations for seed data (default store, platform settings)

### 12.2 Future Migrations

- **Forward-only**: Never squash migrations that haven't been applied to production
- **Zero-downtime**: For large tables, break migrations into:
  1. Schema change (nullable/new columns)
  2. Data backfill (management command)
  3. Schema finalize (add NOT NULL, unique constraints)

### 12.3 Migration Commands

```bash
# Generate migrations
python manage.py makemigrations

# Apply to dev
python manage.py migrate

# View SQL
python manage.py sqlmigrate <app_name> <migration_number>

# Fake a migration (for existing databases)
python manage.py migrate --fake

# List unapplied
python manage.py showmigrations
```

### 12.4 Rollback Strategy

```bash
# Rollback last migration
python manage.py migrate <app_name> <previous_migration>

# Rollback all migrations for an app
python manage.py migrate <app_name> zero
```

---

## 13. Key Design Decisions

### 13.1 UUIDs vs Auto-Increment IDs

**Decision**: UUID v4 for all primary keys.
**Rationale**: Security (no sequential guessing), distributed-friendly, merge-friendly.
**Trade-off**: 16-byte storage vs 4-byte integer, slightly slower B-tree inserts.

### 13.2 Soft Delete vs Hard Delete

**Decision**: Soft delete via `is_deleted` flag on `BaseModel`.
**Rationale**: Audit trail, data recovery, referential integrity.
**Implementation**:
- All queries include `is_deleted=False` filter by default (via custom manager)
- Admin interface shows deleted records with restore option
- Background job permanently deletes records older than 30 days

### 13.3 JSONField for Extensible Data

**Decision**: Use `JSONField` for product metadata, settings, and payment config.
**Rationale**: Flexible schema without migrations for vendor-specific product attributes.
**Trade-off**: No referential integrity, harder to query without GIN indexes.

### 13.4 Price Snapshot in Order Items

**Decision**: Order items store `unit_price` and `product_name` as snapshots.
**Rationale**: Prices and product names change. Orders must reflect historical values for accounting and customer records.

### 13.5 Separate Inventory Model

**Decision**: Inventory is a separate model (not a field on Product).
**Rationale**: Separation of concerns. Product belongs to catalog; inventory belongs to warehouse management. Enables independent scaling and caching.

### 13.6 Arabic-First Fields

**Decision**: Every user-facing content model has `_ar` suffix fields.
**Rationale**: Egypt market requires Arabic-first UX. English fields serve as fallback and for non-Arabic admin users.

### 13.7 Order Status as State Machine

**Decision**: Explicit status transitions with `OrderStatusLog` tracking.
**Rationale**: Audit trail for every status change, enables analytics on order flow, debuggable state transitions.

### 13.8 GeoJSON for Delivery Areas

**Decision**: Service areas stored as GeoJSON polygons in `JSONField`.
**Rationale**: PostgreSQL supports GeoJSON queries, flexible polygon definition, industry standard for geospatial data.

---

## Related Documents

- [Phase 1: Technical Analysis](/docs/phase-1-technical-analysis.md)
- [Phase 2: System Architecture](/docs/phase-2-system-architecture.md)
- [Phase 4: Backend Foundation](/docs/phase-4-backend-foundation.md)
- [ADR-0001: Monorepo Structure](/docs/adr/0001-monorepo-structure.md)
- [ADR-0002: Clean Architecture](/docs/adr/0002-clean-architecture.md)
