<script setup>
import { useRouter } from 'vue-router'
import { logout, sessao } from '../stores/auth'

const router = useRouter()

function sair() {
  logout()
  router.push({ name: 'login' })
}
</script>

<template>
  <header class="navbar">
    <div class="navbar-conteudo">
      <RouterLink to="/filmes" class="navbar-logo">MangeFlix</RouterLink>

      <nav class="navbar-links" aria-label="Navegação principal">
        <RouterLink to="/filmes">Catálogo</RouterLink>
        <RouterLink to="/favoritos">Meus favoritos</RouterLink>
      </nav>

      <div class="navbar-usuario">
        <span class="navbar-nome">Olá, {{ sessao.usuario?.nome }}</span>
        <button class="btn btn-contorno" type="button" @click="sair">Sair</button>
      </div>
    </div>
  </header>
</template>

<style scoped>
.navbar {
  position: sticky;
  top: 0;
  z-index: 10;
  background: var(--cor-superficie);
  border-bottom: 1px solid var(--cor-borda);
  box-shadow: var(--sombra);
}
.navbar-conteudo {
  width: min(1180px, 100% - 2rem);
  margin-inline: auto;
  display: flex;
  align-items: center;
  gap: 1.5rem;
  padding-block: 0.75rem;
  flex-wrap: wrap;
}
.navbar-logo {
  font-size: 1.4rem;
  font-weight: 800;
  color: var(--cor-primaria);
}
.navbar-logo:hover {
  text-decoration: none;
}
.navbar-links {
  display: flex;
  gap: 0.25rem;
  flex: 1;
}
.navbar-links a {
  padding: 0.45rem 0.85rem;
  border-radius: 8px;
  color: var(--cor-texto);
  font-weight: 600;
}
.navbar-links a:hover {
  background: var(--cor-fundo);
  text-decoration: none;
}
.navbar-links a.router-link-active {
  background: #eef0ff;
  color: var(--cor-primaria);
}
.navbar-usuario {
  display: flex;
  align-items: center;
  gap: 0.9rem;
}
.navbar-nome {
  color: var(--cor-texto-suave);
}

@media (max-width: 640px) {
  .navbar-conteudo {
    gap: 0.5rem 1rem;
  }
  .navbar-links {
    order: 3;
    flex-basis: 100%;
  }
  .navbar-usuario {
    margin-left: auto;
  }
  .navbar-nome {
    display: none;
  }
}
</style>
