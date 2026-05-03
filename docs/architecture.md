# Architecture

## High-level system

```mermaid
flowchart LR
  subgraph client [Browser]
    UI[React SPA Vite]
  end
  subgraph server [Rails API]
    API[Controllers Api V1]
    AR[ActiveRecord Models]
    DB[(SQLite)]
  end
  UI -->|HTTP JSON /api| API
  API --> AR
  AR --> DB
```

## Repository layout (monorepo)

| Area | Path | Role |
|------|------|------|
| API | `app/controllers/api/v1/` | JSON endpoints for employees + insights |
| Domain | `app/models/` | `Employee` validations |
| Seeding | `app/services/employee_seeder.rb`, `db/seeds.rb`, `db/*.txt` | Bulk insert seed |
| Tests | `spec/models`, `spec/requests`, `spec/services`, `spec/db` | RSpec coverage |
| UI | `frontend/` | React app (Ant Design, React Router, axios) |

## API surface (summary)

- **Employees:** CRUD + **paginated index** with `{ employees, meta }` and optional `search`.
- **Insights:** aggregated metrics derived from `employees` rows.

## Local integration

- **Vite dev server** proxies `/api` → **Rails** (`frontend/vite.config.js`) to avoid CORS friction during development.
- **Production UI** should set `VITE_API_BASE_URL` to the deployed API origin (see `frontend/.env.example`).

## Data flow (typical read)

1. UI calls `GET /api/v1/employees?page=&per_page=&search=`.
2. Rails applies filters + pagination, returns JSON envelope.
3. UI renders Ant Design `Table` with server-driven pagination.
