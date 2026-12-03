import { expect, test } from '@playwright/test'

const SENHA = 'Filmes#2026'

async function cadastrar(page, email) {
  await page.goto('/cadastro')
  await page.getByLabel('Nome').fill('Aluno Teste')
  await page.getByLabel('E-mail').fill(email)
  await page.getByLabel('Senha', { exact: true }).fill(SENHA)
  await page.getByLabel('Confirmar senha').fill(SENHA)
  await page.getByRole('button', { name: 'Cadastrar' }).click()
  await expect(page).toHaveURL(/\/login/)
}

async function entrar(page, email) {
  await page.getByLabel('Usuário ou e-mail').fill(email)
  await page.getByLabel('Senha').fill(SENHA)
  await page.getByRole('button', { name: 'Entrar' }).click()
  await expect(page.getByRole('heading', { name: 'Catálogo de filmes' })).toBeVisible()
}

test('cadastro, login, favoritos persistentes e logout', async ({ page }) => {
  const email = `aluno${Date.now()}@teste.com`
  await cadastrar(page, email)
  await entrar(page, email)

  const matrix = page.locator('article', { hasText: 'Matrix' })
  await expect(matrix).toBeVisible()
  expect(await page.locator('article').count()).toBeGreaterThanOrEqual(10)
  await matrix.getByRole('button', { name: 'Adicionar aos favoritos' }).click()
  await expect(matrix.getByText('★ Favorito', { exact: true })).toBeVisible()

  await page.getByRole('button', { name: 'Sair' }).click()
  await expect(page).toHaveURL(/\/login/)

  await entrar(page, email)
  await page.getByRole('link', { name: 'Meus favoritos' }).click()
  await page.locator('article', { hasText: 'Matrix' }).getByRole('button').click()
  await expect(page.getByText('Você ainda não tem filmes favoritos.')).toBeVisible()
})

test('mostra erro para credenciais inválidas', async ({ page }) => {
  await page.goto('/login')
  await page.getByLabel('Usuário ou e-mail').fill('ninguem@teste.com')
  await page.getByLabel('Senha').fill('errada')
  await page.getByRole('button', { name: 'Entrar' }).click()
  await expect(page.getByRole('alert')).toHaveText('Usuário ou senha inválidos.')
})

test('visitante é enviado ao login', async ({ page }) => {
  await page.goto('/favoritos')
  await expect(page).toHaveURL(/\/login/)
})

test('catálogo não estoura a largura no celular', async ({ page }) => {
  const email = `celular${Date.now()}@teste.com`
  await page.setViewportSize({ width: 375, height: 812 })
  await cadastrar(page, email)
  await entrar(page, email)
  const sobra = await page.evaluate(() => document.documentElement.scrollWidth - window.innerWidth)
  expect(sobra).toBeLessThanOrEqual(0)
})
