import axios from 'axios'

/** Empty baseURL uses Vite dev proxy (`/api` → Rails). Set VITE_API_BASE_URL for production builds. */
export const apiClient = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL ?? '',
  headers: { Accept: 'application/json', 'Content-Type': 'application/json' },
})
