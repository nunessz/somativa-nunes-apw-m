# MangeFlix — Frontend (Projeto 1 · Clássico)

Interface em **Vue 3 (Vite)** com **Vue Router** e **Axios**. Layout claro com menu no topo.

## Como rodar

Antes, deixe o backend rodando (veja o README do backend).

```bat
npm install
npm run dev
```

Abra `http://localhost:5173`. Se a API não estiver em `http://127.0.0.1:8000/api`, copie
`.env.example` para `.env` e ajuste `VITE_API_URL`.

Build de produção: `npm run build` (arquivos em `dist/`).

## Estrutura

```
src/
  main.js              inicialização do app
  App.vue              mostra a Navbar nas páginas internas
  style.css            cores, botões, formulários (padrão visual)
  router/index.js      rotas + proteção de rotas (login obrigatório)
  stores/auth.js       sessão (token e usuário) guardada no localStorage
  services/            api.js (Axios + token), filmesService.js, erros.js
  components/          Navbar.vue, FilmeCard.vue
  views/               LoginView, CadastroView, FilmesView, FavoritosView
```

## Telas

- **Login** e **Cadastro**: validação dos campos, mensagens de erro/sucesso.
- **Catálogo**: cards com pôster, título, gênero, ano, sinopse e botão de favoritar.
  Favoritos ficam com **borda dourada, selo “★ Favorito” e botão diferente**.
- **Meus favoritos**: lista do usuário, botão remover e mensagem quando está vazia.
- **Navbar**: Catálogo · Meus favoritos · Sair.
