#!/bin/bash

# Multi-Agent AI Microservices System Startup Script

echo "🚀 Starting Multi-Agent AI Microservices System..."
echo "=================================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Check if docker-compose exists
if ! command -v docker-compose &> /dev/null; then
    echo "❌ docker-compose is not installed."
    exit 1
fi

cd docker

echo "📦 Building and starting all services..."
echo "This may take several minutes on first run..."
echo ""

# Start services
docker-compose up --build -d

echo ""
echo "⏳ Waiting for services to be healthy..."

# Wait for Eureka
echo "Waiting for Eureka Server..."
timeout=60
counter=0
while ! curl -f http://localhost:8761/actuator/health > /dev/null 2>&1; do
    if [ $counter -ge $timeout ]; then
        echo "❌ Eureka Server failed to start within ${timeout} seconds"
        exit 1
    fi
    counter=$((counter + 5))
    sleep 5
    echo -n "."
done
echo " ✅ Eureka Server is ready"

# Wait for API Gateway
echo "Waiting for API Gateway..."
counter=0
while ! curl -f http://localhost:8080/actuator/health > /dev/null 2>&1; do
    if [ $counter -ge 30 ]; then
        echo "❌ API Gateway failed to start within 30 seconds"
        exit 1
    fi
    counter=$((counter + 5))
    sleep 5
    echo -n "."
done
echo " ✅ API Gateway is ready"

# Wait for Orchestrator
echo "Waiting for Orchestrator..."
counter=0
while ! curl -f http://localhost:8081/actuator/health > /dev/null 2>&1; do
    if [ $counter -ge 30 ]; then
        echo "❌ Orchestrator failed to start within 30 seconds"
        exit 1
    fi
    counter=$((counter + 5))
    sleep 5
    echo -n "."
done
echo " ✅ Orchestrator is ready"

echo ""
echo "🎉 All core services are running!"
echo ""
echo "🌐 Access URLs:"
echo "   React UI:        http://localhost:3000"
echo "   API Gateway:     http://localhost:8080"
echo "   Eureka Dashboard: http://localhost:8761"
echo "   Kafka UI:        http://localhost:8082"
echo ""
echo "📊 System Health:"
echo "   API Health:      http://localhost:8080/actuator/health"
echo "   Orchestrator:    http://localhost:8081/actuator/health"
echo ""
echo "🛑 To stop: docker-compose down"
echo "📝 To view logs: docker-compose logs -f [service-name]"
echo ""
echo "💡 Try creating a task:"
echo 'curl -X POST http://localhost:8080/api/tasks -H "Content-Type: application/json" -d '\''{"description": "Analyze today'\''s logs"}'\'''