<script setup>
import { onMounted, ref } from 'vue'
import FilmeCard from '../components/FilmeCard.vue'
import { listarFavoritos, removerFavorito } from '../services/filmesService'
import { mensagemDeErro } from '../services/erros'

const favoritos = ref([])
const carregando = ref(true)
const erro = ref('')
const aviso = ref('')
const ocupados = ref(new Set())

async function carregar() {
  carregando.value = true
  erro.value = ''
  try {
    favoritos.value = await listarFavoritos()
  } catch (e) {
    erro.value = mensagemDeErro(e, 'Não foi possível carregar seus favoritos.')
  } finally {
    carregando.value = false
  }
}

// O card trabalha com "filme", então passamos o filme de cada favorito.
async function remover(filme) {
  if (ocupados.value.has(filme.id)) return
  ocupados.value.add(filme.id)
  try {
    await removerFavorito(filme.favorito_id)
    favoritos.value = favoritos.value.filter((item) => item.id !== filme.favorito_id)
    aviso.value = `"${filme.titulo}" foi removido dos favoritos.`
  } catch (e) {
    erro.value = mensagemDeErro(e)
  } finally {
    ocupados.value.delete(filme.id)
  }
}

onMounted(carregar)
</script>

<template>
  <main class="container">
    <h1 class="titulo-pagina">Meus favoritos</h1>
    <p class="subtitulo-pagina">Sua lista pessoal fica salva mesmo depois de sair.</p>

    <p v-if="aviso" class="alerta alerta-sucesso" role="status">{{ aviso }}</p>
    <p v-if="carregando">Carregando…</p>
    <p v-else-if="erro" class="alerta alerta-erro" role="alert">{{ erro }}</p>

    <div v-else-if="favoritos.length === 0" class="estado-vazio">
      <strong>Você ainda não tem filmes favoritos.</strong>
      Vá até o <RouterLink to="/filmes">catálogo</RouterLink> e adicione alguns!
    </div>

    <div v-else class="grade">
      <FilmeCard
        v-for="item in favoritos"
        :key="item.id"
        :filme="item.filme"
        :ocupado="ocupados.has(item.filme.id)"
        compacto
        @alternar-favorito="remover"
      />
    </div>
  </main>
</template>

<style scoped>
.grade {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(210px, 1fr));
  gap: 1.25rem;
}
@media (max-width: 480px) {
  .grade {
    grid-template-columns: repeat(2, 1fr);
    gap: 0.75rem;
  }
}
</style>
