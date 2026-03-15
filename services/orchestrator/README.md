# Orchestrator Service

The central brain of the Multi-Agent AI Microservices System. This Spring Boot service coordinates tasks between different AI agents.

## Features

- REST API for task creation and monitoring
- Kafka-based communication with AI agents
- Service discovery with Eureka
- Task orchestration and result aggregation

## API Endpoints

- `POST /api/tasks` - Create a new task
- `GET /api/tasks/{taskId}` - Get task status and results
- `GET /api/tasks` - Get all tasks

## Configuration

- Port: 8081
- Eureka: http://localhost:8761/eureka/
- Kafka: localhost:9092

## Building

```bash
mvn clean package
```

## Running

```bash
java -jar target/orchestrator-0.0.1-SNAPSHOT.jar
```

Or with Docker:

```bash
docker build -t orchestrator .
docker run -p 8081:8081 orchestrator
```