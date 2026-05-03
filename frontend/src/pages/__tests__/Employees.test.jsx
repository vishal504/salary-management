import { describe, it, expect, vi, beforeEach } from 'vitest'
import { render, screen, waitFor } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'

vi.mock('../../api/employees.js', () => ({
  listEmployees: vi.fn(),
  deleteEmployee: vi.fn(),
}))

import Employees from '../Employees.jsx'
import { listEmployees } from '../../api/employees.js'

const renderEmployees = () =>
  render(
    <MemoryRouter>
      <Employees />
    </MemoryRouter>,
  )

describe('Employees page', () => {
  beforeEach(() => {
    vi.clearAllMocks()
  })

  it('renders rows returned by the API with currency-formatted salaries', async () => {
    listEmployees.mockResolvedValueOnce({
      employees: [
        {
          id: 1,
          full_name: 'Vishal Gupta',
          email: 'vishal@example.com',
          job_title: 'Engineer',
          department: 'Engineering',
          country: 'India',
          salary: 100000,
          currency: 'INR',
        },
        {
          id: 2,
          full_name: 'Asha Sharma',
          email: 'asha@example.com',
          job_title: 'Manager',
          department: 'Operations',
          country: 'USA',
          salary: 200000,
          currency: 'USD',
        },
      ],
      meta: { page: 1, per_page: 10, total_count: 2, total_pages: 1 },
    })

    renderEmployees()

    expect(await screen.findByText('Vishal Gupta')).toBeInTheDocument()
    expect(screen.getByText('Asha Sharma')).toBeInTheDocument()

    expect(screen.getByText('100,000 INR')).toBeInTheDocument()
    expect(screen.getByText('200,000 USD')).toBeInTheDocument()

    expect(listEmployees).toHaveBeenCalledTimes(1)
    expect(listEmployees).toHaveBeenCalledWith(
      expect.objectContaining({ page: 1, perPage: 10, search: '' }),
    )
  })

  it('renders an empty state when the API returns no employees', async () => {
    listEmployees.mockResolvedValueOnce({
      employees: [],
      meta: { page: 1, per_page: 10, total_count: 0, total_pages: 0 },
    })

    renderEmployees()

    await waitFor(() => expect(listEmployees).toHaveBeenCalled())

    expect(screen.queryByText('Vishal Gupta')).not.toBeInTheDocument()
    expect(screen.getAllByText(/no data/i).length).toBeGreaterThan(0)
  })
})
