# Tradeoffs

## SQLite

- **Why:** zero external infra for local + simple deploy story; good enough for assessment scale and read-heavy aggregations.
- **Cost:** not ideal for high concurrent writes / multi-region HA; would move to Postgres for a real HRIS.

## Rails API + separate React SPA

- **Why:** clear boundary, easy to test API independently, aligns with “React” constraint and common team skills.
- **Cost:** two deployables and CORS/production URL configuration (vs Next.js full-stack in one app).

## Pagination response shape (`{ employees, meta }`)

- **Why:** stable contract for tables; avoids dumping 10k rows to the browser.
- **Cost:** breaking change vs a raw array; UI must always read `employees`.

## Seeding strategy (development)

- **Why:** `EmployeeSeeder` uses batched `insert_all` for speed; `db/seeds.rb` wires dev-only reset to keep demos reproducible.
- **Cost:** destructive `delete_all` in development is not appropriate for production; production seeding would need an explicit, safe policy (idempotent upsert or one-time job).

## Insights computed on read

- **Why:** simplest correct implementation for MVP dataset sizes.
- **Cost:** heavy analytics would need pre-aggregation/materialized views/caches.

## Cross-currency salary aggregations

- **Why:** Each employee carries their own `currency` (ISO 4217), but the insights endpoint groups salaries by country only and reports raw numbers. In the seeded dataset country and currency map 1:1 (India→INR, USA→USD, etc.), so the aggregations are coherent in practice.
- **Cost:** if HR creates expat-style employees who keep a non-local currency (e.g. a Canadian on USD comp working from London), the by-country aggregation will mix amounts across currencies and produce a misleading number. Robust fix would be either grouping by `(country, currency)` or normalizing to a base currency via FX rates; both are out of scope for the MVP. The Employees table renders `<salary> <currency>` per row so the per-employee value is always unambiguous.

## Search implemented in SQL `LIKE`

- **Why:** small feature, works across name/title/country without extra services.
- **Cost:** not full-text search quality at huge scale; would consider Postgres `tsvector` or a search engine later.

## No authentication in MVP

- **Why:** not required by the exercise text; speeds delivery of HR workflows.
- **Cost:** not shippable broadly without authN/authZ and auditing.
