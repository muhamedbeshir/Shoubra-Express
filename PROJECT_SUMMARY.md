# Shoubra Express — Project Summary

> **Generated:** June 20, 2026
> **Version:** 1.0.0

---

## Project Overview

**Shoubra Express** is a hyperlocal grocery delivery platform serving the Shoubra district of Cairo, Egypt. The platform connects customers with local grocery stores via a mobile app, enabling real-time ordering, tracking, and delivery management. The system is built as a **monorepo** containing five sub-applications sharing a unified backend API.

### Key Differentiators
- **Hyperlocal focus**: Optimized for dense urban delivery within specific districts
- **Multi-store support**: Single-store or marketplace mode via toggle
- **Arabic-first UX**: Full RTL support with Arabic localization
- **Real-time tracking**: Live driver location and order status updates
- **Background services**: Driver app maintains location updates while minimized

---

## Architecture Summary

| Aspect | Detail |
|--------|--------|
| **Repository Structure** | Monorepo with 5 sub-applications |
| **Backend Pattern** | Clean Architecture (Django REST Framework) |
| **Mobile Architecture** | Clean Architecture (Riverpod + GoRouter) |
| **API Style** | RESTful JSON API under `/api/v1/` |
| **Auth** | JWT (access + refresh tokens) + OTP verification |
| **Real-time** | Firebase Cloud Messaging for push notifications |
| **Background Tasks** | Celery + Redis |
| **Documentation** | OpenAPI (Swagger/Redoc via drf-spectacular) |

### Directory Structure

```
Shoubra-Express/
├── backend/                  # Django API (14 apps, Clean Architecture)
├── customer_app/             # Flutter Customer App (34 screens)
├── driver_app/               # Flutter Driver App (15 screens)
├── customer/                 # HTML prototypes (Customer — 33 files)
├── driver/                   # HTML prototypes (Driver — 17 files)
├── store/                    # HTML prototypes (Store Dashboard — 17 files)
├── admin/                    # HTML prototypes (Admin Dashboard — 21 files)
├── docker/                   # Docker & Nginx config
├── docs/                     # Phase documentation (17 docs + 5 ADRs)
├── docker-compose.yml        # Development Docker Compose
├── docker-compose.prod.yml   # Production Docker Compose
└── PROJECT_SUMMARY.md        # This file
```

---

## Applications (5)

### 1. Customer Mobile App (Flutter)
The primary user-facing application for ordering groceries.

- **33 screens + splash** defined in GoRouter (34 total route paths)
- **State management**: Riverpod (flutter_riverpod + riverpod_annotation)
- **Routing**: GoRouter with ShellRoute for bottom navigation
- **Auth**: Phone number + OTP, password-based login
- **Features**: Store browsing, product search, cart, checkout, order tracking, favorites, wallet, coupon management, referral program, real-time notifications
- **Screens**: Splash, Onboarding, Login, Register, OTP, Forgot Password, Location Permission, Home, Stores List, Store Details, Categories, Products Grid, Product Details, Search, Cart, Checkout, Payment, Order Confirmation, Order Tracking, Order History, Order Details, Notifications, Favorites, Wallet, Coupons, Referral, Profile, Addresses, Add Address, Settings, Support Chat, Help Center, About, Terms

### 2. Driver Mobile App (Flutter)
Delivery partner application for managing deliveries.

- **15 screens** defined in GoRouter
- **Background location**: flutter_background_service + geolocator
- **Auth**: Phone + OTP verification
- **Features**: Incoming order notifications, order acceptance, turn-by-turn navigation, earnings dashboard, wallet management, performance metrics, document management
- **Screens**: Splash, Login, OTP, Home, Incoming Orders, Order Details, Navigation, Earnings, Wallet, Withdraw, Profile, Documents, Performance, Notification Settings, Settings

### 3. Store Dashboard (HTML Prototypes)
Web-based dashboard for store owners and employees to manage their store operations.

- **17 HTML prototype screens**
- **Features**: Dashboard, product management, categories, orders, inventory, employee management, analytics, reports, coupons, discounts, customer management, permissions, notifications, settings, support

### 4. Admin Dashboard (HTML Prototypes)
Web-based dashboard for platform administrators.

- **21 HTML prototype screens**
- **Features**: Dashboard, store management, product oversight, categories, orders, customer management, driver management, user management, roles & permissions, payments, wallets, coupons, commissions, feature flags, notifications, CMS, audit logs, settings, analytics

### 5. Backend API (Django REST)
Central API server serving all frontend applications.

- **14 Django apps** following Clean Architecture
- **~71+ API endpoints** under `/api/v1/`
- **Tech**: Django 5.0, DRF 3.15, PostgreSQL 16, Redis 7, Celery 5.4

---

## Backend Stats

| Metric | Count |
|--------|-------|
| **Django Apps** | 14 (accounts, stores, inventory, products, cart, orders, payments, drivers, notifications, coupons, addresses, settings_app, audit, cms) |
| **Python Files** | 218 total |
| **Model Files** | 14 (one per app) |
| **Migration Files** | 16 (including initial migrations) |
| **Serializer Files** | 15 |
| **Selector Files** | 15 (one per app) |
| **Service Files** | 15 (one per app) |
| **Exception Files** | 12 |
| **API Endpoints** | ~71 route definitions across 14 URL modules |
| **View Files** | 28 (2 per app — API views) |
| **Test Scaffolds** | 11 test `__init__.py` files |
| **Core Modules** | permissions, validators, pagination, middleware, exceptions, maps, health_urls, models |
| **Middleware** | StoreModeMiddleware, AuditLogMiddleware |

### Available API Endpoints by App

| App | Endpoints |
|-----|-----------|
| **accounts** | register, login, logout, OTP request, OTP verify, profile, change-password |
| **stores** | list, detail, create, update, manage |
| **inventory** | CRUD for inventory items, stock adjustments |
| **products** | CRUD for products, categories, search |
| **cart** | CRUD for cart items, cart management |
| **orders** | list, create, detail, status update, store-order-list |
| **payments** | payment processing, methods, transactions |
| **drivers** | driver management, status, location updates |
| **notifications** | device registration, send, list, mark-read |
| **coupons** | CRUD for coupons, validation |
| **addresses** | CRUD for user addresses |
| **settings_app** | platform settings, configuration |
| **audit** | audit log queries |
| **cms** | content management |

---

## Flutter Customer App Stats

| Metric | Count |
|--------|-------|
| **Dart Files** | 98 |
| **Route Definitions** | 34 GoRoute entries (including ShellRoute sub-routes) |
| **Feature Modules** | 16 (splash, onboarding, auth, home, stores, products, cart, checkout, payment, orders, favorites, notifications, wallet, referral, profile, location) |
| **State Management** | flutter_riverpod ^2.6.1 + riverpod_annotation ^2.3.5 |
| **Routing** | go_router ^14.8.1 with ShellRoute + bottom navigation |
| **Networking** | dio ^5.7.0 |
| **Local Storage** | flutter_secure_storage ^9.2.4 |
| **Serialization** | json_annotation ^4.9.0 + json_serializable ^6.9.4 |
| **Maps & Location** | flutter_map ^7.0.2, geolocator ^13.0.2, geocoding ^3.0.0 |
| **Notifications** | firebase_messaging ^15.2.4, flutter_local_notifications ^18.0.1 |
| **UI Components** | cached_network_image, shimmer, carousel_slider, flutter_svg, pinput, flutter_rating_bar |
| **Localization** | flutter_localizations + intl ^0.20.2 (Arabic-first) |
| **Biometrics** | local_auth ^2.3.0 |
| **Dev Dependencies** | flutter_test, flutter_lints ^6.0.0, build_runner, riverpod_generator |

### Lint Analysis Summary
- **79 total issues** (info/warnings)
- **0 errors**
- Issues are mostly `deprecated_member_use` (withOpacity → withValues), unused imports/elements, and minor style lints

---

## Flutter Driver App Stats

| Metric | Count |
|--------|-------|
| **Dart Files** | 51 |
| **Route Definitions** | 15 GoRoute entries |
| **Feature Modules** | 6 (splash, auth, home, orders, earnings, profile) |
| **State Management** | flutter_riverpod ^2.4.9 + riverpod_annotation ^2.3.3 |
| **Routing** | go_router ^13.0.0 |
| **Networking** | dio ^5.4.0 |
| **Background Service** | flutter_background_service ^5.0.3 (continuous location) |
| **Maps & Location** | flutter_map ^6.1.0, geolocator ^11.0.0, latlong2 ^0.9.0 |
| **Notifications** | firebase_messaging ^14.7.19, flutter_local_notifications ^17.0.0 |
| **Charts** | fl_chart ^0.66.0 (earnings & performance) |
| **Serialization** | json_annotation ^4.8.1 + json_serializable ^6.7.1 |

### Lint Analysis Summary
- **123 total issues** (all info-level)
- **0 errors, 0 warnings**
- Issues are mostly `deprecated_member_use` (withOpacity → withValues) and `prefer_const_constructors`

---

## Documentation

### Phase Documentation (17 files)

| # | Document | Status |
|---|----------|--------|
| 1 | Technical Analysis | Documented |
| 2 | System Architecture | Documented |
| 3 | Database Design | Documented |
| 4 | Backend Foundation | Documented |
| 5 | Authentication System | Documented |
| 6 | Store Management | Documented |
| 7 | Product Management | Documented |
| 8 | Cart System | Documented |
| 9 | Orders System | Documented |
| 10 | Payments | Documented |
| 11 | Driver System | Documented |
| 12 | Notifications | Documented |
| 13 | Admin Dashboard APIs | Documented |
| 14 | Store Dashboard APIs | Documented |
| 15 | Flutter Customer App | Documented |
| 16 | Flutter Driver App | Documented |
| 17 | Testing | Documented |
| 18 | Optimization | Documented |
| 19 | Deployment | Documented |

### Architecture Decision Records (5 files)

| ADR | Title |
|-----|-------|
| 0001 | Monorepo Structure |
| 0002 | Clean Architecture |
| 0003 | JWT Cookie Refresh |
| 0004 | Store Mode Toggle |
| 0005 | Maps Abstraction |

---

## Deployment

### Docker Infrastructure
- **docker-compose.yml**: Development stack (PostgreSQL 16, Redis 7, MinIO S3, Celery Worker, Celery Beat, Flower, Django API)
- **docker-compose.prod.yml**: Production stack with resource limits, logging, health checks, and restart policies
- **3 Dockerfiles**: `Dockerfile` (production), `Dockerfile.dev`, `Dockerfile.celery`
- **Nginx**: Configured with Gzip, SSL-ready, reverse proxy to Django

### Production Architecture
- **8 services**: PostgreSQL, Redis, Django API (Gunicorn), Celery Worker, Celery Beat, MinIO, Flower, Nginx
- **Min VM**: 4 vCPU, 8GB RAM
- **Stack**: Django + Gunicorn behind Nginx reverse proxy, PostgreSQL for data, Redis for caching/queue, MinIO for file storage, Celery for background tasks

---

## Testing

| Area | Framework | Coverage |
|------|-----------|----------|
| **Backend Unit Tests** | pytest 8.x + pytest-django | Scaffolds in 11 apps (test `__init__.py` files) |
| **Backend Fixtures** | factory-boy + faker | Configured in pyproject.toml |
| **Backend Code Quality** | black, ruff, mypy, django-stubs | Configured in pyproject.toml |
| **Customer App Tests** | flutter_test | 3 test files |
| **Driver App Tests** | flutter_test | 1 test file |
| **CI Integration** | pytest-cov | Coverage configured |
| **Test Config** | pytest.ini with `DJANGO_SETTINGS_MODULE = config.settings.test` | Markers: slow, integration |

### Testing Notes
- Backend test scaffolds exist but actual test implementations need to be written
- Flutter tests are minimal (widget smoke tests)
- Testing is documented in detail in `docs/phase-17-testing.md`

---

## Project File Inventory

| Category | File Count |
|----------|------------|
| **Python (Backend)** | 218 |
| **Dart (Flutter)** | 149 |
| **HTML Prototypes** | 88 |
| **Markdown Documents** | 37 |
| **JSON Files** | 11 |
| **YAML/YML Files** | 6 |
| **Shell Scripts** | 7 |
| **Docker Files** | 3 |
| **CSS Files** | 3 |
| **Config Files** | 1 |
| **TOML Files** | 1 |
| **Other** | ~380 (generated code, __pycache__, assets, etc.) |
| **Total** | **~904 files** |

---

## Next Steps for Production Readiness

1. **Write Backend Tests**: Implement pytest test cases for all 14 apps (services, selectors, API views)
2. **Write Flutter Tests**: Implement widget tests and integration tests for both customer and driver apps
3. **Fix Lint Warnings**: Address `deprecated_member_use` (migrate from `withOpacity` to `withValues()`), remove unused imports/elements
4. **Add Tajawal Font Assets**: Uncomment font configuration in `pubspec.yaml` and add font files
5. **Add Image Assets**: Uncomment asset directories and populate with icons/images
6. **Set Up CI/CD**: Implement GitHub Actions or GitLab CI with test, lint, and build pipelines
7. **Configure Sentry/Error Tracking**: Add error monitoring for both backend and Flutter apps
8. **SSL Certificate**: Configure Let's Encrypt for production domain
9. **Database Migrations**: Run and verify all migrations on a fresh PostgreSQL instance
10. **API Documentation**: Verify Swagger/Redoc endpoints are accessible
11. **Load Testing**: Perform load testing on critical endpoints (search, checkout, order tracking)
12. **Security Audit**: Review permissions, JWT configuration, and data access controls
13. **App Store Ready**: Prepare Flutter apps for Play Store deployment with proper signing and app icons
14. **Monitoring Setup**: Configure Prometheus/Grafana or Datadog for production monitoring
