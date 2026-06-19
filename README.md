# شوبرا إكسبرس — Shoubra Express

> **Hyperlocal Grocery Delivery Platform** for the Egyptian market
> *Powered by Django, Flutter, and Docker*

[![Python](https://img.shields.io/badge/Python-3.11-3776AB?logo=python)](https://python.org)
[![Django](https://img.shields.io/badge/Django-5.0-092E20?logo=django)](https://djangoproject.com)
[![Flutter](https://img.shields.io/badge/Flutter-3.24-02569B?logo=flutter)](https://flutter.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql)](https://postgresql.org)
[![Docker](https://img.shields.io/badge/Docker-24.x-2496ED?logo=docker)](https://docker.com)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

---

## Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Quick Start](#quick-start)
- [Services Overview](#services-overview)
- [API Documentation](#api-documentation)
- [Screenshots](#screenshots)
- [Project Structure](#project-structure)
- [Documentation](#documentation)
- [Contributing](#contributing)
- [License](#license)

---

## Overview

**Shoubra Express** is a complete hyperlocal grocery delivery platform serving the Egyptian market with full Arabic support. The platform consists of:

| Application | Technology | Description |
|-------------|-----------|-------------|
| **Customer App** | Flutter | Mobile app for customers to browse, order, and track groceries |
| **Driver App** | Flutter | Mobile app for delivery personnel to manage deliveries |
| **Store Dashboard** | HTML/CSS | Dashboard for store employees to manage orders and inventory |
| **Admin Dashboard** | HTML/CSS | Central management console for platform administrators |
| **Backend API** | Django REST | RESTful API powering all applications |

### Key Features

- **Bilingual (Arabic-first)**: Full RTL support, Arabic-primary UI
- **Single Store / Multi Vendor**: Switchable platform mode
- **Real-time Tracking**: Live driver location and order tracking
- **Multi-payment**: COD, Vodafone Cash, InstaPay, Wallet
- **Push Notifications**: Firebase Cloud Messaging integration
- **Inventory Management**: Stock tracking, low-stock alerts, movement history
- **Coupon System**: Percentage/fixed discounts with usage limits
- **Driver Management**: Shifts, earnings, performance metrics
- **Analytics Dashboard**: Real-time KPIs and reports
- **Audit Logging**: Full audit trail for compliance

---

## Architecture

```
┌─────────────────────────────────────────────────────┐
│                  Flutter Apps                        │
│          (Customer + Driver)                        │
└──────────────────────┬──────────────────────────────┘
                       │ HTTPS / JSON
                       ▼
┌─────────────────────────────────────────────────────┐
│              Nginx Reverse Proxy                     │
│         Static Files / API Routing / SSL             │
└──────────────────────┬──────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────┐
│          Django REST Framework API                   │
│  14 apps · Clean Architecture · JWT Auth             │
└────┬──────────────┬──────────────┬───────────────────┘
     │              │              │
     ▼              ▼              ▼
┌──────────┐  ┌──────────┐  ┌──────────┐
│PostgreSQL│  │  Redis   │  │  MinIO   │
│Database  │  │Cache/Que │  │  S3 Stor.│
└──────────┘  └──────────┘  └──────────┘
                     │
                     ▼
              ┌──────────┐
              │  Celery   │
              │ Workers   │
              └──────────┘
```

### Clean Architecture per App

```
apps/orders/
├── models.py        # Domain entities
├── serializers.py   # I/O contracts
├── services.py      # Business logic
├── selectors.py     # Read queries
├── permissions.py   # Access control
├── api/
│   ├── urls.py      # Routes
│   └── views.py     # Controllers
└── tests/           # Test suite
```

---

## Tech Stack

### Backend

| Category | Technology |
|----------|-----------|
| Language | Python 3.11 |
| Framework | Django 5.0, DRF 3.15 |
| Database | PostgreSQL 16 |
| Cache | Redis 7 |
| Task Queue | Celery 5.4 |
| Auth | JWT (simplejwt) |
| Storage | S3-compatible (MinIO) |
| Validation | django-filter, pyotp, phonenumbers |
| API Docs | drf-spectacular (OpenAPI 3.0) |

### Mobile (Flutter)

| Category | Technology |
|----------|-----------|
| Language | Dart 3.5 |
| Framework | Flutter 3.24 |
| State | Riverpod |
| Navigation | GoRouter |
| HTTP | Dio |
| Serialization | freezed, json_serializable |
| Localization | flutter_localizations (AR/EN) |
| Maps | flutter_map + google_maps_flutter |
| Notifications | firebase_messaging |

### Infrastructure

| Category | Technology |
|----------|-----------|
| Container | Docker + Docker Compose |
| Reverse Proxy | Nginx |
| SSL | Let's Encrypt |
| CI/CD | GitHub Actions |
| Monitoring | Sentry (optional) |

---

## Quick Start

### Prerequisites

- Python 3.11+
- Docker 24.x + Docker Compose V2
- Flutter 3.24.x (for mobile development)

### 5-Step Setup

**Step 1: Clone and configure**

```bash
git clone https://github.com/your-org/shoubra-express.git
cd shoubra-express
cp .env.example .env
# Edit .env with your settings
```

**Step 2: Bootstrap the environment**

```bash
chmod +x bootstrap.sh
./bootstrap.sh
```

This script automatically:
- Builds and starts all Docker containers
- Runs database migrations
- Creates admin superuser
- Seeds default store, payment methods, and wallets
- Collects static files

**Step 3: Verify services**

```bash
# Check all containers are running
docker compose ps

# View logs
docker compose logs -f backend

# Test API health
curl http://localhost:8000/api/v1/health/
```

**Step 4: Access the applications**

| Service | URL |
|---------|-----|
| API | http://localhost:8000/api/ |
| API Docs (Swagger) | http://localhost:8000/api/docs/ |
| API Docs (ReDoc) | http://localhost:8000/api/redoc/ |
| Django Admin | http://localhost:8000/admin/ |
| MinIO Console | http://localhost:9001/ |

Admin credentials: `admin@shoubra.com` / `admin123`

**Step 5: Run the Flutter app**

```bash
cd customer_app
flutter pub get
flutter run

# Or for driver app
cd driver_app
flutter pub get
flutter run
```

### Quick Commands

```bash
# Stop all services
docker compose down

# View logs
docker compose logs -f

# Rebuild and restart
docker compose up -d --build

# Run migrations
docker compose exec backend python manage.py migrate

# Run tests
cd backend && pytest

# Create a new app
cd backend && python manage.py startapp apps/new_app_name
```

---

## Services Overview

| Service | Description | Port |
|---------|-------------|------|
| `backend` | Django API (Gunicorn/Runserver) | 8000 |
| `postgres` | PostgreSQL 16 database | 5432 |
| `redis` | Redis 7 cache & Celery broker | 6379 |
| `minio` | S3-compatible object storage | 9000, 9001 |
| `celery_worker` | Async task processing | — |
| `celery_beat` | Scheduled task scheduler | — |
| `nginx` | Reverse proxy & static files | 80, 443 |

---

## API Documentation

Interactive API documentation is available when the backend is running:

- **Swagger UI**: http://localhost:8000/api/docs/
- **ReDoc**: http://localhost:8000/api/redoc/
- **OpenAPI Schema**: http://localhost:8000/api/schema/

### API Versioning

All endpoints are prefixed with `/api/v1/`. Major versions are maintained for 6 months after deprecation.

### Authentication

Most endpoints require JWT authentication:

```bash
# Login
curl -X POST http://localhost:8000/api/v1/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@shoubra.com","password":"admin123"}'

# Use access token
curl http://localhost:8000/api/v1/stores/ \
  -H "Authorization: Bearer <access_token>"
```

---

## Screenshots

> 🖼️ *Screenshots coming soon. See the `/prototypes/` directory for HTML/CSS prototypes of all screens.*

| App | Screens |
|-----|---------|
| **Customer App** | Splash → Onboarding → Auth → Home → Categories → Products → Cart → Checkout → Orders → Tracking → Profile → Wallet |
| **Driver App** | Auth → Dashboard → Available Orders → Active Delivery → Navigation → Earnings → Performance |
| **Store Dashboard** | Dashboard → Orders → Products → Inventory → Employees → Customers → Reports |
| **Admin Dashboard** | Dashboard → Stores → Products → Users → Drivers → Payments → CMS → Settings |

---

## Project Structure

```
Shoubra-Express/
├── backend/                    # Django API (14 apps)
│   ├── config/                 # Settings, URLs, WSGI/ASGI
│   ├── core/                   # Base models, permissions, middleware
│   ├── apps/                   # Domain applications
│   │   ├── accounts/           # Users, auth, OTP
│   │   ├── addresses/          # Delivery addresses
│   │   ├── audit/              # Audit logging
│   │   ├── cart/               # Shopping cart
│   │   ├── cms/                # Content management
│   │   ├── coupons/            # Discount coupons
│   │   ├── drivers/            # Driver management
│   │   ├── inventory/          # Stock management
│   │   ├── notifications/      # Push & in-app notifications
│   │   ├── orders/             # Order management
│   │   ├── payments/           # Payments & wallets
│   │   ├── products/           # Products & categories
│   │   ├── settings_app/       # Platform settings
│   │   └── stores/             # Store management
│   ├── requirements/           # Python dependencies
│   └── Dockerfile*             # Container definitions
│
├── customer_app/               # Flutter customer mobile app
├── store_dashboard/            # HTML/CSS store dashboard (prototypes)
├── admin_dashboard/            # HTML/CSS admin dashboard (prototypes)
├── prototypes/                 # Archived design prototypes
│
├── docker/                     # Docker configurations
│   └── nginx/                  # Nginx config
│
├── docs/                       # Documentation
│   ├── adr/                    # Architecture Decision Records
│   ├── phase-*.md              # Phase documentation
│   └── ...                     # (16+ documents)
│
├── docker-compose.yml          # Development compose
├── docker-compose.prod.yml     # Production compose
├── docker-compose.override.yml.example  # Dev override example
├── .env.example                # Environment template
├── bootstrap.sh                # Setup script
└── README.md                   # This file
```

---

## Documentation

Comprehensive documentation is available in the `/docs/` directory:

| Document | Description |
|----------|-------------|
| [Phase 3: Database Design](docs/phase-3-database-design.md) | Complete schema with 30+ tables |
| [Phase 4: Backend Foundation](docs/phase-4-backend-foundation.md) | Clean architecture, settings, middleware |
| [Phase 5: Authentication](docs/phase-5-authentication-system.md) | JWT, OTP, RBAC, rate limiting |
| [Phase 6: Store Management](docs/phase-6-store-management.md) | Single/multi-vendor, employees, hours |
| [Phase 7: Product Management](docs/phase-7-product-management.md) | Categories, products, inventory |
| [Phase 8: Cart System](docs/phase-8-cart-system.md) | Cart lifecycle, pricing, coupons |
| [Phase 9: Orders System](docs/phase-9-orders-system.md) | Order lifecycle, status flow, driver assignment |
| [Phase 10: Payments](docs/phase-10-payments.md) | Multi-payment, wallet, refunds |
| [Phase 11: Driver System](docs/phase-11-driver-system.md) | Profiles, tracking, earnings |
| [Phase 12: Notifications](docs/phase-12-notifications.md) | FCM, push, in-app, templates |
| [Phase 13: Admin APIs](docs/phase-13-admin-dashboard-apis.md) | Admin dashboard API reference |
| [Phase 14: Store APIs](docs/phase-14-store-dashboard-apis.md) | Store dashboard API reference |
| [Phase 15: Flutter Customer](docs/phase-15-flutter-customer-app.md) | Riverpod, GoRouter, localization |
| [Phase 16: Flutter Driver](docs/phase-16-flutter-driver-app.md) | Background service, navigation |
| [Phase 17: Testing](docs/phase-17-testing.md) | Pytest, coverage, CI pipeline |
| [Phase 18: Optimization](docs/phase-18-optimization.md) | Caching, indexing, N+1 prevention |
| [Phase 19: Deployment](docs/phase-19-deployment.md) | Production setup, backup, monitoring |

**Architecture Decision Records (ADRs):**

| ADR | Title |
|-----|-------|
| [ADR-0001](docs/adr/0001-monorepo-structure.md) | Monorepo Structure |
| [ADR-0002](docs/adr/0002-clean-architecture.md) | Clean Architecture per App |
| [ADR-0003](docs/adr/0003-jwt-cookie-refresh.md) | JWT + HttpOnly Refresh Cookie |
| [ADR-0004](docs/adr/0004-store-mode-toggle.md) | Single/Multi Vendor Mode Toggle |
| [ADR-0005](docs/adr/0005-maps-abstraction.md) | Maps Provider Abstraction |

---

## Contributing

### Guidelines

1. **Branch naming**: `feature/description`, `fix/description`, `docs/description`
2. **Commit messages**: Follow conventional commits (`feat:`, `fix:`, `docs:`, etc.)
3. **Code review**: All PRs require at least one approval
4. **Tests**: New features must include tests (80%+ coverage target)
5. **Clean Architecture**: Business logic in services, not views

### Development Workflow

```bash
# Create feature branch
git checkout -b feature/my-feature

# Make changes and test
cd backend && pytest

# Commit and push
git add .
git commit -m "feat: add my feature"
git push origin feature/my-feature

# Create PR via GitHub
```

### Code Style

- **Python**: Black (line length 120), ruff for linting
- **Dart**: flutter analyze (strict mode)
- **CSS/HTML**: Existing design system tokens

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

<p align="center">
  <b>شوبرا إكسبرس</b> — Delivering convenience to your doorstep 🏠
</p>
