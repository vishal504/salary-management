import { apiClient } from './client.js'

export async function listEmployees({ page = 1, perPage = 10, search } = {}) {
  const params = { page, per_page: perPage }
  if (search?.trim()) params.search = search.trim()
  const { data } = await apiClient.get('/api/v1/employees', { params })
  return data
}

export async function getEmployee(id) {
  const { data } = await apiClient.get(`/api/v1/employees/${id}`)
  return data
}

export async function createEmployee(employee) {
  const { data } = await apiClient.post('/api/v1/employees', { employee })
  return data
}

export async function updateEmployee(id, employee) {
  const { data } = await apiClient.put(`/api/v1/employees/${id}`, { employee })
  return data
}

export async function deleteEmployee(id) {
  await apiClient.delete(`/api/v1/employees/${id}`)
}

export async function getInsights() {
  const { data } = await apiClient.get('/api/v1/insights')
  return data
}
