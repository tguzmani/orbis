# Orbis — Distributed E-Commerce Platform

A distributed e-commerce platform built as an NX monorepo with NestJS
microservices. Orbis implements 24 distributed systems patterns — each
expressed as a TypeScript interface and explicitly implemented in the
service where it applies.

## Architecture

```
┌────────────────────────────────────────────────────────────────────┐
│                         API Gateway :3001                         │
│              JWT · Rate Limiter · Circuit Breaker                 │
└──────┬──────────────┬──────────────┬──────────────┬───────────────┘
       │              │              │              │
  ┌────▼────┐   ┌─────▼─────┐  ┌────▼────┐  ┌─────▼──────┐
  │  Auth   │   │  Orders   │  │ Payment │  │ Inventory  │
  │ :3002   │   │  :3003    │  │ :3004   │  │  :3005     │
  │         │   │ Saga      │  │Bulkhead │  │Read-through│
  │Refresh  │   │ Outbox    │  │Idempot. │  │  Cache     │
  │Rotation │   │ CQRS      │  │ Retry   │  │ Pub/Sub    │
  └────┬────┘   └─────┬─────┘  └────┬────┘  └─────┬──────┘
       │              │              │              │
  ┌────▼──────────────▼──────────────▼──────────────▼───────────────┐
  │                       RabbitMQ (Topic Exchange)                 │
  │    platform.events · platform.dlx · Dead Letter Queues         │
  └──────────────────────────────┬─────────────────────────────────┘
                                 │
                      ┌──────────▼──────────┐
                      │   Notifications     │
                      │      :3006          │
                      │  DLQ · Fallback     │
                      │  Poison Message     │
                      └─────────────────────┘

  ┌─────────────┐  ┌───────────┐  ┌──────────┐  ┌───────────┐
  │ PostgreSQL  │  │   Redis   │  │  Jaeger  │  │Toxiproxy  │
  │ 5 databases │  │Cache+Queue│  │ Tracing  │  │  Chaos    │
  └─────────────┘  └───────────┘  └──────────┘  └───────────┘
```

## Quick Start

### Prerequisites

- Node.js 22+
- Docker & Docker Compose
- npm

### 1. Install dependencies

```bash
npm install
```

### 2. Start infrastructure

```bash
docker compose -f infra/docker-compose.yml up -d
```

This starts PostgreSQL (with 5 isolated databases), RabbitMQ, Redis,
Jaeger, Prometheus, Grafana, Bull Board, and Toxiproxy.

### 3. Run services

```bash
# Run a single service
npx nx serve orbis-api-gateway

# Run all services
npx nx run-many -t serve
```

### 4. Access dashboards

| Dashboard              | URL                         | Credentials   |
|------------------------|-----------------------------|---------------|
| Swagger (per service)  | http://localhost:{port}/api  | —             |
| RabbitMQ Management    | http://localhost:15672       | admin / admin |
| Jaeger UI              | http://localhost:16686       | —             |
| Grafana                | http://localhost:3100        | admin / admin |
| Prometheus             | http://localhost:9090        | —             |
| Bull Board             | http://localhost:3010        | —             |
| Toxiproxy API          | http://localhost:8474        | —             |

## Service Ports

| Service                      | Port |
|------------------------------|------|
| orbis-api-gateway            | 3001 |
| orbis-auth-service           | 3002 |
| orbis-order-service          | 3003 |
| orbis-payment-service        | 3004 |
| orbis-inventory-service      | 3005 |
| orbis-notification-service   | 3006 |
| orbis-chaos-service          | 3007 |

## Project Structure

```
orbis/
├── apps/                          NestJS microservices
│   ├── orbis-api-gateway/         JWT auth, rate limit, circuit breaker
│   ├── orbis-auth-service/        Login, refresh rotation, blacklist
│   ├── orbis-order-service/       Saga orchestrator, outbox, CQRS
│   ├── orbis-payment-service/     Retry, bulkhead, idempotency
│   ├── orbis-inventory-service/   Pub/sub consumer, read-through cache
│   ├── orbis-notification-service/ MQ consumer, DLQ, fallback
│   └── orbis-chaos-service/       Fault injection API (dev only)
├── libs/                          Shared libraries
│   ├── shared-resilience/         Pattern interfaces
│   ├── shared-events/             Typed event DTOs
│   ├── shared-auth/               JWT guards, decorators
│   └── shared-observability/      OpenTelemetry, metrics, health
├── infra/                         Infrastructure configs
│   ├── docker-compose.yml
│   ├── postgres/init.sql
│   ├── prometheus/
│   ├── grafana/
│   └── toxiproxy/
├── Dockerfile                     Shared multi-stage build
└── CLAUDE.md                      Context for AI-assisted development
```

## DDD Structure (per service)

Each service follows Domain-Driven Design internally:

```
src/
├── domain/           Entities, Value Objects, Domain Events, repo interfaces
├── application/      Commands, Queries, Handlers (Sagas live here)
├── infrastructure/   TypeORM repos, RabbitMQ, Redis, resilience impls
└── presentation/     Controllers, DTOs, guards
```

## Distributed Patterns Implemented

| Pattern              | Service(s)                       |
|----------------------|----------------------------------|
| Circuit Breaker      | API Gateway                      |
| Rate Limiter         | API Gateway                      |
| Saga Orchestrator    | Order Service                    |
| Transactional Outbox | Order Service                    |
| CQRS                 | Order Service                    |
| Event Sourcing       | Order Service                    |
| Bulkhead             | Payment Service                  |
| Retry with Backoff   | Payment Service                  |
| Idempotency Key      | Payment Service                  |
| Read-Through Cache   | Inventory Service                |
| Pub/Sub Consumer     | Inventory Service                |
| Dead Letter Queue    | Notification Service             |
| Fallback             | Notification Service             |
| Poison Message       | Notification Service             |
| Token Blacklist      | Auth Service + API Gateway       |
| Refresh Rotation     | Auth Service                     |

## Chaos Testing

```bash
# Stop a service
docker compose -f infra/docker-compose.yml stop orbis-payment-service

# Add latency via Toxiproxy
curl -X POST http://localhost:8474/proxies/orbis-payment-service/toxics \
  -d '{"name":"latency","type":"latency","attributes":{"latency":2000}}'

# Enable partial failures via Chaos Service
curl -X POST http://localhost:3007/api/chaos/enable \
  -d '{"faultType":"partial","probability":0.5}'
```

## License

MIT
# orbis
