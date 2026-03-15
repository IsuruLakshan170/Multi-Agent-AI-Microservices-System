#!/bin/bash

# Multi-Agent AI Microservices System Health Check

echo "🏥 Multi-Agent AI Microservices System Health Check"
echo "=================================================="

check_service() {
    local service=$1
    local url=$2
    local name=$3

    echo -n "Checking $name... "
    if curl -f -s "$url" > /dev/null 2>&1; then
        echo "✅ UP"
        return 0
    else
        echo "❌ DOWN"
        return 1
    fi
}

echo ""

# Check core services
check_service "eureka" "http://localhost:8761/actuator/health" "Eureka Server"
check_service "gateway" "http://localhost:8080/actuator/health" "API Gateway"
check_service "orchestrator" "http://localhost:8081/actuator/health" "Orchestrator"
check_service "llm-agent" "http://localhost:5001/health" "Python LLM Agent"

echo ""
echo "🔍 Detailed Status:"
echo "=================="

# Show Eureka registered services
echo ""
echo "Eureka Registered Services:"
curl -s http://localhost:8761/eureka/apps | grep -o '<name>.*</name>' | sed 's/<name>//g' | sed 's/<\/name>//g' | sort | uniq | while read service; do
    echo "  • $service"
done

# Show Kafka topics (if kafka is running)
echo ""
echo "Kafka Topics:"
if docker ps | grep -q kafka; then
    docker exec $(docker ps -q -f name=kafka) kafka-topics --bootstrap-server localhost:9092 --list 2>/dev/null | while read topic; do
        echo "  • $topic"
    done
else
    echo "  Kafka not running"
fi

echo ""
echo "💡 Quick Commands:"
echo "  View logs: docker-compose logs -f [service-name]"
echo "  Restart service: docker-compose restart [service-name]"
echo "  Stop all: ./scripts/stop-system.sh"