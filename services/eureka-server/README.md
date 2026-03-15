# Eureka Server

Service Discovery Server for the Multi-Agent AI Microservices System. Acts as a registry where all microservices register themselves and discover other services.

## Features

- Service registration and discovery
- Health monitoring of registered services
- Load balancing support
- Service instance management

## Configuration

- Port: 8761
- Web UI: http://localhost:8761
- Self-preservation: Disabled for development

## Service Registration

All microservices automatically register with Eureka on startup:
- API Gateway (api-gateway)
- Orchestrator (orchestrator)
- Python LLM Agent (python-llm-agent)
- Python ML Agent (python-ml-agent)
- React Frontend (react-frontend)

## Building

```bash
mvn clean package
```

## Running

```bash
java -jar target/eureka-server-0.0.1-SNAPSHOT.jar
```

Or with Docker:

```bash
docker build -t eureka-server .
docker run -p 8761:8761 eureka-server
```

## Monitoring

- Eureka Dashboard: http://localhost:8761
- Health check: `GET /actuator/health`
- Registered services: View in Eureka dashboard