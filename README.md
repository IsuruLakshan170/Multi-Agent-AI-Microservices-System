# 🚀 Offline Multi-Agent AI Microservices System

A fully offline AI system built using multiple microservices where several AI agents work together to complete tasks. Everything runs locally in Docker with no external API dependencies.

## 🏗️ Architecture Overview

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   React UI      │────│   API Gateway   │────│  Orchestrator   │
│   (Port 3000)   │    │   (Port 8080)   │    │  (Port 8081)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                    ┌─────────────────┐
                    │    Eureka       │
                    │   Discovery     │
                    │   (Port 8761)   │
                    └─────────────────┘
                             │
                    ┌─────────────────┐
                    │     Kafka       │
                    │   (Port 9092)   │
                    └─────────────────┘
                             │
                ┌────────────┼────────────┐
                │            │            │
        ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
        │ Python LLM   │ │ Python ML    │ │  Optional    │
        │   Agent      │ │   Agent      │ │   Agents     │
        │ (Port 5001)  │ │ (Port 5002)  │ │              │
        └──────────────┘ └──────────────┘ └──────────────┘
```

## 🧱 Core Components

### **1. React Frontend** (Port 3000)
- User interface for task creation and monitoring
- Real-time progress tracking
- Health dashboard for all services

### **2. API Gateway** (Port 8080)
- Single entry point for all requests
- Routes traffic to appropriate services
- Load balancing and request filtering

### **3. Eureka Server** (Port 8761)
- Service discovery and registration
- Health monitoring of all services
- Dynamic service location

### **4. Orchestrator** (Port 8081)
- Central task coordination
- Intelligent agent selection
- Result aggregation and final output

### **5. Kafka** (Port 9092)
- Asynchronous messaging between services
- Event-driven communication
- Reliable message delivery

### **6. Python LLM Agent** (Port 5001)
- Natural language processing
- Task planning and reasoning
- Uses local Ollama/GPT4All models

### **7. Python ML Agent** (Port 5002)
- Machine learning predictions
- Data analysis and classification
- Uses scikit-learn, PyTorch locally

## 🚀 Quick Start

### Prerequisites
- Docker and Docker Compose
- Java 17+ (for local development)
- Python 3.9+ (for Python agents)
- Node.js 16+ (for React frontend)

### 1. Clone and Navigate
```bash
cd "Multi-Agent AI Microservices System"
```

### 2. Start All Services
```bash
cd docker
docker-compose up --build
```

### 3. Access the System
- **React UI**: http://localhost:3000
- **API Gateway**: http://localhost:8080
- **Eureka Dashboard**: http://localhost:8761
- **Kafka UI**: http://localhost:8082
- **LLM Agent API**: http://localhost:5001

### 4. Create Your First Task
```bash
curl -X POST http://localhost:8080/api/tasks \
  -H "Content-Type: application/json" \
  -d '{"description": "Analyze today'\''s logs and summarize errors"}'
```

## 📁 Project Structure

```
Multi-Agent AI Microservices System/
├── docker/
│   └── docker-compose.yml          # Complete system orchestration
├── services/
│   ├── api-gateway/                # Spring Cloud Gateway
│   ├── eureka-server/              # Service Discovery
│   ├── orchestrator/               # Task Orchestrator
│   ├── python-llm-agent/           # LLM Reasoning Agent
│   ├── python-ml-agent/            # ML Prediction Agent
│   ├── react-frontend/             # React Dashboard
│   └── optional-agents/            # Extensible agent framework
├── docs/                           # Documentation
└── scripts/                        # Build and deployment scripts
```

## 🔧 Development

### Individual Service Development

Each service can be developed independently:

```bash
# Java services (API Gateway, Orchestrator, Eureka)
cd services/orchestrator
mvn spring-boot:run

# Python agents
cd services/python-llm-agent
python app.py

# React frontend
cd services/react-frontend
npm start
```

### Adding New Agents

1. Create new service directory under `services/`
2. Implement Kafka producers/consumers
3. Register with Eureka
4. Add to docker-compose.yml
5. Update orchestrator logic

## 🔍 Monitoring & Debugging

- **Eureka Dashboard**: View registered services
- **Kafka UI**: Monitor message flows
- **Spring Boot Actuator**: Health checks at `/actuator/health`
- **Application Logs**: `docker-compose logs -f [service-name]`

## 🎯 Key Features

✅ **100% Offline** - No cloud dependencies  
✅ **Multi-Agent Architecture** - Specialized AI components  
✅ **Event-Driven** - Kafka-based communication  
✅ **Service Discovery** - Dynamic service location  
✅ **Scalable** - Easy to add new agents  
✅ **Containerized** - Docker deployment  
✅ **Modern Stack** - Spring Boot, React, Python AI  

## 📚 API Documentation

### Create Task
```http
POST /api/tasks
Content-Type: application/json

{
  "description": "Analyze dataset and predict trends"
}
```

### Get Task Status
```http
GET /api/tasks/{taskId}
```

### List All Tasks
```http
GET /api/tasks
```

## 🤝 Contributing

1. Choose a service to implement
2. Follow the established patterns
3. Add comprehensive tests
4. Update documentation
5. Submit pull request

## 📄 License

This project is open source and available under the MIT License.