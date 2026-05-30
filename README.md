# Sirius

AI-powered school management system — monorepo (Spring Boot 4 + Angular 20).

## Structure

```
sirius/
├── backend/          # Java 25, Spring Boot 4, Flyway, JWT
├── frontend/         # Angular 20, Material, standalone components
├── docker/           # Docker Compose (full stack or MySQL-only dev)
└── docs/             # Architecture & API docs (future)
```

## Prerequisites

- Java 25
- Maven 3.9+
- Node.js 20+ (22 recommended)
- Docker Desktop (optional, for MySQL / full stack)

## Quick start (local dev)

### 1. Start MySQL

```bash
cd docker
docker compose -f docker-compose.dev.yml up -d
```

### 2. Backend

Requires MySQL with schema applied (Flyway runs automatically on startup via `spring-boot-starter-flyway`).

```bash
cd backend
mvn spring-boot:run
```

If you see `Schema validation: missing table [roles]`, the database is empty or Flyway did not run — start MySQL via Docker (step 1) and restart the API.

- API: http://localhost:8090
- Swagger UI: http://localhost:8090/swagger-ui.html
- Health: http://localhost:8090/actuator/health

### 3. Frontend

```bash
cd frontend
npm install
npm start
```

- App: http://localhost:4200

## Full stack (Docker)

```bash
cd docker
cp ../.env.example ../.env   # edit secrets
docker compose up --build
```

## Default seeded roles

`SUPER_ADMIN`, `SCHOOL_ADMIN`, `TEACHER`, `PARENT`, `STUDENT`

## Dev login (after backend starts with `dev` profile)

| Field | Value |
|-------|-------|
| School code | `DEMO` |
| Email | `admin@school.local` |
| Password | `password` |

## License

Proprietary — Entomo
