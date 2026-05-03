# Planning notes — Salary management (HR)

## Problem

HR needs a **small, reliable tool** to manage employees and understand **salary distribution** across countries and roles, at org scale (~10,000 employees).

## Persona goals

- **CRUD:** add, view, update, and delete employees without touching the database.
- **Insights:** answer “what does pay look like by country?” and “what does this role pay in this country?” quickly.
- **Trust:** validations prevent obviously bad rows (missing name, zero salary, etc.).

## Scope chosen (MVP)

- **Backend:** Rails 8 API mode, SQLite, JSON APIs under `/api/v1`.
- **UI:** React (Vite) + Ant Design, routes for employees list/forms and insights.
- **Seeding:** 10,000 employees for realistic lists and aggregations; names from `db/first_names.txt` + `db/last_names.txt`.
- **Out of scope for MVP:** authentication/roles, audit log, compensation bands, imports/exports, advanced analytics.

## How AI was used (intent)

- Accelerate **TDD loops** (request/model specs first, then minimal implementation).
- Keep **increments small** so commit history explains evolution (per assessment).

## Follow-ups (if this were a longer product)

- AuthN/AuthZ (HR vs admin), field-level audit, richer employee profile (start date, department, pay currency), export, and soft deletes.
