# Sirius Backend

Spring Boot 4 API with Flyway, JWT scaffolding, and OpenAPI.

## Run locally

```bash
# Start MySQL (from repo root)
cd ../docker && docker compose -f docker-compose.dev.yml up -d

mvn spring-boot:run
```

## Tests

```bash
mvn test
```

Context-load test runs without a database (autoconfig excluded).
