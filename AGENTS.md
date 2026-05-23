# AGENTS.md

## Cursor Cloud specific instructions

### Project Overview

Smart Order Orchestrator: an e-commerce order orchestration system with a Java 21 / Spring Boot 3.3 backend and a React 18 / Vite / TypeScript frontend. See `README.md` for full architecture details.

### Required Services

| Service | Port | How to Start |
|---------|------|-------------|
| PostgreSQL 16 | 5432 | `sudo docker compose up -d postgres` (from repo root) |
| Backend (Spring Boot) | 8081 | `cd backend && MESSAGE_BROKER_TYPE=IN_MEMORY SPRING_MAIN_ALLOW_BEAN_DEFINITION_OVERRIDING=true mvn spring-boot:run` |
| Frontend (Vite) | 5173 | `cd frontend && npm run dev` |

### Startup Gotchas

- **Docker daemon**: Must be started manually with `sudo dockerd &>/tmp/dockerd.log &` before running `docker compose`. Also run `sudo chmod 666 /var/run/docker.sock` if Docker socket permissions are restrictive.
- **Bean override conflict**: The backend has a `KafkaConsumerMetrics` bean that conflicts with Spring Boot's auto-configured `kafkaConsumerMetrics`. Pass `SPRING_MAIN_ALLOW_BEAN_DEFINITION_OVERRIDING=true` when running the backend.
- **Kafka optional**: Set `MESSAGE_BROKER_TYPE=IN_MEMORY` to skip Kafka. The backend gracefully falls back to an in-memory event publisher.
- **External APIs**: AbacatePay has a dev API key hardcoded in `application.yml`. OpenAI is optional (empty key is fine; risk analysis will return PENDING).
- **Integration tests (Testcontainers)**: The `*IntegrationTest` tests use Testcontainers for Kafka (`apache/kafka:3.7.0`) and PostgreSQL. The Kafka Testcontainer does not work in nested Docker (Docker-in-Docker in Firecracker VM) environments. Unit tests (`mvn test -Dtest.exclude.pattern='**/integration/**,**/*IntegrationTest*'`) run without Docker.

### Common Commands

- **Backend lint (compile check)**: `cd backend && mvn compile -q`
- **Backend unit tests**: `cd backend && mvn test -Dtest.exclude.pattern='**/integration/**,**/*IntegrationTest*'`
- **Frontend lint**: `cd frontend && npm run lint`
- **Frontend dev**: `cd frontend && npm run dev`
- **Frontend build**: `cd frontend && npm run build`

### Ports Summary

Backend API: `http://localhost:8081/api/v1/orders`
Swagger UI: `http://localhost:8081/swagger-ui/index.html`
Frontend: `http://localhost:5173`
PostgreSQL: `localhost:5432` (user: `postgres`, pass: `postgres`, db: `smartorder`)
