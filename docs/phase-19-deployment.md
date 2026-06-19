# Phase 19: Deployment

> **Project:** Shoubra Express — Hyperlocal Grocery Delivery Platform
> **Phase:** 19 — Production Deployment
> **Status:** Implementation Ready
> **Date:** June 2026

---

## Table of Contents

1. [Overview](#1-overview)
2. [Production Environment Setup](#2-production-environment-setup)
3. [Docker Compose Production Config](#3-docker-compose-production-config)
4. [Nginx Configuration](#4-nginx-configuration)
5. [SSL/TLS Setup](#5-ssltls-setup)
6. [Environment Variables](#6-environment-variables)
7. [Database Backup Strategy](#7-database-backup-strategy)
8. [Monitoring & Logging](#8-monitoring--logging)
9. [CI/CD Pipeline](#9-cicd-pipeline)
10. [Scaling Strategy](#10-scaling-strategy)
11. [Security Hardening](#11-security-hardening)

---

## 1. Overview

The production deployment runs on **Docker Compose** with 8 services. The system is designed for deployment on a **single VM** (minimum 4 vCPU, 8GB RAM) with the ability to scale individual services as needed.

### Production Architecture

```
Internet → Nginx (SSL termination) → Backend (Gunicorn) → PostgreSQL
                                      → Celery Worker → Redis
                                      → Celery Beat   → MinIO/S3
```

---

## 2. Production Environment Setup

### 2.1 Server Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| CPU | 2 vCPUs | 4 vCPUs |
| RAM | 4 GB | 8 GB |
| Storage | 20 GB SSD | 50 GB SSD |
| OS | Ubuntu 22.04 LTS | Ubuntu 22.04 LTS |
| Docker | 24.x | 24.x |
| Docker Compose | V2 | V2 |

### 2.2 Initial Server Setup

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Docker Compose V2
sudo apt-get install docker-compose-plugin

# Add user to docker group
sudo usermod -aG docker $USER

# Create application directory
sudo mkdir -p /opt/shoubra-express
sudo mkdir -p /var/log/shoubra-express
sudo mkdir -p /var/backups/shoubra-express

# Set proper permissions
sudo chown -R $USER:$USER /opt/shoubra-express
sudo chown -R $USER:$USER /var/log/shoubra-express
sudo chown -R $USER:$USER /var/backups/shoubra-express
```

### 2.3 Firewall Configuration

```bash
# Allow SSH, HTTP, HTTPS
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
```

---

## 3. Docker Compose Production Config

### 3.1 Service Overview

| Service | Image | Purpose |
|---------|-------|---------|
| `postgres` | postgres:16-alpine | Primary database |
| `redis` | redis:7-alpine | Cache & Celery broker |
| `minio` | minio/minio | S3-compatible storage |
| `backend` | Custom | Django API (Gunicorn) |
| `celery_worker` | Custom | Async task processing |
| `celery_beat` | Custom | Scheduled tasks |
| `nginx` | nginx:alpine | Reverse proxy & static files |
| `backup` | Custom | Automated database backup |

### 3.2 Docker Compose File

See `docker-compose.prod.yml` at the project root for the complete production configuration. Key features:

- **`restart: unless-stopped`** on all services for self-healing
- **Health checks** on database, Redis, MinIO, and backend
- **Resource limits** to prevent any single service from consuming all host resources
- **Log rotation** to prevent disk exhaustion
- **Volume mounts** for persistent data
- **`.env` file** for all configuration (no hardcoded secrets)

### 3.3 Backend Dockerfile (Production)

The production Dockerfile (`backend/Dockerfile`) uses **multi-stage builds**:

1. **Builder stage**: Install all build dependencies (gcc, libpq-dev), install Python packages
2. **Production stage**: Copy only runtime dependencies and application code
3. **Non-root user**: Runs as `django` user for security
4. **Health check**: Periodic Django check

```dockerfile
FROM python:3.11-slim as builder
# ... installs build dependencies and pip packages

FROM python:3.11-slim
# ... copies from builder, adds django user, sets up health check

CMD ["gunicorn", "config.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "4", "--threads", "2"]
```

---

## 4. Nginx Configuration

### 4.1 Production Nginx

```nginx
events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    
    # Logging
    log_format main '$remote_addr - $remote_user [$time_local] "$request" '
                    '$status $body_bytes_sent "$http_referer" '
                    '"$http_user_agent" "$http_x_forwarded_for"';
    access_log /var/log/nginx/access.log main;
    error_log /var/log/nginx/error.log warn;
    
    # Performance
    sendfile on;
    tcp_nopush on;
    keepalive_timeout 65;
    client_max_body_size 10M;
    
    # Gzip
    gzip on;
    gzip_vary on;
    gzip_proxied any;
    gzip_comp_level 6;
    gzip_types text/plain text/css application/json application/javascript;
    
    upstream django {
        server backend:8000;
    }
    
    # HTTP → HTTPS redirect
    server {
        listen 80;
        server_name shoubraexpress.com www.shoubraexpress.com;
        return 301 https://$server_name$request_uri;
    }
    
    # HTTPS server
    server {
        listen 443 ssl http2;
        server_name shoubraexpress.com www.shoubraexpress.com;
        
        ssl_certificate /etc/letsencrypt/live/shoubraexpress.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/shoubraexpress.com/privkey.pem;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_ciphers HIGH:!aNULL:!MD5;
        
        # Security headers
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options "nosniff" always;
        add_header X-XSS-Protection "1; mode=block" always;
        add_header Referrer-Policy "strict-origin-when-cross-origin" always;
        add_header Content-Security-Policy "default-src 'self' https:; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline';" always;
        add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
        
        # Static files
        location /static/ {
            alias /app/staticfiles/;
            expires 30d;
            add_header Cache-Control "public, immutable";
        }
        
        # Media files
        location /media/ {
            alias /app/media/;
            expires 7d;
            add_header Cache-Control "public";
        }
        
        # API
        location /api/ {
            proxy_pass http://django;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            proxy_read_timeout 60s;
        }
        
        # Admin
        location /admin/ {
            proxy_pass http://django;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
        }
        
        # API Docs
        location /api/docs/ {
            proxy_pass http://django;
        }
        
        # Health
        location /health {
            proxy_pass http://django/api/v1/health/;
            access_log off;
        }
        
        # Root
        location = / {
            return 301 /api/docs/;
        }
    }
}
```

---

## 5. SSL/TLS Setup

### 5.1 Let's Encrypt with Certbot

```bash
# Install Certbot
sudo apt install certbot python3-certbot-nginx -y

# Obtain certificate
sudo certbot --nginx -d shoubraexpress.com -d www.shoubraexpress.com

# Auto-renewal (Certbot adds systemd timer)
sudo certbot renew --dry-run

# Verify renewal timer
sudo systemctl status certbot.timer
```

### 5.2 Auto-Renewal with Docker

For Docker environments, use the `nginx-proxy` + `letsencrypt-nginx-proxy-companion` approach or the certbot Docker image:

```bash
# Certbot in Docker for renewal
docker run --rm \
  -v /etc/letsencrypt:/etc/letsencrypt \
  -v /var/lib/letsencrypt:/var/lib/letsencrypt \
  certbot/certbot renew
```

---

## 6. Environment Variables

### 6.1 Production .env File

All environment variables are stored in `/opt/shoubra-express/.env`:

```bash
# Django
DJANGO_SECRET_KEY=generate-a-strong-64-char-key
DJANGO_SETTINGS_MODULE=config.settings.prod
DEBUG=False
ALLOWED_HOSTS=shoubraexpress.com,api.shoubraexpress.com

# Database
DATABASE_URL=postgres://shoubra:STRONG_DB_PASSWORD@postgres:5432/shoubra_express
DB_NAME=shoubra_express
DB_USER=shoubra
DB_PASSWORD=STRONG_DB_PASSWORD
DB_HOST=postgres
DB_PORT=5432

# Redis
REDIS_URL=redis://redis:6379/0
CELERY_BROKER_URL=redis://redis:6379/1
CELERY_RESULT_BACKEND=redis://redis:6379/2

# S3/MinIO
AWS_ACCESS_KEY_ID=minioadmin
AWS_SECRET_ACCESS_KEY=STRONG_MINIO_PASSWORD
AWS_STORAGE_BUCKET_NAME=shoubra-express-prod
AWS_S3_ENDPOINT_URL=http://minio:9000
AWS_S3_REGION_NAME=us-east-1

# JWT
JWT_ACCESS_TOKEN_LIFETIME_MINUTES=15
JWT_REFRESH_TOKEN_LIFETIME_DAYS=30

# OTP
OTP_EXPIRY_SECONDS=300
OTP_ISSUER_NAME=Shoubra Express

# Firebase
FIREBASE_PROJECT_ID=shoubra-express-prod
FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\n..."
FIREBASE_CLIENT_EMAIL=firebase-adminsdk@shoubra-express.iam.gserviceaccount.com

# Maps
MAPS_PROVIDER=openmaps
GOOGLE_MAPS_API_KEY=
OPENMAPS_API_KEY=

# Email
EMAIL_HOST=smtp.sendgrid.net
EMAIL_PORT=587
EMAIL_HOST_USER=apikey
EMAIL_HOST_PASSWORD=SG.sendgrid_api_key
EMAIL_USE_TLS=True
DEFAULT_FROM_EMAIL=noreply@shoubraexpress.com

# Platform
STORE_MODE=single_store
PLATFORM_NAME=Shoubra Express
PLATFORM_DOMAIN=shoubraexpress.com
CORS_ALLOWED_ORIGINS=https://shoubraexpress.com,https://admin.shoubraexpress.com
CSRF_TRUSTED_ORIGINS=https://shoubraexpress.com,https://admin.shoubraexpress.com

# Superuser (for initial setup)
DJANGO_SUPERUSER_EMAIL=admin@shoubraexpress.com
DJANGO_SUPERUSER_PASSWORD=STRONG_ADMIN_PASSWORD

# Logging
LOG_LEVEL=WARNING
```

---

## 7. Database Backup Strategy

### 7.1 Automated Backup

```bash
#!/bin/bash
# /opt/shoubra-express/scripts/backup.sh

BACKUP_DIR="/var/backups/shoubra-express"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
DB_NAME="shoubra_express"
DB_USER="shoubra"
RETENTION_DAYS=30

# Create backup
docker exec shoubra_postgres pg_dump -U $DB_USER $DB_NAME | gzip > "$BACKUP_DIR/db_$TIMESTAMP.sql.gz"

# Keep only last 30 days
find $BACKUP_DIR -name "*.sql.gz" -mtime +$RETENTION_DAYS -delete

# Upload to S3 (off-site backup)
aws s3 cp "$BACKUP_DIR/db_$TIMESTAMP.sql.gz" "s3://shoubra-backups/database/"
```

### 7.2 Backup Schedule (Crontab)

```cron
# Daily backup at 3 AM
0 3 * * * /opt/shoubra-express/scripts/backup.sh

# Hourly transaction log backup (for PITR)
0 * * * * /opt/shoubra-express/scripts/backup_wal.sh
```

### 7.3 Restore Procedure

```bash
# Restore from latest backup
gunzip -c /var/backups/shoubra-express/db_20260619_030000.sql.gz | \
  docker exec -i shoubra_postgres psql -U shoubra shoubra_express

# Or restore specific backup
docker exec -i shoubra_postgres psql -U shoubra shoubra_express < backup.sql
```

---

## 8. Monitoring & Logging

### 8.1 Logging Stack

| Tool | Purpose | Configuration |
|------|---------|--------------|
| Django RotatingFileHandler | Application logs | 5MB × 5 files |
| Nginx access/error logs | HTTP request logs | JSON format |
| PostgreSQL logs | Database queries | Slow query log |
| Docker logs | Container stdout | `docker logs` |

### 8.2 Application Performance Monitoring (APM)

```python
# sentry.py (optional)
import sentry_sdk
from sentry_sdk.integrations.django import DjangoIntegration
from sentry_sdk.integrations.celery import CeleryIntegration

sentry_sdk.init(
    dsn=config('SENTRY_DSN', default=''),
    integrations=[DjangoIntegration(), CeleryIntegration()],
    traces_sample_rate=0.1,
    send_default_pii=False,
)
```

### 8.3 Health Check Endpoint

```python
# core/health_urls.py
from django.http import JsonResponse
from django.db import connections
from django.core.cache import cache
import redis

def health_check(request):
    health = {'status': 'healthy', 'checks': {}}
    
    # Database check
    try:
        connections['default'].cursor().execute('SELECT 1')
        health['checks']['database'] = 'ok'
    except Exception as e:
        health['checks']['database'] = str(e)
        health['status'] = 'unhealthy'
    
    # Cache/Redis check
    try:
        cache.set('health_check', 'ok', 5)
        health['checks']['cache'] = 'ok'
    except Exception as e:
        health['checks']['cache'] = str(e)
        health['status'] = 'degraded'
    
    status_code = 200 if health['status'] == 'healthy' else 503
    return JsonResponse(health, status=status_code)
```

---

## 9. CI/CD Pipeline

### 9.1 GitHub Actions Pipeline

```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Run backend tests
        run: |
          cd backend
          pip install -r requirements/dev.in
          pytest --cov=apps
    
  deploy:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Deploy to server
        uses: appleboy/ssh-action@v1.0.3
        with:
          host: ${{ secrets.SERVER_HOST }}
          username: ${{ secrets.SERVER_USER }}
          key: ${{ secrets.SSH_PRIVATE_KEY }}
          script: |
            cd /opt/shoubra-express
            git pull origin main
            docker compose -f docker-compose.prod.yml pull
            docker compose -f docker-compose.prod.yml up -d --build
            docker compose -f docker-compose.prod.yml exec -T backend python manage.py migrate
            docker compose -f docker-compose.prod.yml exec -T backend python manage.py collectstatic --noinput
            docker system prune -f
```

### 9.2 Zero-Downtime Deployment Strategy

For production, use **rolling updates** with multiple backend replicas:

```yaml
# docker-compose.prod.yml (scaled)
backend:
  deploy:
    replicas: 2
    update_config:
      parallelism: 1
      delay: 10s
      order: start-first
```

---

## 10. Scaling Strategy

### 10.1 Vertical Scaling (Single VM)

| Component | Recommendation |
|-----------|---------------|
| Gunicorn workers | 2-4 per CPU core |
| PostgreSQL | Tune `shared_buffers` to 25% RAM |
| Redis | Default config sufficient |
| Celery concurrency | 2-4 workers |

### 10.2 Horizontal Scaling (Multi-VM)

When exceeding single VM capacity:

1. **Separate PostgreSQL** → Managed RDS (AWS RDS, DigitalOcean Managed DB)
2. **Separate Redis** → Managed Redis (Upstash, ElastiCache)
3. **Backend replicas** → Multiple backend containers behind Nginx load balancer
4. **Media storage** → External S3 (AWS S3, DigitalOcean Spaces)
5. **Celery worker pool** → Dedicated worker VMs

### 10.3 Database Connection Pooling

```python
# Using PgBouncer or Django's CONN_MAX_AGE
DATABASES = {
    'default': {
        'ENGINE': 'django.db.backends.postgresql',
        # ... connection settings
        'CONN_MAX_AGE': 300,  # 5 minutes
        'OPTIONS': {
            'pool': True,  # Enable connection pooling
        }
    }
}
```

---

## 11. Security Hardening

### 11.1 Django Security Checklist

- [x] `DEBUG = False` in production
- [x] `SECRET_KEY` rotated and stored in environment variable
- [x] `ALLOWED_HOSTS` restricted to production domain
- [x] `SECURE_SSL_REDIRECT = True`
- [x] `SECURE_HSTS_SECONDS = 31536000`
- [x] `SESSION_COOKIE_SECURE = True`
- [x] `CSRF_COOKIE_SECURE = True`
- [x] `SECURE_BROWSER_XSS_FILTER = True`
- [x] `SECURE_CONTENT_TYPE_NOSNIFF = True`
- [x] Password validators enabled
- [x] Rate limiting on auth endpoints
- [x] CORS restricted to trusted origins

### 11.2 Docker Security

```dockerfile
# Run as non-root
RUN addgroup --system django && adduser --system --ingroup django django
USER django

# Don't run as root in container
HEALTHCHECK --interval=30s --timeout=10s CMD python manage.py check
```

### 11.3 Network Security

```yaml
# docker-compose.prod.yml
networks:
  shoubra_network:
    driver: bridge
    
  # Isolated database network
  db_network:
    driver: bridge
    internal: true  # No external access
```

### 11.4 Regular Security Tasks

| Task | Frequency | Tool |
|------|-----------|------|
| Dependency audit | Weekly | `pip-audit`, `npm audit` |
| Docker image scan | Weekly | Trivy, Snyk |
| SSL certificate check | Monthly | Certbot |
| Backup restoration test | Monthly | Manual |
| Penetration testing | Quarterly | External firm |

---

## Related Documents

- [Phase 18: Optimization](/docs/phase-18-optimization.md)
- [Docker Compose Production](/docker-compose.prod.yml)
- [Environment Variables](/docs/phase-4-backend-foundation.md#3-settings-configuration)
