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
