import { defineConfig } from '@playwright/test'

// Pasta do backend e Python usados nos testes (o CI sobrescreve quando necessário).
const pastaBackend = process.env.BACKEND_DIR || '../backend'
const python = process.env.PYTHON || (process.platform === 'win32' ? '"./.venv/Scripts/python.exe"' : 'python')
const django = `${python} manage.py`

export default defineConfig({
  testDir: './e2e',
  timeout: 60000,
  retries: process.env.CI ? 1 : 0,
  use: {
    baseURL: 'http://localhost:5174',
    // Localmente usa o Chrome instalado; no CI, o Chromium do Playwright.
    channel: process.env.CI ? undefined : 'chrome',
    screenshot: 'only-on-failure',
  },
  webServer: [
    {
      command: `${django} migrate --noinput && ${django} seed_filmes && ${django} runserver 127.0.0.1:8001 --noreload`,
      cwd: pastaBackend,
      url: 'http://127.0.0.1:8001/admin/login/',
      timeout: 120000,
      env: {
        DATABASE_URL: 'sqlite:///e2e.sqlite3',
        DJANGO_SECRET_KEY: 'chave-usada-apenas-nos-testes-automatizados',
        DJANGO_DEBUG: 'True',
        CORS_ALLOWED_ORIGINS: 'http://localhost:5174',
      },
    },
    {
      command: 'npm run dev -- --port 5174 --strictPort',
      url: 'http://localhost:5174',
      env: { VITE_API_URL: 'http://127.0.0.1:8001/api' },
    },
  ],
})
