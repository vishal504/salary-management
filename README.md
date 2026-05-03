# Salary Management

A small, usable salary management tool for HR. Supports CRUD on employees and a salary-insights view with min / max / average / median salary by country, average salary by job title and country, and the top-paying job titles globally — all aggregations grouped by currency.

Built as a Rails 8 API + React (Vite) SPA in a monorepo.

## Stack

- **Backend:** Ruby on Rails 8.1 (API mode), Ruby 3.3.1, SQLite
- **Frontend:** React 19 + Vite, Ant Design, React Router, axios
- **Tests:** RSpec (model, request, service, db specs) + Vitest + React Testing Library on the SPA

## Repository layout

```
salary-api/
├── app/
│   ├── controllers/api/v1/   # Employees + Insights JSON endpoints
│   ├── models/employee.rb    # Validations
│   └── services/employee_seeder.rb
├── bin/
│   ├── dev                   # Runs Rails + Vite together via foreman
│   └── foreman               # Committed binstub (used by bin/dev)
├── db/
│   ├── first_names.txt
│   ├── last_names.txt
│   ├── seeds.rb              # Dev: resets and seeds 10k employees
│   └── migrate/
├── frontend/                 # React SPA (Vite)
│   └── src/
│       ├── api/              # axios client + endpoint wrappers
│       ├── layout/           # AppLayout (Ant Design)
│       ├── pages/            # Employees, EmployeeForm, Insights
│       │   └── __tests__/    # Vitest specs
│       └── test/             # Vitest setup (jest-dom, matchMedia shim)
├── spec/                     # RSpec tests
├── Procfile.dev              # web: Rails on :3000, js: Vite on :5173
└── docs/
    ├── planning.md
    ├── architecture.md
    ├── tradeoffs.md
    ├── performance.md
    └── ai-prompts.md
```

## Prerequisites

- **Ruby 3.3.1** (managed via [rbenv](https://github.com/rbenv/rbenv) or asdf)
- **Node.js 20.x** and npm
- **SQLite 3** (preinstalled on macOS; on Linux: `apt install sqlite3 libsqlite3-dev`)
- **Bundler 2.5+** (`gem install bundler`)
- macOS or Linux. (Windows is not actively supported by this setup.)

## Quick start (clone to running app)

```bash
# 1. Clone
git clone git@github.com:vishal504/salary-management.git
cd salary-management/salary-api

# 2. Use the right Ruby
rbenv install 3.3.1   # if not already installed
rbenv local 3.3.1     # this directory uses 3.3.1 (.ruby-version is committed)
ruby -v               # should print 3.3.1

# 3. Backend dependencies + database
bundle install
bin/rails db:prepare

# 4. (Optional) Seed 10,000 employees for a realistic dataset
bin/rails db:seed

# 5. Frontend dependencies
cd frontend
npm install
cd ..
```

## Running the app locally

### Option A — Single command (recommended)

```bash
bin/dev
```

This runs both processes via [`foreman`](https://github.com/ddollar/foreman) using `Procfile.dev` (Rails on `:3000` and Vite on `:5173`). `foreman` is a `Gemfile` dependency and `bin/foreman` is a committed binstub, so `bundle install` is enough — no system-wide gem installs required. Ctrl-C stops both.

### Option B — Two terminals

**Terminal 1 — Rails API (port 3000):**

```bash
bin/rails server
```

**Terminal 2 — React frontend (port 5173):**

```bash
cd frontend
npm run dev
```

Either way, open: **http://localhost:5173**

The Vite dev server proxies `/api/*` to `http://127.0.0.1:3000` (see `frontend/vite.config.js`), so the SPA can call the Rails API without CORS issues. CORS is also configured server-side for `http://localhost:5173`.

## Running the tests

### Backend (RSpec)

```bash
bundle exec rspec
```

Covers:

- `spec/models/employee_spec.rb` — model validations
- `spec/requests/employees_spec.rb` — Employees CRUD + pagination + search + currency validator
- `spec/requests/insights_spec.rb` — `/api/v1/insights` aggregations grouped by currency
- `spec/requests/cors_spec.rb` — CORS allow-origin
- `spec/db/employee_indexes_spec.rb` — indexes present
- `spec/services/employee_seeder_spec.rb` — 10k seed performance + correctness

### Frontend (Vitest + React Testing Library)

```bash
cd frontend
npm test          # one-shot
npm run test:watch  # watch mode
```

Covers a smoke test for the `Employees` page (`src/pages/__tests__/Employees.test.jsx`) that mocks the API client and asserts:

- rows from the mocked `listEmployees` render with `<amount> <currency>` formatting
- the empty state renders cleanly when the API returns no employees

## Seeding 10,000 employees

The seeder:

- Reads from `db/first_names.txt` and `db/last_names.txt`.
- Inserts in batches via `Employee.insert_all` (no per-row callbacks/validations) for speed.
- Is invoked from `db/seeds.rb` **only in `Rails.env.development`** (it is destructive — it calls `Employee.delete_all`).

Run it:

```bash
bin/rails db:seed
```

Or directly in a console:

```ruby
EmployeeSeeder.seed!(count: 10_000)
```

The test suite asserts that 10,000 inserts complete in under 5 seconds.

## API surface

Base path: `/api/v1`

| Method | Path | Description |
|--------|------|-------------|
| GET    | `/employees`              | Paginated list. Query params: `page` (default 1), `per_page` (default 25, max 100), `search`. Returns `{ employees, meta }`. |
| GET    | `/employees/:id`          | Show one employee. Returns 404 with `{ error }` if not found. |
| POST   | `/employees`              | Create. Body: `{ employee: { full_name, email, job_title, department, country, salary, currency } }`. `currency` is a 3-letter ISO code (e.g. `INR`, `USD`). Returns 422 with `{ errors: [...] }` on validation failure. |
| PUT    | `/employees/:id`          | Update. Same body shape, all fields optional. Same 422 envelope on validation failure. |
| DELETE | `/employees/:id`          | Delete. Returns 204. |
| GET    | `/insights`               | `{ by_country: [...], by_job_title_country: [...], top_paying_job_titles: [...] }` aggregations, all grouped by **currency** so salary numbers are never averaged across denominations. Each row carries its own `currency` (ISO code). `by_country` rows include `min_salary`, `max_salary`, `avg_salary`, `median_salary`, and `employee_count`. `top_paying_job_titles` returns up to 5 highest-average-paying `(job_title, currency)` combinations. |

Pagination response:

```json
{
  "employees": [ /* ...records... */ ],
  "meta": {
    "page": 1,
    "per_page": 25,
    "total_count": 10000,
    "total_pages": 400
  }
}
```

## Configuration

Environment variables that affect behavior:

| Var | Where | Default | Purpose |
|-----|-------|---------|---------|
| `FRONTEND_ORIGINS` | Rails | `http://localhost:5173` | Comma-separated list of allowed CORS origins. |
| `VITE_API_BASE_URL` | Frontend (`.env`) | empty (uses Vite proxy) | Override only for builds where the SPA must call a non-proxied API origin. |

A `frontend/.env.example` is provided.

## Documentation / artifacts

The `docs/` folder contains planning and engineering notes per the assessment:

- [`docs/planning.md`](docs/planning.md) — problem framing, scope, follow-ups
- [`docs/architecture.md`](docs/architecture.md) — components and data flow
- [`docs/tradeoffs.md`](docs/tradeoffs.md) — design decisions and their costs
- [`docs/performance.md`](docs/performance.md) — seed strategy and indexes
- [`docs/ai-prompts.md`](docs/ai-prompts.md) — TDD prompts log and AI usage

## Git history

The history is intentionally fine-grained — most features follow a `test: RED ...` → `feat: GREEN ...` (→ `refactor: ...` / `docs: ...`) pattern, so you can read the evolution of the solution one commit at a time.
