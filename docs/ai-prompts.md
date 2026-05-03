## Other artifacts (non-prompt)

- Planning / scope: [`planning.md`](./planning.md)
- Architecture: [`architecture.md`](./architecture.md)
- Tradeoffs: [`tradeoffs.md`](./tradeoffs.md)
- Performance: [`performance.md`](./performance.md)

## Salary validation TDD

- Prompt given: "continue" after completing salary presence; proceed with strict RED -> GREEN workflow.
- Accepted/modified:
  - Added RED spec for non-positive salary in `spec/models/employee_spec.rb`.
  - Added GREEN validation `numericality: { greater_than: 0 }` for `salary` in `app/models/employee.rb`.
- Related commits:
  - `8c6d97f` test: RED - add failing non-positive salary spec
  - `a65035a` feat: GREEN - enforce salary greater than zero

## CORS setup TDD

- Prompt given: "yes" to continue with the next feature after model validations.
- Accepted/modified:
  - Added RED request spec in `spec/requests/cors_spec.rb` to assert allow-origin header for frontend localhost.
  - Added GREEN implementation with `rack-cors` gem and middleware config in `config/initializers/cors.rb`.
- Related commits:
  - `5f6cbcf` test: RED - add failing CORS allow-origin request spec
  - `5a79990` feat: GREEN - enable CORS for local React frontend

## Employees index API TDD

- Prompt given: "continue" to begin Employee CRUD API endpoint work.
- Accepted/modified:
  - Added RED request spec in `spec/requests/employees_spec.rb` asserting `GET /api/v1/employees` returns stored employees as JSON.
  - Added GREEN route and controller action for `GET /api/v1/employees`.
- Related commits:
  - `a914fff` test: RED - add failing employees index request spec
  - `aa97366` feat: GREEN - add employees index API endpoint

## Employees create API TDD

- Prompt given: "move to POST /api/v1/employees".
- Accepted/modified:
  - Added RED request spec in `spec/requests/employees_spec.rb` for successful employee creation.
  - Added GREEN route and controller `create` action with strong params for POST `/api/v1/employees`.
- Related commits:
  - `7ea7e91` test: RED - add failing employee create request spec
  - `8595246` feat: GREEN - add employee create API endpoint

## Employees show API TDD

- Prompt given: "continue" after completing POST endpoint.
- Accepted/modified:
  - Added RED request spec in `spec/requests/employees_spec.rb` for `GET /api/v1/employees/:id`.
  - Added GREEN route and controller `show` action to return requested employee JSON.
- Related commits:
  - `54d5cf9` test: RED - add failing employee show request spec
  - `71a947e` feat: GREEN - add employee show API endpoint

## Employees update API TDD

- Prompt given: "continue" after completing show endpoint.
- Accepted/modified:
  - Added RED request spec in `spec/requests/employees_spec.rb` for `PUT /api/v1/employees/:id`.
  - Added GREEN route and controller `update` action with strong params.
- Related commits:
  - `abedf24` test: RED - add failing employee update request spec
  - `e28c801` feat: GREEN - add employee update API endpoint

## Employees destroy API TDD

- Prompt given: "continue" after completing update endpoint.
- Accepted/modified:
  - Added RED request spec in `spec/requests/employees_spec.rb` for `DELETE /api/v1/employees/:id`.
  - Added GREEN route and controller `destroy` action returning HTTP 204 No Content.
- Related commits:
  - `9621e55` test: RED - add failing employee destroy request spec
  - `780eea9` feat: GREEN - add employee destroy API endpoint

## Insights API TDD

- Prompt given: "continue" after completing employee destroy endpoint.
- Accepted/modified:
  - Added RED request spec in `spec/requests/insights_spec.rb` for `GET /api/v1/insights` with expected `by_country` and `by_job_title_country` shapes.
  - Added GREEN `Api::V1::InsightsController#index` and route, aggregating from `Employee` with grouped min/max/avg/count and grouped averages.
- Related commits:
  - `4f224eb` test: RED - add failing insights salary aggregation request spec
  - `6f217fa` feat: GREEN - add salary insights API endpoint

## Employee indexes TDD

- Prompt given: "db indexes , seed" (indexes first).
- Accepted/modified:
  - Added RED spec in `spec/db/employee_indexes_spec.rb` asserting indexes on `country` and on `job_title` plus `country`.
  - Added GREEN migration `db/migrate/20260503180000_add_indexes_to_employees.rb` updating `db/schema.rb`.
- Related commits:
  - `6418357` test: RED - add failing employees table indexes spec
  - `4a74016` feat: GREEN - add indexes on employees for country and job title

## Employee bulk seed TDD

- Prompt given: "db indexes , seed" (bulk seed after indexes).
- Accepted/modified:
  - Added RED spec in `spec/services/employee_seeder_spec.rb` for 10,000 rows from `db/first_names.txt` and `db/last_names.txt` via `insert_all` in under 5 seconds.
  - Added GREEN `EmployeeSeeder`, name list files, and development-only `db/seeds.rb` wiring.
- Related commits:
  - `bc5f95b` test: RED - add failing bulk employee seeder spec
  - `e80dbd8` feat: GREEN - bulk seed 10k employees with insert_all

## Employees index pagination TDD

- Prompt given: "okiee good now continue with code".
- Accepted/modified:
  - Added RED request example for `GET /api/v1/employees` with `page` and `per_page` expecting `employees` plus `meta` (`total_count`, `total_pages`, etc.).
  - Updated existing index example and implemented offset pagination in `Api::V1::EmployeesController#index` with `per_page` capped at 100.
- Related commits:
  - `da6d39b` test: RED - add failing employees index pagination request spec
  - `b1ba2fd` feat: GREEN - paginate employees index with meta

## React frontend (start)

- Prompt given: "start with react".
- Accepted/modified:
  - Added optional `search` query on `GET /api/v1/employees` (case-insensitive match on name, job title, country) with request spec, for usable table search with pagination.
  - Replaced Vite starter UI with React Router + Ant Design: layout, `/employees` table (pagination, search, delete), `/employees/new` and `/employees/:id/edit` forms, `/insights` dashboard tables; axios client; Vite dev proxy to Rails `127.0.0.1:3000`; `frontend/.env.example` for `VITE_API_BASE_URL` in production.
- Related commits:
  - `def2e0e` feat: optional search filter on employees index API
  - `ce88542` feat(frontend): HR app shell with employees, forms, and insights

## API error envelope TDD

- Prompt given: assessment-readiness audit flagged that `create!`/`update!` and `find` were producing Rails' HTML 500/404 pages instead of structured JSON; the React `EmployeeForm` already expected `{ errors: [...] }` / `{ error: '...' }` from the API.
- Accepted/modified:
  - Added RED request specs in `spec/requests/employees_spec.rb` for `POST /api/v1/employees` and `PUT /api/v1/employees/:id` returning HTTP 422 with an `errors` array, and `GET /api/v1/employees/:id` returning HTTP 404 with an `error` string when the record is missing.
  - Added GREEN `rescue_from ActiveRecord::RecordInvalid` (422 + `record.errors.full_messages`) and `rescue_from ActiveRecord::RecordNotFound` (404 + `"<Model> not found"`) in `ApplicationController`.
- Related commits:
  - `eda78de` test: RED - add failing specs for 422 validation and 404 not-found JSON envelopes
  - `ccd72f3` feat: GREEN - return JSON 422/404 envelopes from API error handlers

## Email and department fields TDD

- Prompt given: assessment review noted that the brief explicitly invites "any other meaningful data that you believe should be captured" on Employee. Picked `email` (uniqueness + format) and `department` as the two fields HR most often expects.
- Accepted/modified:
  - Added RED model specs in `spec/models/employee_spec.rb` for missing email, malformed email, duplicate email (case-insensitive), and missing department.
  - Added GREEN migration `20260503210000_add_email_and_department_to_employees.rb` (adds columns and a unique index on `LOWER(email)`), Rails-level validations on `Employee`, and updated the FactoryBot factory with sensible defaults including a unique email sequence.
  - Permitted and surfaced `email` and `department` through `Api::V1::EmployeesController`; updated existing request specs to round-trip the new fields and to assert their values in API responses.
  - Added RED seeder spec asserting every seeded row has a valid email and department, and that all seeded emails are unique.
  - Added GREEN seeder logic generating `firstname.lastname.{unique_id}@example.com` (unique by autoincrement offset) and a department from a fixed list.
  - Updated React `Employees` table and `EmployeeForm` to show the new columns and capture/edit the values with email-format validation in the form.
- Related commits:
  - `dd747fc` test: RED - add failing specs for email and department validations on Employee
  - `06f260f` feat: GREEN - add email and department fields with validations and API plumbing
  - `2e487c8` test: RED - assert seeder populates unique email and department on every row
  - `01201af` feat: GREEN - seeder generates unique email and department on each employee
  - `928cb8e` feat(frontend): show email and department on employees table and form

## Insights expansion TDD

- Prompt given: assessment review noted that the brief invites "any other meaningful metrics you believe are helpful for the user persona". Picked two HR-meaningful additions: median salary per country (median is more robust than mean for compensation distributions) and a top-N highest-average-paying job titles list.
- Accepted/modified:
  - Added RED request spec asserting `median_salary` appears alongside min/max/avg in each `by_country` row.
  - Added GREEN computation in `Api::V1::InsightsController` that plucks `[country, salary]` once and computes an in-Ruby median per country group (SQLite has no native median function and 10k rows is comfortably within memory).
  - Added RED request spec asserting `top_paying_job_titles` returns up to 5 rows ordered by descending avg salary, with deterministic tiebreaker on `job_title`, and including `employee_count`.
  - Added GREEN method on the controller using `group(:job_title).average(:salary)` + `.count`, sorted by `[-avg, title]` and capped at `TOP_PAYING_JOB_TITLES_LIMIT = 5`.
  - Updated React `Insights` page to surface a new `Median salary` column on the by-country table and a new `Top paying job titles` card.
- Related commits:
  - `d33b388` test: RED - assert median_salary appears in insights by_country rows
  - `bcac7c1` feat: GREEN - compute median salary per country in insights endpoint
  - `82adf4c` test: RED - assert top_paying_job_titles returns top 5 by avg salary
  - `5e0a4a3` feat: GREEN - expose top_paying_job_titles in insights endpoint
  - `620e666` feat(frontend): show median salary column and top paying job titles section

## Currency field TDD

- Prompt given: HR review noted that salary is dimensionless without a currency, especially in a multi-country dataset where salary numbers across India, USA, Germany, etc. are not comparable.
- Accepted/modified:
  - Added RED model specs asserting presence and 3-letter uppercase ISO format for `currency`.
  - Added GREEN migration `20260503220000_add_currency_to_employees.rb`, model validation `format: { with: /\A[A-Z]{3}\z/ }`, and `currency` permitted by `Api::V1::EmployeesController`.
  - Updated FactoryBot factory and `EmployeeSeeder` (with a country->currency map: India->INR, USA->USD, Germany->EUR, UK->GBP, Canada->CAD, Australia->AUD).
  - Cascading test updates to provide `currency` for valid employees and assert it round-trips through the API.
  - React form gets a Currency `Select` of the six ISO codes; the Employees table renders `salary + currency` and adds a Currency column.
- Related commits:
  - `a5e408c` test: RED - add failing specs for currency presence and ISO 3-letter format
  - `dbf8103` feat: GREEN - add currency field with ISO format validation and API plumbing
  - `7ef7eca` feat(frontend): currency select on form, currency column on employees table, and salary input strictness

## Salary input strictness

- Prompt given: report that the salary field "accepts letters along with numbers". Investigation showed Rails' numericality validator already rejects strings like '100abc' on the model, but the React `InputNumber` allowed letters mid-typing without stripping them.
- Accepted/modified:
  - Frontend: added a `parser` to the salary `InputNumber` that strips any non-digit/non-decimal character on entry, plus a `type: 'number'` form rule.
  - Backend: added a characterization spec asserting `salary` rejects '100abc', 'abc123', '100.5.5', 'abc' so the validator's behavior is locked in.
- Related commits:
  - `7ef7eca` feat(frontend): currency select on form, currency column on employees table, and salary input strictness
  - `23be65b` test: lock in salary numericality rejecting non-numeric input

## Frontend smoke test + currency request specs

- Prompt given: "tackle 1 and 2" — i.e. add a Vitest smoke test for the Employees page and an end-to-end request spec for the currency validator.
- Accepted/modified:
  - Backend: added a focused `currency validation through the API` block in `spec/requests/employees_spec.rb` covering missing currency on create (422 + 'blank'), malformed currency on create (422 + '3-letter ISO'), and malformed currency on update (422 + record unchanged on reload). The validator was already wired through the controller; these specs make the contract explicit and protect against drift in `employee_params` or `Employee#validates :currency`.
  - Frontend: introduced Vitest + React Testing Library + jsdom as devDependencies, added `test` and `test:watch` npm scripts, extended `vite.config.js` with a `test` block (jsdom env, globals, `src/test/setup.js` for `@testing-library/jest-dom` matchers and AntD's `matchMedia` shim).
  - Frontend: added `src/pages/__tests__/Employees.test.jsx` — mocks `../../api/employees.js`, wraps `<Employees />` in `<MemoryRouter>` so router `<Link>`s render, asserts both rows render with `<amount> <currency>` formatting and that `listEmployees` is called with `{ page: 1, perPage: 10, search: '' }`. A second test asserts the AntD empty state when the API returns zero rows (using `getAllByText(/no data/i)` because AntD renders the placeholder once visible and once for screen readers).
- Related commits:
  - `a69365f` test: lock in API-level currency validator behavior
  - (this round) frontend: add Vitest setup + Employees page smoke test

## Insights grouping by currency

- Prompt given: "but in insights it still does not show the currency". The previous step had added per-row currency to employees but kept the insights grouping by country only, so the aggregated salary numbers were dimensionless.
- Accepted/modified:
  - Added RED specs asserting `currency` appears in every row of `by_country`, `by_job_title_country`, and `top_paying_job_titles`, plus a new test that an India bucket containing both INR and USD employees splits into two rows in `by_country`.
  - Added GREEN by changing `Employee.group(:country)` to `group(:country, :currency)`, `(:job_title, :country)` to `(:job_title, :country, :currency)`, `(:job_title)` to `(:job_title, :currency)`, and updating the median computation to key by `(country, currency)`.
  - Updated React `Insights` page to add a `Currency` column to all three tables and to render salary cells as `<amount> <currency>` via a shared `renderMoney` helper. `rowKey` extended on each table to include currency, since `(country)` or `(job_title, country)` alone is no longer unique.
  - `tradeoffs.md` updated to describe the explicit grouping (no more cross-currency mixing) and to record the remaining gap (no FX normalization).
- Related commits:
  - `7b999a7` test: RED - assert insights group salaries by currency and surface it on every row
  - `dff4d5d` feat: GREEN - group insights aggregations by currency on every endpoint
