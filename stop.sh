#!/bin/bash
# Stop all Shoubra Express services

echo "🛑 Stopping Shoubra Express services..."
docker-compose down

echo "✅ All services stopped"
echo ""
echo "💾 Data preserved in Docker volumes"
echo "🗑️ To remove all data: docker-compose down -v"
