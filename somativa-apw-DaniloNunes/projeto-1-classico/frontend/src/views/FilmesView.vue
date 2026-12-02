<script setup>
import { onMounted, ref } from 'vue'
import FilmeCard from '../components/FilmeCard.vue'
import { favoritarFilme, listarFilmes, removerFavorito } from '../services/filmesService'
import { mensagemDeErro } from '../services/erros'

const filmes = ref([])
const carregando = ref(true)
const erro = ref('')
const aviso = ref({ tipo: '', texto: '' })
const ocupados = ref(new Set())
let temporizador = null

function mostrarAviso(tipo, texto) {
  aviso.value = { tipo, texto }
  clearTimeout(temporizador)
  temporizador = setTimeout(() => (aviso.value = { tipo: '', texto: '' }), 3000)
}

async function carregar() {
  carregando.value = true
  erro.value = ''
  try {
    filmes.value = await listarFilmes()
  } catch (e) {
    erro.value = mensagemDeErro(e, 'Não foi possível carregar o catálogo.')
  } finally {
    carregando.value = false
  }
}

async function alternarFavorito(filme) {
  if (ocupados.value.has(filme.id)) return
  ocupados.value.add(filme.id)
  try {
    if (filme.favorito_id) {
      await removerFavorito(filme.favorito_id)
      filme.favorito_id = null
      mostrarAviso('sucesso', `"${filme.titulo}" foi removido dos favoritos.`)
    } else {
      const favorito = await favoritarFilme(filme.id)
      filme.favorito_id = favorito.id
      mostrarAviso('sucesso', `"${filme.titulo}" foi adicionado aos favoritos!`)
    }
  } catch (e) {
    mostrarAviso('erro', mensagemDeErro(e))
  } finally {
    ocupados.value.delete(filme.id)
  }
}

onMounted(carregar)
</script>

<template>
  <main class="container">
    <h1 class="titulo-pagina">Catálogo de filmes</h1>
    <p class="subtitulo-pagina">Escolha seus filmes preferidos e adicione-os à sua lista.</p>

    <p v-if="aviso.texto" class="alerta" :class="aviso.tipo === 'erro' ? 'alerta-erro' : 'alerta-sucesso'" role="status">
      {{ aviso.texto }}
    </p>

    <p v-if="carregando">Carregando filmes…</p>

    <div v-else-if="erro" class="alerta alerta-erro" role="alert">
      {{ erro }}
      <button class="btn btn-contorno tentar" type="button" @click="carregar">Tentar de novo</button>
    </div>

    <div v-else-if="filmes.length === 0" class="estado-vazio">
      <strong>Nenhum filme cadastrado.</strong>
      Rode <code>python manage.py seed_filmes</code> no backend.
    </div>

    <div v-else class="grade">
      <FilmeCard
        v-for="filme in filmes"
        :key="filme.id"
        :filme="filme"
        :ocupado="ocupados.has(filme.id)"
        @alternar-favorito="alternarFavorito"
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
.tentar {
  margin-left: 0.75rem;
  padding: 0.3rem 0.8rem;
}
@media (max-width: 480px) {
  .grade {
    grid-template-columns: repeat(2, 1fr);
    gap: 0.75rem;
  }
}
</style>
