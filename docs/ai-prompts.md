## Salary validation TDD

- Prompt given: "continue" after completing salary presence; proceed with strict RED -> GREEN workflow.
- Accepted/modified:
  - Added RED spec for non-positive salary in `spec/models/employee_spec.rb`.
  - Added GREEN validation `numericality: { greater_than: 0 }` for `salary` in `app/models/employee.rb`.
- Related commits:
  - `8c6d97f` test: RED - add failing non-positive salary spec
  - `a65035a` feat: GREEN - enforce salary greater than zero
