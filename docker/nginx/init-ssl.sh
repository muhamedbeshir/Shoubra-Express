#!/bin/bash
# Initial Let's Encrypt certificate setup
# Run this once before starting docker-compose.prod.yml

DOMAIN=${1:-api.shoubraexpress.com}
EMAIL=${2:-admin@shoubraexpress.com}

docker run -it --rm \
  -v $(pwd)/docker/nginx/ssl:/etc/letsencrypt \
  -v $(pwd)/docker/nginx/certbot:/var/www/certbot \
  certbot/certbot certonly --webroot \
  --webroot-path=/var/www/certbot \
  --email $EMAIL \
  --domain $DOMAIN \
  --agree-tos \
  --no-eff-email

echo "SSL certificate created for $DOMAIN"
