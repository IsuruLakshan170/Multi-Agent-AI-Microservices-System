#!/bin/bash

# Ollama Setup Script for Multi-Agent AI System

echo "🧠 Setting up Ollama for Multi-Agent AI System"
echo "=============================================="

# Check if Ollama is installed
if ! command -v ollama &> /dev/null; then
    echo "❌ Ollama is not installed."
    echo ""
    echo "📥 Please install Ollama first:"
    echo "   Windows: Download from https://ollama.ai/download"
    echo "   macOS:   brew install ollama"
    echo "   Linux:   curl -fsSL https://ollama.ai/install.sh | sh"
    exit 1
fi

echo "✅ Ollama is installed"

# Start Ollama service if not running
if ! curl -f http://localhost:11434/api/tags > /dev/null 2>&1; then
    echo "🚀 Starting Ollama service..."
    ollama serve &
    sleep 3
else
    echo "✅ Ollama service is running"
fi

# Check and pull required models
echo ""
echo "📥 Checking and downloading required models..."

models=("llama2" "mistral")
for model in "${models[@]}"; do
    if ollama list | grep -q "$model"; then
        echo "✅ $model model is available"
    else
        echo "📥 Pulling $model model (this may take several minutes)..."
        ollama pull "$model"
        if [ $? -eq 0 ]; then
            echo "✅ $model model downloaded successfully"
        else
            echo "❌ Failed to download $model model"
        fi
    fi
done

echo ""
echo "🎉 Ollama setup complete!"
echo ""
echo "📊 Available models:"
ollama list
echo ""
echo "💡 You can now start the Multi-Agent AI system:"
echo "   ./scripts/start-system.sh"