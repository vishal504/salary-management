# Performance considerations

## Seeding 10,000 employees

### Approach

- `EmployeeSeeder` builds rows in **batches** (default batch size: **2,000**) and uses **`ActiveRecord::insert_all`**, which **bypasses per-row validations/callbacks** and issues bulk inserts.
- Names are composed from **`db/first_names.txt`** and **`db/last_names.txt`** as required.

### Why it matters

The brief assumes engineers may run seeding **regularly**; slow seeds waste time in dev/CI and discourage realistic datasets.

### Measurement

- A fast feedback loop is enforced in tests: the seeder spec asserts **10,000 inserts complete in under 5 seconds** in the test environment (local timing will vary by machine, but the guardrail is useful).

### If this grew

- Larger datasets: consider `insert_all` with bigger batches (tuned), temporary disabling indexes (advanced), or SQL `COPY`/bulk load pipelines.
- Production: prefer **idempotent** strategies if seeding is not a full reset.

## API list + insights queries

### Indexes

- Added indexes to support common filters/aggregations:
  - **`country`**
  - **`(job_title, country)`** composite

### Pagination

- Index endpoint uses **offset/limit** pagination with metadata to keep payloads small.

### If traffic grew

- Replace offset pagination for very large pages with keyset pagination.
- Cache insights responses if they become expensive and stale data is acceptable.
