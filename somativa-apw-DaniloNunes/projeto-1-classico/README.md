# MangeFlix — Projeto 1 · Clássico

Layout **claro**, menu **no topo**, cards em grade. É a versão mais simples dos três projetos:
cumpre todos os requisitos funcionais da atividade (cadastro, login, catálogo, favoritos, logout)
e inclui o aplicativo Flutter (atividade mobile).

```
backend/    Django + DRF (repositório próprio no GitHub)
frontend/   Vue 3 + Vite (repositório próprio no GitHub)
mobile/     aplicativo Flutter
```

> **Tutorial completo para testar e rodar tudo: [COMO-TESTAR.md](COMO-TESTAR.md)** · APK do app: aba **Releases** do GitHub.

## Subir tudo

1. Terminal 1 — siga `backend/README.md` (deixe rodando em `:8000`).
2. Terminal 2 — siga `frontend/README.md` (abre em `:5173`).
3. Terminal 3 — app: `cd mobile`, `flutter pub get`, `flutter run`.
4. Crie uma conta na tela de cadastro, entre e favorite filmes.

## Repositórios separados (pedido na rubrica)

Cada pasta é um repositório independente:

```bat
cd backend
git init -b main
git add .
git commit -m "feat: backend inicial"
git checkout -b dev
```

Repita dentro de `frontend/`. Depois crie dois repositórios vazios no GitHub e use
`git remote add origin <url>` + `git push -u origin main dev` em cada um.

## Testes e deploy

- Backend: `python manage.py test`
- Frontend (E2E): `npm run test:e2e` (precisa do `.venv` do backend)
- Mobile: `flutter test`
- CI: `.github/workflows/ci.yml` na raiz do repositório
- Deploy: [DEPLOY.md](DEPLOY.md) · Relatório mobile: [RELATORIO.md](RELATORIO.md)
