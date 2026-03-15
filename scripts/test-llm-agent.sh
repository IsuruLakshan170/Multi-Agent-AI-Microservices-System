#!/bin/bash

# Test Python LLM Agent

echo "🧪 Testing Python LLM Agent"
echo "==========================="

BASE_URL="http://localhost:5001"

# Test 1: Health Check
echo ""
echo "1️⃣ Testing Health Check"
echo "======================="
curl -s "$BASE_URL/health" | python -m json.tool

# Test 2: Test Ollama Connection
echo ""
echo "2️⃣ Testing Ollama Connection"
echo "============================"
curl -s "$BASE_URL/test-ollama" | python -m json.tool

# Test 3: List Available Models
echo ""
echo "3️⃣ Listing Available Models"
echo "==========================="
curl -s "$BASE_URL/models" | python -m json.tool

echo ""
echo "✅ LLM Agent tests completed!"
echo ""
echo "💡 If Ollama tests fail, ensure:"
echo "   1. Ollama is installed: https://ollama.ai"
echo "   2. Ollama service is running: 'ollama serve'"
echo "   3. Model is pulled: 'ollama pull llama2'"