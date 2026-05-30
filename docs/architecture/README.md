# Sirius Architecture

See the solution design in the project README and upcoming OpenAPI spec at `docs/api/openapi.yaml`.

## Backend modules

- `auth` — JWT login, refresh, password reset
- `school` — tenant schools and subscriptions
- `student`, `teacher`, `academic` — core SIS
- `attendance`, `assignment`, `exam` — academic operations
- `communication`, `dashboard`, `ai` — portals and differentiators

## Database

Flyway migrations live in `backend/src/main/resources/db/migration/`.
