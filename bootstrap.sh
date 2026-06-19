#!/bin/bash
# =============================================================================
# Shoubra Express - Development Environment Bootstrap
# =============================================================================
# This script sets up the complete development environment using Docker.
#
# Prerequisites:
#   - Docker Engine 24.x+
#   - Docker Compose V2 (docker compose, not docker-compose)
#
# Usage:
#   chmod +x bootstrap.sh && ./bootstrap.sh
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}  Shoubra Express - Development Environment${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# -------------------------------------------------------------------------
# Step 1: Load .env file if it exists
# -------------------------------------------------------------------------
if [ -f ".env" ]; then
    echo -e "${GREEN}✔${NC} Loading .env file..."
    set -a
    source .env
    set +a
else
    echo -e "${YELLOW}⚠${NC} No .env file found. Copying from .env.example..."
    cp .env.example .env
    echo -e "${GREEN}✔${NC} Created .env from .env.example. Please review and update values."
    set -a
    source .env
    set +a
fi

# -------------------------------------------------------------------------
# Step 2: Check if Docker is running
# -------------------------------------------------------------------------
echo -e "${BLUE}→${NC} Checking Docker..."
if ! docker info > /dev/null 2>&1; then
    echo -e "${RED}✘${NC} Docker is not running or not installed."
    echo "  Please start Docker Desktop or Docker daemon first."
    echo ""
    echo "  macOS:   open -a Docker"
    echo "  Linux:   sudo systemctl start docker"
    echo "  Windows: Start 'Docker Desktop' from Start Menu"
    exit 1
fi
echo -e "${GREEN}✔${NC} Docker is running"

# Check Docker Compose V2
if ! docker compose version > /dev/null 2>&1; then
    echo -e "${RED}✘${NC} Docker Compose V2 is not installed."
    echo "  Please install Docker Compose V2 (docker compose, not docker-compose)."
    exit 1
fi
echo -e "${GREEN}✔${NC} Docker Compose V2 detected"

# -------------------------------------------------------------------------
# Step 3: Build and start containers with health check polling
# -------------------------------------------------------------------------
echo ""
echo -e "${BLUE}→${NC} Building and starting containers..."
docker compose up -d --build

# -------------------------------------------------------------------------
# Step 4: Wait for services with health check polling
# -------------------------------------------------------------------------
echo ""
echo -e "${BLUE}→${NC} Waiting for services to be healthy..."

# Polling function using Docker health checks
wait_for_service() {
    local service_name=$1
    local max_attempts=${2:-30}
    local attempt=0
    
    echo -n "  Waiting for ${service_name}..."
    while [ $attempt -lt $max_attempts ]; do
        if docker compose ps --format json "$service_name" 2>/dev/null | grep -q '"Health":"healthy"'; then
            echo -e " ${GREEN}✔${NC}"
            return 0
        fi
        # Also check if service is running (may not have healthcheck)
        if docker compose ps --format json "$service_name" 2>/dev/null | grep -q '"State":"running"'; then
            # Give it a bit more time for health check
            attempt=$((attempt + 1))
        fi
        echo -n "."
        sleep 2
        attempt=$((attempt + 1))
    done
    echo -e " ${YELLOW}⚠${NC} (continuing anyway)"
    return 1
}

# Wait for core services
wait_for_service postgres 20
wait_for_service redis 15
wait_for_service minio 15

# Additional wait for backend to be ready
echo -n "  Waiting for backend..."
sleep 5
echo -e " ${GREEN}✔${NC}"

# -------------------------------------------------------------------------
# Step 5: Run database migrations
# -------------------------------------------------------------------------
echo ""
echo -e "${BLUE}→${NC} Running database migrations..."
docker compose exec -T backend python manage.py migrate --noinput
echo -e "${GREEN}✔${NC} Migrations complete"

# -------------------------------------------------------------------------
# Step 6: Create superuser if it doesn't exist
# -------------------------------------------------------------------------
echo ""
echo -e "${BLUE}→${NC} Ensuring admin superuser exists..."
docker compose exec -T backend python manage.py shell << 'EOF'
from django.contrib.auth import get_user_model
from decouple import config

User = get_user_model()
email = config('DJANGO_SUPERUSER_EMAIL', default='admin@shoubra.com')
password = config('DJANGO_SUPERUSER_PASSWORD', default='admin123')

if not User.objects.filter(email=email).exists():
    User.objects.create_superuser(
        email=email,
        username='admin',
        password=password,
        phone='+201000000000',
        role='admin',
        is_verified=True,
    )
    print(f'Superuser created: {email} / {password}')
else:
    print(f'Superuser already exists: {email}')
EOF

# -------------------------------------------------------------------------
# Step 7: Create default store and initial data
# -------------------------------------------------------------------------
echo ""
echo -e "${BLUE}→${NC} Ensuring default store and platform settings exist..."
docker compose exec -T backend python manage.py shell << 'EOF'
from apps.stores.models import Store
from apps.settings_app.models import PlatformSetting, StoreMode
from apps.payments.models import PaymentMethod, Wallet
from datetime import time
from django.contrib.auth import get_user_model

User = get_user_model()

# Create default store
if not Store.objects.exists():
    admin = User.objects.filter(is_staff=True).first()
    Store.objects.create(
        name='Shoubra Main Store',
        name_ar='فرع شبرا الرئيسي',
        phone='+201000000001',
        address='Shoubra El Kheima, Qalyubia, Egypt',
        latitude=30.1219,
        longitude=31.2565,
        opening_time=time(8, 0),
        closing_time=time(23, 0),
        delivery_radius_km=10.0,
        minimum_order=30.0,
        delivery_fee=10.0,
        free_delivery_threshold=200.0,
        is_active=True,
        owner=admin,
    )
    print('Default store created')
else:
    print('Store already exists')

# Create store mode if not exists
if not StoreMode.objects.exists():
    StoreMode.objects.create(
        current_mode='single_store',
        allow_mode_switch=True,
        default_commission_rate=10.0,
    )
    print('Store mode created')
else:
    print('Store mode already exists')

# Create default payment methods
if not PaymentMethod.objects.exists():
    PaymentMethod.objects.create(name='Cash on Delivery', method_type='cod', is_active=True, display_order=1)
    PaymentMethod.objects.create(name='Vodafone Cash', method_type='vodafone_cash', is_active=True, display_order=2)
    PaymentMethod.objects.create(name='InstaPay', method_type='instapay', is_active=True, display_order=3)
    PaymentMethod.objects.create(name='Wallet', method_type='wallet', is_active=True, display_order=4)
    print('Payment methods created')
else:
    print('Payment methods already exist')

# Create wallets for existing users
for user in User.objects.filter(wallet__isnull=True):
    Wallet.objects.get_or_create(user=user)
print('Wallets created for all users')
EOF

# -------------------------------------------------------------------------
# Step 8: Collect static files
# -------------------------------------------------------------------------
echo ""
echo -e "${BLUE}→${NC} Collecting static files..."
docker compose exec -T backend python manage.py collectstatic --noinput
echo -e "${GREEN}✔${NC} Static files collected"

# -------------------------------------------------------------------------
# Step 9: Load fixture data (if exists)
# -------------------------------------------------------------------------
echo ""
if [ -f "backend/fixtures/initial_data.json" ]; then
    echo -e "${BLUE}→${NC} Loading initial fixture data..."
    docker compose exec -T backend python manage.py loaddata initial_data
    echo -e "${GREEN}✔${NC} Fixture data loaded"
else
    echo -e "${YELLOW}⚠${NC} No fixture data found (optional, skipping)"
fi

# -------------------------------------------------------------------------
# Summary
# -------------------------------------------------------------------------
echo ""
echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}  ✅ Shoubra Express is ready!${NC}"
echo -e "${GREEN}================================================${NC}"
echo ""
echo -e "${BLUE}📍 Services:${NC}"
echo "   • Backend API:      http://localhost:8000/api/"
echo "   • API Documentation: http://localhost:8000/api/docs/"
echo "   • Django Admin:     http://localhost:8000/admin/"
echo "   • MinIO Console:    http://localhost:9001/"
echo ""
echo -e "${BLUE}🔐 Admin Credentials:${NC}"
echo "   Email:    ${DJANGO_SUPERUSER_EMAIL:-admin@shoubra.com}"
echo "   Password: ${DJANGO_SUPERUSER_PASSWORD:-admin123}"
echo ""
echo -e "${BLUE}🛑 To stop:${NC}          docker compose down"
echo -e "${BLUE}📋 To view logs:${NC}     docker compose logs -f"
echo -e "${BLUE}🔄 To restart:${NC}       docker compose restart"
echo -e "${BLUE}📦 To rebuild:${NC}       docker compose up -d --build"
echo ""
