# Python LLM Agent

The reasoning and natural language processing agent for the Multi-Agent AI Microservices System. Uses Ollama to run large language models locally for offline AI capabilities.

## Features

- **Local LLM Inference**: Uses Ollama for completely offline AI processing
- **Kafka Integration**: Asynchronous communication with the orchestrator
- **Task Reasoning**: Provides analysis, planning, and natural language understanding
- **Health Monitoring**: REST API for service health checks
- **Model Management**: Support for different Ollama models

## Prerequisites

- **Ollama** must be installed and running locally
- Required Ollama models must be pulled (see setup below)

## Setup

### 1. Install Ollama

**Windows:**
```bash
# Download from https://ollama.ai/download
# Or use winget:
winget install Ollama.Ollama
```

**macOS:**
```bash
brew install ollama
```

**Linux:**
```bash
curl -fsSL https://ollama.ai/install.sh | sh
```

### 2. Pull Required Models

```bash
# Pull Llama 2 (default model)
ollama pull llama2

# Optional: Pull other models
ollama pull mistral
ollama pull codellama
ollama pull llama2:13b
```

### 3. Start Ollama Service

```bash
ollama serve
```

## Configuration

### Environment Variables

- `KAFKA_BROKER`: Kafka broker address (default: `localhost:9092`)
- `OLLAMA_MODEL`: Ollama model to use (default: `llama2`)
- `FLASK_ENV`: Flask environment (default: `production`)

## API Endpoints

### Health Check
```http
GET /health
```
Returns service health status and Ollama model information.

### Test Ollama
```http
GET /test-ollama
```
Tests Ollama connectivity with a simple prompt.

### List Models
```http
GET /models
```
Lists available Ollama models and current model in use.

## Kafka Topics

### Consumes
- `task.llm-agent.request`: Receives tasks from orchestrator

### Produces
- `task.llm-agent.response`: Sends completed task results

## Task Processing

The agent processes various types of tasks:

- **Analysis tasks**: Data analysis and insight generation
- **Planning tasks**: Step-by-step plan creation
- **Summarization tasks**: Content condensation and key point extraction
- **Reasoning tasks**: Logical analysis and problem solving

## Building and Running

### Local Development

```bash
# Install dependencies
pip install -r requirements.txt

# Set environment variables
export KAFKA_BROKER=localhost:9092
export OLLAMA_MODEL=llama2

# Run the agent
python src/app.py
```

### Docker

```bash
# Build image
docker build -t python-llm-agent .

# Run container
docker run -p 5001:5001 \
  -e KAFKA_BROKER=kafka:9092 \
  -e OLLAMA_MODEL=llama2 \
  python-llm-agent
```

### Docker Compose

The agent is included in the main `docker-compose.yml` file and will start automatically with the system.

## Monitoring

### Logs
```bash
# View agent logs
docker-compose logs -f python-llm-agent
```

### Health Check
```bash
curl http://localhost:5001/health
```

### Test Ollama Integration
```bash
curl http://localhost:5001/test-ollama
```

## Troubleshooting

### Ollama Connection Issues
1. Ensure Ollama is running: `ollama serve`
2. Check if model is available: `ollama list`
3. Verify model name in `.env` file

### Kafka Connection Issues
1. Ensure Kafka is running in Docker Compose
2. Check network connectivity: `docker network ls`
3. Verify broker address in environment variables

### Common Errors

**"model not found"**
```bash
ollama pull llama2
```

**"connection refused"**
- Ensure Ollama service is running
- Check firewall settings

**"kafka connection error"**
- Verify Kafka broker is accessible
- Check Docker network configuration

## Performance Tuning

### Model Selection
- `llama2`: Fast, good for general tasks
- `mistral`: Better reasoning capabilities
- `codellama`: Specialized for code-related tasks

### Ollama Options
The agent uses these default options:
- `temperature`: 0.7 (creativity vs consistency)
- `top_p`: 0.9 (nucleus sampling)
- `num_predict`: 500 (max tokens)

## Extending the Agent

### Adding New Task Types
1. Modify `_create_reasoning_prompt()` method
2. Add task type detection logic
3. Customize prompts for specific domains

### Custom Models
1. Pull new models with Ollama
2. Update `OLLAMA_MODEL` environment variable
3. Test with `/test-ollama` endpoint

## Architecture

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│ Orchestrator│───▶│   Kafka     │───▶│ LLM Agent  │
│             │    │             │    │             │
└─────────────┘    └─────────────┘    └─────────────┘
                                              │
                                              ▼
                                       ┌─────────────┐
                                       │   Ollama    │
                                       │   (Local)   │
                                       └─────────────┘
```