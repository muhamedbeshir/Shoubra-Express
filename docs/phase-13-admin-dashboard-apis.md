# Phase 13: Admin Dashboard APIs

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 13 — Admin Dashboard API Reference
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Dashboard Analytics](#2-dashboard-analytics)
3. [User Management](#3-user-management)
4. [Store Management](#4-store-management)
5. [Product & Category Management](#5-product--category-management)
6. [Order Management](#6-order-management)
7. [Payment & Wallet Management](#7-payment--wallet-management)
8. [CMS Management](#8-cms-management)
9. [Settings & Configuration](#9-settings--configuration)
10. [Audit Logs](#10-audit-logs)
11. [Security Management](#11-security-management)

---

## 1. Overview

All Admin Dashboard APIs are prefixed with `/api/v1/admin/` and require **Admin** role (`is_staff=True`). These endpoints power the existing HTML/CSS admin dashboard prototypes and provide CRUD operations for all platform entities.

**Authentication:** Bearer JWT token with admin role
**Base URL:** `/api/v1/admin/`

---

## 2. Dashboard Analytics

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/dashboard/overview/` | Main dashboard KPIs |
| GET | `/api/v1/admin/dashboard/revenue/` | Revenue analytics |
| GET | `/api/v1/admin/dashboard/orders/` | Order analytics |
| GET | `/api/v1/admin/dashboard/users/` | User growth analytics |
| GET | `/api/v1/admin/dashboard/stores/` | Store performance (multi-vendor) |
| GET | `/api/v1/admin/dashboard/drivers/` | Driver performance |

### Dashboard Overview

```json
GET /api/v1/admin/dashboard/overview/
{
    "success": true,
    "data": {
        "today": {
            "orders": 145,
            "revenue": "12500.00",
            "new_users": 23,
            "active_drivers": 12
        },
        "this_week": {
            "orders": 980,
            "revenue": "87500.00",
            "growth_percentage": 12.5
        },
        "this_month": {
            "orders": 4200,
            "revenue": "378000.00",
            "new_stores": 3
        },
        "quick_stats": {
            "total_users": 12500,
            "total_stores": 15,
            "total_drivers": 45,
            "total_orders": 45200,
            "total_revenue": "4520000.00",
            "average_order_value": "85.50",
            "pending_orders": 23,
            "cancellation_rate": "3.2%"
        },
        "recent_orders": [
            {
                "id": "uuid",
                "order_number": "SE-20260619-00001",
                "user": {"email": "user@example.com"},
                "status": "pending",
                "total_amount": "181.00",
                "created_at": "2026-06-19T18:30:00+02:00"
            }
        ]
    }
}
```

---

## 3. User Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/users/` | List all users (filtered, paginated) |
| GET | `/api/v1/admin/users/{id}/` | User detail |
| POST | `/api/v1/admin/users/` | Create user |
| PATCH | `/api/v1/admin/users/{id}/` | Update user |
| DELETE | `/api/v1/admin/users/{id}/` | Soft-delete user |
| POST | `/api/v1/admin/users/{id}/restore/` | Restore user |
| POST | `/api/v1/admin/users/{id}/toggle-active/` | Activate/deactivate user |
| POST | `/api/v1/admin/users/{id}/change-role/` | Change user role |
| GET | `/api/v1/admin/users/{id}/orders/` | User's order history |
| GET | `/api/v1/admin/users/export/` | Export users CSV |

### Query Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `search` | string | Search by email, name, phone |
| `role` | string | Filter by role |
| `is_active` | boolean | Active/inactive |
| `is_verified` | boolean | Verified/unverified |
| `date_from` | date | Registration date from |
| `date_to` | date | Registration date to |
| `page` | int | Page number |
| `page_size` | int | Items per page |

---

## 4. Store Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/stores/` | List all stores |
| GET | `/api/v1/admin/stores/{id}/` | Store detail |
| POST | `/api/v1/admin/stores/` | Create store |
| PATCH | `/api/v1/admin/stores/{id}/` | Update store |
| DELETE | `/api/v1/admin/stores/{id}/` | Soft-delete store |
| POST | `/api/v1/admin/stores/{id}/restore/` | Restore store |
| POST | `/api/v1/admin/stores/{id}/toggle-active/` | Activate/deactivate |
| GET | `/api/v1/admin/stores/{id}/employees/` | Store employees |
| GET | `/api/v1/admin/stores/{id}/orders/` | Store orders |
| GET | `/api/v1/admin/stores/{id}/products/` | Store products |
| GET | `/api/v1/admin/stores/{id}/revenue/` | Store revenue |

---

## 5. Product & Category Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/categories/` | List categories |
| POST | `/api/v1/admin/categories/` | Create category |
| PATCH | `/api/v1/admin/categories/{id}/` | Update category |
| DELETE | `/api/v1/admin/categories/{id}/` | Delete category |
| POST | `/api/v1/admin/categories/reorder/` | Reorder categories |
| GET | `/api/v1/admin/products/` | List all products |
| POST | `/api/v1/admin/products/` | Create product |
| PATCH | `/api/v1/admin/products/{id}/` | Update product |
| DELETE | `/api/v1/admin/products/{id}/` | Soft-delete product |
| POST | `/api/v1/admin/products/bulk/` | Bulk create |
| POST | `/api/v1/admin/products/bulk-price/` | Bulk price update |

---

## 6. Order Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/orders/` | List all orders |
| GET | `/api/v1/admin/orders/{id}/` | Order detail |
| POST | `/api/v1/admin/orders/{id}/status/` | Update order status |
| POST | `/api/v1/admin/orders/{id}/assign-driver/` | Assign driver |
| POST | `/api/v1/admin/orders/{id}/cancel/` | Cancel order |
| GET | `/api/v1/admin/orders/export/` | Export orders CSV |

### Filters

| Parameter | Type | Description |
|-----------|------|-------------|
| `status` | string | Order status filter |
| `payment_status` | string | Payment status |
| `store_id` | uuid | Filter by store |
| `driver_id` | uuid | Filter by driver |
| `date_from` | date | Order date from |
| `date_to` | date | Order date to |
| `min_amount` | decimal | Min order amount |
| `max_amount` | decimal | Max order amount |

---

## 7. Payment & Wallet Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/payments/methods/` | List payment methods |
| POST | `/api/v1/admin/payments/methods/` | Create payment method |
| PATCH | `/api/v1/admin/payments/methods/{id}/` | Update payment method |
| GET | `/api/v1/admin/payments/transactions/` | All transactions |
| GET | `/api/v1/admin/payments/transactions/{id}/` | Transaction detail |
| GET | `/api/v1/admin/wallets/` | List all wallets |
| GET | `/api/v1/admin/wallets/{id}/` | Wallet detail |
| POST | `/api/v1/admin/wallets/{id}/adjust/` | Adjust wallet balance |
| GET | `/api/v1/admin/wallets/{id}/transactions/` | Wallet transactions |
| POST | `/api/v1/admin/orders/{id}/refund/` | Process refund |

---

## 8. CMS Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/cms/banners/` | List banners |
| POST | `/api/v1/admin/cms/banners/` | Create banner |
| PATCH | `/api/v1/admin/cms/banners/{id}/` | Update banner |
| DELETE | `/api/v1/admin/cms/banners/{id}/` | Delete banner |
| POST | `/api/v1/admin/cms/banners/reorder/` | Reorder banners |
| GET | `/api/v1/admin/cms/pages/` | List static pages |
| POST | `/api/v1/admin/cms/pages/` | Create page |
| PATCH | `/api/v1/admin/cms/pages/{id}/` | Update page |
| DELETE | `/api/v1/admin/cms/pages/{id}/` | Delete page |
| GET | `/api/v1/admin/cms/faqs/` | List FAQs |
| POST | `/api/v1/admin/cms/faqs/` | Create FAQ |
| PATCH | `/api/v1/admin/cms/faqs/{id}/` | Update FAQ |
| DELETE | `/api/v1/admin/cms/faqs/{id}/` | Delete FAQ |
| GET | `/api/v1/admin/cms/announcements/` | List announcements |
| POST | `/api/v1/admin/cms/announcements/` | Create announcement |

---

## 9. Settings & Configuration

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/settings/` | List all platform settings |
| PATCH | `/api/v1/admin/settings/{key}/` | Update setting |
| GET | `/api/v1/admin/settings/store-mode/` | Get store mode |
| POST | `/api/v1/admin/settings/store-mode/switch/` | Switch store mode |
| GET | `/api/v1/admin/settings/feature-flags/` | List feature flags |
| PATCH | `/api/v1/admin/settings/feature-flags/{id}/` | Toggle flag |
| GET | `/api/v1/admin/settings/drivers/` | Driver settings |
| GET | `/api/v1/admin/settings/payments/` | Payment configuration |

### Store Mode Response

```json
GET /api/v1/admin/settings/store-mode/
{
    "success": true,
    "data": {
        "current_mode": "single_store",
        "allow_mode_switch": true,
        "default_commission_rate": "10.00",
        "stores_count": 1,
        "can_switch": true
    }
}
```

---

## 10. Audit Logs

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/audit-logs/` | List audit logs (paginated) |
| GET | `/api/v1/admin/audit-logs/{id}/` | Log detail |
| GET | `/api/v1/admin/audit-logs/export/` | Export audit logs |

### Query Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `user_id` | uuid | Filter by user |
| `action` | string | Filter by action type |
| `resource_type` | string | Filter by resource |
| `date_from` | date | Date range start |
| `date_to` | date | Date range end |

---

## 11. Security Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/admin/security/events/` | List security events |
| GET | `/api/v1/admin/security/events/{id}/` | Event detail |
| POST | `/api/v1/admin/security/events/{id}/resolve/` | Resolve event |
| GET | `/api/v1/admin/security/events/summary/` | Security summary |

---

## Related Documents

- [Phase 2: System Architecture](/docs/phase-2-system-architecture.md)
- [Phase 6: Store Management](/docs/phase-6-store-management.md)
- [Phase 10: Payments](/docs/phase-10-payments.md)
- [Phase 14: Store Dashboard APIs](/docs/phase-14-store-dashboard-apis.md)
