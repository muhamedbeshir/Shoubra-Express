#!/bin/bash
# Quick start script for Shoubra Express

set -e

# Check if containers are running
if docker-compose ps | grep -q "Up"; then
    echo "✅ Services are already running!"
else
    echo "🚀 Starting services..."
    docker-compose up -d
    sleep 5
fi

echo ""
echo "📍 Access Points:"
echo "   • API: http://localhost:8000/api/"
echo "   • Docs: http://localhost:8000/api/docs/"
echo "   • Admin: http://localhost:8000/admin/"
echo ""
echo "🔐 Login: admin@shoubra.com / admin123"
echo ""
echo "📋 Commands:"
echo "   • Stop: ./stop.sh"
echo "   • Logs: docker-compose logs -f"
echo "   • Restart: ./restart.sh"
