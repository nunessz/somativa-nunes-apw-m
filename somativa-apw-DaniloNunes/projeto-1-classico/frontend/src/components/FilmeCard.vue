<script setup>
defineProps({
  filme: { type: Object, required: true },
  ocupado: { type: Boolean, default: false },
  // No modo compacto (tela de favoritos) a sinopse fica escondida.
  compacto: { type: Boolean, default: false },
})

defineEmits(['alternar-favorito'])
</script>

<template>
  <article class="card" :class="{ favorito: filme.favorito_id }">
    <div class="poster">
      <img v-if="filme.imagem" :src="filme.imagem" :alt="`Pôster de ${filme.titulo}`" loading="lazy" />
      <div v-else class="poster-vazio">{{ filme.titulo.charAt(0) }}</div>
      <span v-if="filme.favorito_id" class="selo">★ Favorito</span>
    </div>

    <div class="corpo">
      <h3 class="titulo">{{ filme.titulo }}</h3>
      <p class="meta">
        <span class="genero">{{ filme.genero }}</span>
        <span>{{ filme.ano_lancamento }}</span>
      </p>
      <p v-if="!compacto" class="sinopse">{{ filme.sinopse }}</p>

      <button
        type="button"
        class="btn btn-bloco"
        :class="filme.favorito_id ? 'btn-remover' : 'btn-primario'"
        :disabled="ocupado"
        :aria-pressed="Boolean(filme.favorito_id)"
        @click="$emit('alternar-favorito', filme)"
      >
        {{ filme.favorito_id ? '★ Remover dos favoritos' : '☆ Adicionar aos favoritos' }}
      </button>
    </div>
  </article>
</template>

<style scoped>
.card {
  display: flex;
  flex-direction: column;
  background: var(--cor-superficie);
  border: 2px solid transparent;
  border-radius: var(--raio);
  overflow: hidden;
  box-shadow: var(--sombra);
  transition: transform 0.15s, box-shadow 0.15s;
}
.card:hover {
  transform: translateY(-3px);
  box-shadow: 0 8px 20px rgba(31, 36, 48, 0.14);
}
.card.favorito {
  border-color: var(--cor-favorito);
}

.poster {
  position: relative;
  aspect-ratio: 2 / 3;
  background: #dfe2f0;
}
.poster img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}
.poster-vazio {
  height: 100%;
  display: grid;
  place-items: center;
  font-size: 4rem;
  font-weight: 800;
  color: var(--cor-primaria);
}
.selo {
  position: absolute;
  top: 0.6rem;
  left: 0.6rem;
  padding: 0.2rem 0.6rem;
  border-radius: 999px;
  background: var(--cor-favorito);
  color: #3b2700;
  font-size: 0.78rem;
  font-weight: 700;
}

.corpo {
  display: flex;
  flex-direction: column;
  gap: 0.35rem;
  padding: 0.9rem;
  flex: 1;
}
.titulo {
  font-size: 1.05rem;
  margin: 0;
}
.meta {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  margin: 0;
  color: var(--cor-texto-suave);
  font-size: 0.85rem;
}
.genero {
  background: #eef0ff;
  color: var(--cor-primaria);
  padding: 0.1rem 0.55rem;
  border-radius: 999px;
  font-weight: 600;
}
.sinopse {
  margin: 0.25rem 0 0.6rem;
  font-size: 0.9rem;
  color: var(--cor-texto-suave);
  display: -webkit-box;
  -webkit-line-clamp: 4;
  line-clamp: 4;
  -webkit-box-orient: vertical;
  overflow: hidden;
  flex: 1;
}
.btn {
  margin-top: auto;
  padding: 0.55rem 0.8rem;
  font-size: 0.9rem;
}
.btn-remover {
  background: #fff7e6;
  color: #92400e;
  border-color: var(--cor-favorito);
}
.btn-remover:hover:not(:disabled) {
  background: #ffefcc;
}
</style>
