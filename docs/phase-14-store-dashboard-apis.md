# Phase 14: Store Dashboard APIs

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 14 — Store Dashboard API Reference
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Dashboard Overview](#2-dashboard-overview)
3. [Order Management](#3-order-management)
4. [Product Management](#4-product-management)
5. [Inventory Management](#5-inventory-management)
6. [Customer Management](#6-customer-management)
7. [Coupon Management](#7-coupon-management)
8. [Staff Management](#8-staff-management)
9. [Reports & Analytics](#9-reports--analytics)
10. [Store Settings](#10-store-settings)

---

## 1. Overview

Store Dashboard APIs power the store employee dashboard (the HTML/CSS prototypes at `/store/`). All endpoints require **Store Employee** or **Admin** role and are scoped to the employee's assigned store.

**Authentication:** Bearer JWT token with store_employee/admin role
**Base URL:** `/api/v1/stores/`
**Scope:** All data is automatically scoped to the employee's store

---

## 2. Dashboard Overview

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/dashboard/overview/` | Today's KPIs |
| GET | `/api/v1/stores/dashboard/today/` | Today's detailed stats |
| GET | `/api/v1/stores/dashboard/weekly/` | Weekly comparison |

### Overview Response

```json
GET /api/v1/stores/dashboard/overview/
{
    "success": true,
    "data": {
        "today": {
            "total_orders": 45,
            "pending_orders": 5,
            "preparing_orders": 8,
            "ready_orders": 3,
            "delivered_orders": 29,
            "total_revenue": "5620.00",
            "cancelled_orders": 2
        },
        "store_status": {
            "is_open": true,
            "opens_at": "08:00",
            "closes_at": "23:00",
            "current_time": "18:30"
        },
        "inventory_alerts": {
            "low_stock": 3,
            "out_of_stock": 1
        },
        "recent_orders": [
            {
                "id": "uuid",
                "order_number": "SE-20260619-00152",
                "customer_name": "Ahmed Ali",
                "items_count": 6,
                "total": "181.00",
                "status": "preparing",
                "time_elapsed": "15 min"
            }
        ]
    }
}
```

---

## 3. Order Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/orders/` | List store orders |
| GET | `/api/v1/stores/orders/{id}/` | Order detail |
| POST | `/api/v1/stores/orders/{id}/confirm/` | Confirm order |
| POST | `/api/v1/stores/orders/{id}/start-preparing/` | Start preparing |
| POST | `/api/v1/stores/orders/{id}/mark-ready/` | Mark as ready |
| POST | `/api/v1/stores/orders/{id}/cancel/` | Cancel order |
| GET | `/api/v1/stores/orders/active/` | Active orders (pending/preparing/ready) |
| GET | `/api/v1/stores/orders/history/` | Completed/cancelled orders |

### Filters

| Parameter | Type | Description |
|-----------|------|-------------|
| `status` | string | Filter by status |
| `date_from` | date | Order date from |
| `date_to` | date | Order date to |
| `search` | string | Search order number |
| `payment_status` | string | Payment status |
| `sort_by` | string | created_at, total_amount, status |

### Order Detail

```json
GET /api/v1/stores/orders/{id}/
{
    "success": true,
    "data": {
        "order_number": "SE-20260619-00152",
        "status": "preparing",
        "customer": {
            "id": "uuid",
            "name": "Ahmed Ali",
            "phone": "+201234567890"
        },
        "delivery_address": {
            "full_address": "15 Shoubra Street, Cairo",
            "apartment": "4th floor, Apt 8",
            "latitude": 30.1219,
            "longitude": 31.2565
        },
        "payment": {
            "method": "Cash on Delivery",
            "status": "pending"
        },
        "items": [
            {
                "product_name": "Fresh Tomato - 1kg",
                "quantity": 2,
                "unit_price": "25.00",
                "total_price": "50.00"
            },
            {
                "product_name": "Milk - 1L",
                "quantity": 1,
                "unit_price": "32.00",
                "total_price": "32.00"
            }
        ],
        "summary": {
            "subtotal": "150.00",
            "delivery_fee": "10.00",
            "discount": "-15.00",
            "tax": "18.90",
            "total": "163.90"
        },
        "timeline": {
            "ordered_at": "2026-06-19T18:30:00+02:00",
            "confirmed_at": "2026-06-19T18:32:00+02:00",
            "preparing_since": "2026-06-19T18:35:00+02:00",
            "estimated_ready": "2026-06-19T18:50:00+02:00"
        },
        "driver": null
    }
}
```

---

## 4. Product Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/products/` | List store products |
| POST | `/api/v1/stores/products/` | Create product |
| GET | `/api/v1/stores/products/{id}/` | Product detail |
| PATCH | `/api/v1/stores/products/{id}/` | Update product |
| DELETE | `/api/v1/stores/products/{id}/` | Soft-delete product |
| POST | `/api/v1/stores/products/{id}/toggle-active/` | Toggle active |
| POST | `/api/v1/stores/products/{id}/toggle-featured/` | Toggle featured |
| POST | `/api/v1/stores/products/bulk/` | Bulk create |
| POST | `/api/v1/stores/products/{id}/images/` | Upload image |
| DELETE | `/api/v1/stores/products/{id}/images/{img_id}/` | Delete image |
| POST | `/api/v1/stores/products/import/` | Import from CSV |
| GET | `/api/v1/stores/products/export/` | Export to CSV |

### Filters

| Parameter | Type | Description |
|-----------|------|-------------|
| `category_id` | uuid | Filter by category |
| `search` | string | Search name, sku |
| `is_active` | boolean | Active products |
| `is_featured` | boolean | Featured products |
| `min_price` | decimal | Min price |
| `max_price` | decimal | Max price |
| `low_stock` | boolean | Low stock items |

---

## 5. Inventory Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/inventory/` | List inventory |
| GET | `/api/v1/stores/inventory/{id}/` | Product stock detail |
| POST | `/api/v1/stores/inventory/adjust/` | Adjust stock |
| POST | `/api/v1/stores/inventory/{id}/set-threshold/` | Set low stock threshold |
| GET | `/api/v1/stores/inventory/movements/` | Stock movement history |
| GET | `/api/v1/stores/inventory/alerts/` | Alerts (low stock, out of stock) |
| GET | `/api/v1/stores/inventory/report/` | Inventory valuation report |

### Stock Adjustment

```json
POST /api/v1/stores/inventory/adjust/
{
    "product_id": "uuid",
    "quantity": 50,
    "movement_type": "in",
    "notes": "New shipment from supplier"
}

Response 200:
{
    "success": true,
    "data": {
        "product_name": "Fresh Tomato - 1kg",
        "previous_quantity": 150,
        "new_quantity": 200,
        "movement": {
            "type": "in",
            "quantity": 50,
            "timestamp": "2026-06-19T18:30:00+02:00"
        }
    }
}
```

---

## 6. Customer Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/customers/` | List store customers |
| GET | `/api/v1/stores/customers/{id}/` | Customer detail |
| GET | `/api/v1/stores/customers/{id}/orders/` | Customer order history |
| GET | `/api/v1/stores/customers/top/` | Top customers by spend |
| GET | `/api/v1/stores/customers/new/` | New customers this month |

### Customer Detail

```json
GET /api/v1/stores/customers/{id}/
{
    "success": true,
    "data": {
        "id": "uuid",
        "name": "Ahmed Ali",
        "phone": "+201234567890",
        "email": "ahmed@example.com",
        "total_orders": 45,
        "total_spent": "3850.00",
        "average_order_value": "85.56",
        "last_order_date": "2026-06-19T18:30:00+02:00",
        "favorite_category": "Fresh Vegetables",
        "recent_orders": [
            {
                "order_number": "SE-20260619-00152",
                "total": "181.00",
                "status": "delivered",
                "created_at": "2026-06-19T18:30:00+02:00"
            }
        ]
    }
}
```

---

## 7. Coupon Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/coupons/` | List store coupons |
| POST | `/api/v1/stores/coupons/` | Create coupon |
| GET | `/api/v1/stores/coupons/{id}/` | Coupon detail |
| PATCH | `/api/v1/stores/coupons/{id}/` | Update coupon |
| DELETE | `/api/v1/stores/coupons/{id}/` | Delete coupon |
| GET | `/api/v1/stores/coupons/{id}/usage/` | Coupon usage stats |

### Coupon Create

```json
POST /api/v1/stores/coupons/
{
    "code": "WELCOME10",
    "discount_type": "percentage",
    "discount_value": 10,
    "maximum_discount": "50.00",
    "minimum_order": "100.00",
    "usage_limit": 100,
    "user_usage_limit": 1,
    "valid_from": "2026-06-01T00:00:00+02:00",
    "valid_until": "2026-07-01T00:00:00+02:00"
}

Response 201:
{
    "success": true,
    "data": {
        "id": "uuid",
        "code": "WELCOME10",
        "discount_type": "percentage",
        "discount_value": "10.00",
        "status": "active",
        "used_count": 0
    }
}
```

---

## 8. Staff Management

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/employees/` | List employees |
| POST | `/api/v1/stores/employees/` | Add employee |
| GET | `/api/v1/stores/employees/{id}/` | Employee detail |
| PATCH | `/api/v1/stores/employees/{id}/` | Update employee role |
| DELETE | `/api/v1/stores/employees/{id}/` | Remove employee |
| POST | `/api/v1/stores/employees/{id}/toggle-active/` | Activate/deactivate |

---

## 9. Reports & Analytics

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/reports/sales/` | Sales report |
| GET | `/api/v1/stores/reports/products/` | Product performance |
| GET | `/api/v1/stores/reports/categories/` | Category performance |
| GET | `/api/v1/stores/reports/daily/` | Daily sales summary |
| GET | `/api/v1/stores/reports/hourly/` | Hourly order distribution |
| GET | `/api/v1/stores/reports/export/` | Export report CSV |

### Sales Report

```json
GET /api/v1/stores/reports/sales/?date_from=2026-06-01&date_to=2026-06-19
{
    "success": true,
    "data": {
        "summary": {
            "total_orders": 420,
            "total_revenue": "37800.00",
            "average_order_value": "90.00",
            "total_delivery_fees": "4200.00",
            "total_discounts": "2800.00"
        },
        "daily_breakdown": [
            {
                "date": "2026-06-19",
                "orders": 45,
                "revenue": "5620.00",
                "avg_order": "124.89"
            }
        ],
        "top_products": [
            {
                "product_name": "Fresh Tomato - 1kg",
                "quantity_sold": 450,
                "revenue": "11250.00"
            }
        ],
        "payment_methods": {
            "cod": 280,
            "wallet": 100,
            "vodafone_cash": 40
        }
    }
}
```

---

## 10. Store Settings

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/v1/stores/settings/` | Get store settings |
| PATCH | `/api/v1/stores/settings/` | Update store settings |
| GET | `/api/v1/stores/hours/` | Get operating hours |
| PUT | `/api/v1/stores/hours/` | Update operating hours |
| GET | `/api/v1/stores/areas/` | List service areas |
| POST | `/api/v1/stores/areas/` | Add service area |
| DELETE | `/api/v1/stores/areas/{id}/` | Remove service area |

---

## Related Documents

- [Phase 6: Store Management](/docs/phase-6-store-management.md)
- [Phase 7: Product Management](/docs/phase-7-product-management.md)
- [Phase 9: Orders System](/docs/phase-9-orders-system.md)
- [Phase 13: Admin Dashboard APIs](/docs/phase-13-admin-dashboard-apis.md)
