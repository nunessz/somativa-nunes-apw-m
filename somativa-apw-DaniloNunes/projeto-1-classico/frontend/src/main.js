import { createApp } from 'vue'
import App from './App.vue'
import router from './router'
import { definirAoExpirarSessao } from './services/api'
import { logout } from './stores/auth'
import './style.css'

definirAoExpirarSessao(() => {
  logout()
  router.push({ name: 'login', query: { sessao: 'expirada' } })
})

createApp(App).use(router).mount('#app')
