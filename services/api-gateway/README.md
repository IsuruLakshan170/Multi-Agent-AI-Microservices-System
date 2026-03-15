# API Gateway Service

The entry point for all external requests to the Multi-Agent AI Microservices System. This Spring Cloud Gateway service routes traffic to appropriate microservices.

## Features

- Request routing and load balancing
- Service discovery integration with Eureka
- Path rewriting for clean API design
- Request/response filtering
- Health monitoring and metrics

## Routing Configuration

- `/api/tasks/**` → `orchestrator` service
- All routes use load balancing (`lb://`) for service discovery

## Configuration

- Port: 8080 (main entry point)
- Eureka: http://localhost:8761/eureka/
- Routes: Configured in application.yml

## API Endpoints

The gateway exposes all downstream service endpoints under `/api/*`:

- `POST /api/tasks` - Create a new task
- `GET /api/tasks/{taskId}` - Get task status
- `GET /api/tasks` - List all tasks

## Building

```bash
mvn clean package
```

## Running

```bash
java -jar target/api-gateway-0.0.1-SNAPSHOT.jar
```

Or with Docker:

```bash
docker build -t api-gateway .
docker run -p 8080:8080 api-gateway
```

## Monitoring

- Health check: `GET /actuator/health`
- Gateway routes: `GET /actuator/gateway/routes`