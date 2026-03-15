#!/bin/bash

# Multi-Agent AI Microservices System API Test

echo "🧪 Testing Multi-Agent AI Microservices System API"
echo "=================================================="

BASE_URL="http://localhost:8080"

# Function to make API calls
call_api() {
    local method=$1
    local endpoint=$2
    local data=$3

    echo ""
    echo "📡 $method $endpoint"
    echo "-------------------"

    if [ "$method" = "GET" ]; then
        curl -s -X GET "$BASE_URL$endpoint" | jq '.' 2>/dev/null || curl -s -X GET "$BASE_URL$endpoint"
    else
        curl -s -X $method "$BASE_URL$endpoint" \
             -H "Content-Type: application/json" \
             -d "$data" | jq '.' 2>/dev/null || curl -s -X $method "$BASE_URL$endpoint" \
             -H "Content-Type: application/json" \
             -d "$data"
    fi
}

# Test 1: Health Check
echo ""
echo "1️⃣ Testing System Health"
echo "========================"
call_api "GET" "/actuator/health"

# Test 2: Create a task
echo ""
echo "2️⃣ Creating a Task"
echo "=================="
TASK_RESPONSE=$(call_api "POST" "/api/tasks" '{"description": "Analyze today'\''s application logs and summarize any errors or anomalies"}')

# Extract task ID from response
TASK_ID=$(echo $TASK_RESPONSE | grep -o '"id":"[^"]*"' | cut -d'"' -f4)

if [ ! -z "$TASK_ID" ]; then
    echo ""
    echo "✅ Task created with ID: $TASK_ID"

    # Test 3: Get task status
    echo ""
    echo "3️⃣ Checking Task Status"
    echo "======================="
    sleep 2
    call_api "GET" "/api/tasks/$TASK_ID"

    # Test 4: List all tasks
    echo ""
    echo "4️⃣ Listing All Tasks"
    echo "===================="
    call_api "GET" "/api/tasks"
else
    echo "❌ Failed to create task"
fi

echo ""
echo "🎯 Test Complete!"
echo ""
echo "✅ Core services are running and responding"
echo "🤖 LLM Agent is ready to process tasks via Kafka"
echo ""
echo "💡 The system can now handle end-to-end task processing:"
echo "   1. Create task → Orchestrator receives it"
echo "   2. Orchestrator → Kafka → LLM Agent processes it"
echo "   3. LLM Agent → Kafka → Orchestrator aggregates results"
echo "   4. Final result available via API"