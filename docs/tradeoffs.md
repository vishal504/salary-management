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

- **Why:** Insights group salaries by `(country, currency)`, `(job_title, country, currency)`, and `(job_title, currency)` so every aggregated number is meaningful within a single currency. In the seeded dataset country and currency map 1:1 (India→INR, USA→USD, etc.), so the result has the same row count as a country-only grouping. If HR introduces expats with non-local currency, that simply produces an additional row rather than corrupting an existing average.
- **Cost:** No FX normalization, so cross-currency comparisons (e.g. "average comp globally") cannot be answered by the current endpoint. A future enhancement could either pull live FX rates and report a base-currency view, or pre-aggregate snapshots; both are out of scope for the MVP.

## Search implemented in SQL `LIKE`

- **Why:** small feature, works across name/title/country without extra services.
- **Cost:** not full-text search quality at huge scale; would consider Postgres `tsvector` or a search engine later.

## No authentication in MVP

- **Why:** the brief describes one HR user and one app, so adding login wouldn't change the user experience — it would just add work. It would also mean rewriting every existing controller spec to sign in first, which is real effort the brief never asked for.
- **Cost:** the app isn't safe to put on a public URL as-is. Anyone who can reach the Rails port can list, create, update, and delete employees. That's fine for a local demo and an interviewer, not for production.

### How I'd add it if it had to ship

I'd do it in roughly this order, and I'd start with the parts that are hardest to retrofit later:

1. **A `User` model first.** Email, `has_secure_password`, a `role` field (`hr` or `admin` to start), and an `active` flag. Seed one dev HR user with a known password so the team can log in immediately after pulling.

2. **Sessions over JWT, not Rails cookies.** `POST /api/v1/sessions` returns a short-lived access token in JSON, and a long-lived refresh token in a `httpOnly`, `Secure`, `SameSite=Lax` cookie. `DELETE` revokes it, `POST /sessions/refresh` rotates the access token. The reason for JWT over plain Rails sessions is purely operational: in production the SPA and API live on different origins, and cookie auth across origins is a fight you don't need to have.

3. **One gate, in one place.** Extract an `Api::V1::BaseController` with `before_action :authenticate_hr!`. It decodes the bearer token, sets `Current.user`, and returns `401 { error: ... }` on failure. Both existing controllers inherit from it. Then add a `sign_in_as(user)` helper for request specs and use it everywhere — that's most of the diff and it's mechanical.

4. **Login UI on the frontend.** A `/login` page (Ant Design form), an `AuthContext` that holds the access token in memory only (never `localStorage` — that's an XSS gift), an axios request interceptor that adds the `Authorization` header, and a response interceptor that hits `/sessions/refresh` once on a 401 before retrying. Existing routes wrapped in `<RequireAuth>` so the table is unreachable without a session. A logout button in the layout that clears state and calls `DELETE /sessions`.

5. **Authorization, separate from authentication.** For now, a `require_role!(:hr)` on mutating actions is enough. The day the product grows past one HR team, I'd reach for Pundit and per-record policies — for example, an HR manager only sees employees in their own org unit.

6. **An audit trail.** Drop in `paper_trail` and write `whodunit = Current.user.id` on every create/update/delete to `Employee`. A `GET /employees/:id/audit` endpoint and a small timeline in the UI is enough to answer "who changed Asha's salary last week".

7. **Operational hardening.** Rate-limit `/sessions` with `rack-attack` (something like 5 failed attempts per 15 minutes per IP and per email). Enforce HTTPS, set HSTS and a Content-Security-Policy header, keep the JWT signing key in Rails credentials so it can be rotated, and lock accounts after repeated failed logins.

The point of writing this out isn't to suggest I'd ship all of it — most of it is overkill for an MVP. It's to show that the missing login is a deliberate scope decision, and that I know what the next steps look like and roughly how long each one takes.
