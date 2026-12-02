import axios from 'axios'

export const TOKEN_KEY = 'mangeflix_token'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL || 'http://127.0.0.1:8000/api',
  timeout: 15000,
})

// Quem usa o api.js define o que fazer quando o servidor disser "sessão inválida" (401).
let aoExpirarSessao = () => {}
export function definirAoExpirarSessao(funcao) {
  aoExpirarSessao = funcao
}

api.interceptors.request.use((config) => {
  const token = localStorage.getItem(TOKEN_KEY)
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

api.interceptors.response.use(
  (resposta) => resposta,
  (erro) => {
    const url = erro.config?.url || ''
    if (erro.response?.status === 401 && !url.includes('/login/')) aoExpirarSessao()
    return Promise.reject(erro)
  },
)

export default api
