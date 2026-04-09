# Orbis — Distributed E-Commerce Platform

## What is this?

Orbis is a distributed e-commerce platform built as an NX monorepo with
NestJS microservices. It implements 24 distributed systems patterns in a
realistic, runnable context. Each pattern is expressed as a TypeScript
interface in `@orbis/shared-resilience` and implemented explicitly with
`implements` in the service where it applies.

## Stack

- **Monorepo:** NX with npm workspaces
- **Services:** NestJS (TypeScript strict)
- **Database:** PostgreSQL (one instance, isolated DB per service)
- **Broker:** RabbitMQ (topic exchange, DLQ per consumer)
- **Cache/Queues:** Redis + BullMQ
- **Tracing:** Jaeger via OpenTelemetry
- **Metrics:** Prometheus + Grafana
- **Chaos:** Toxiproxy for network fault injection
- **Containers:** Docker Compose

## Common commands

```bash
# Start all infrastructure
# Note: Postgres mapped to host:5433, Redis to host:6380, Grafana to host:3100
# (to avoid conflicts with host-level services)
docker compose -f infra/docker-compose.yml up -d

# Run a single service
npx nx serve orbis-api-gateway

# Build a service
npx nx build orbis-order-service

# Run all builds
npx nx run-many -t build

# Lint
npx nx run-many -t lint
```

## Repository layout

```
apps/
  orbis-api-gateway/        Port 3001 — JWT auth, rate limit, circuit breaker
  orbis-auth-service/       Port 3002 — login, refresh rotation, blacklist
  orbis-order-service/      Port 3003 — saga, outbox, CQRS, event sourcing
  orbis-payment-service/    Port 3004 — retry, bulkhead, idempotency
  orbis-inventory-service/  Port 3005 — pub/sub consumer, read-through cache
  orbis-notification-service/ Port 3006 — MQ consumer, DLQ, fallback
  orbis-chaos-service/      Port 3007 — fault injection API (dev only)
libs/
  shared-resilience/        Pattern interfaces (CircuitBreaker, Saga, etc.)
  shared-events/            Typed event DTOs
  shared-auth/              JWT guards, decorators
  shared-observability/     OpenTelemetry, HealthCheck, Prometheus
infra/
  docker-compose.yml        All infrastructure services
  postgres/init.sql          Creates 5 isolated databases
  prometheus/               Scrape configs
  grafana/                  Datasource + dashboard provisioning
  toxiproxy/                Proxy configs for fault injection
```

## DDD structure per service

Each app follows this internal layout under `src/`:
- `domain/` — Entities, Value Objects, Domain Events, repository interfaces
- `application/` — Commands, Queries, Handlers (Sagas live here)
- `infrastructure/` — TypeORM repos, RabbitMQ publisher, Redis, resilience impls
- `presentation/` — NestJS controllers, DTOs, guards

## Pattern conventions

1. Every pattern has its contract interface in `@orbis/shared-resilience`
2. Concrete implementations live in `infrastructure/` of each service
3. Handlers in `application/` depend on interfaces, never concrete classes
4. Patterns declared with `implements` keyword for visibility

## Database isolation

One PostgreSQL instance, five databases. No cross-database queries.
Inter-service communication is HTTP (sync) or RabbitMQ (async) only.

| Database          | Service                    |
|-------------------|----------------------------|
| db_auth           | orbis-auth-service         |
| db_orders         | orbis-order-service        |
| db_payments       | orbis-payment-service      |
| db_inventory      | orbis-inventory-service    |
| db_notifications  | orbis-notification-service |

## Ports

| Service                     | Port  |
|-----------------------------|-------|
| orbis-api-gateway           | 3001  |
| orbis-auth-service          | 3002  |
| orbis-order-service         | 3003  |
| orbis-payment-service       | 3004  |
| orbis-inventory-service     | 3005  |
| orbis-notification-service  | 3006  |
| orbis-chaos-service         | 3007  |
| Grafana                     | 3100  |
| Bull Board                  | 3010  |
| RabbitMQ Management         | 15672 |
| Jaeger UI                   | 16686 |
| Prometheus                  | 9090  |
| Toxiproxy API               | 8474  |
