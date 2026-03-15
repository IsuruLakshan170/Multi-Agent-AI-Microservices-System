#!/bin/bash

# Multi-Agent AI Microservices System Stop Script

echo "🛑 Stopping Multi-Agent AI Microservices System..."
echo "================================================="

cd docker

# Stop all services
docker-compose down

echo ""
echo "✅ All services stopped successfully"
echo ""
echo "💡 To restart: ./scripts/start-system.sh"
echo "🧹 To clean up volumes: docker-compose down -v"