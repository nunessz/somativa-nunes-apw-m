# Deploy — Neon + Railway

## No ar
| | Endereço |
|---|---|
| Site (Vue) | https://frontend-production-fdb3f794.up.railway.app |
| API (Django) | https://backend-production-109eb12f.up.railway.app/api/ |
| Admin | https://backend-production-109eb12f.up.railway.app/admin/ |

Projeto `mangeflix` na Railway, serviços `backend` e `frontend`, banco no Neon.
Deploy automático: o serviço `backend` acompanha a branch `main` de `nunessz/mangeflix-backend` e o `frontend` a `main` de `nunessz/mangeflix-frontend`. Cada push nessas branches publica de novo. Também é possível publicar pela CLI: `railway up --service backend --path-as-root --ci .` dentro de cada pasta.

O código já está preparado (`Procfile`, `railway.json`, WhiteNoise, `DATABASE_URL`). Falta o que depende das suas contas.

## 1. Neon
1. Crie um projeto em https://neon.tech (login com GitHub, **Just Postgres for now**).
2. Em **Connect**, copie a connection string completa.

## 2. Railway — backend
1. **New Project → Deploy from GitHub repo** e escolha este repositório.
2. **Settings → Root Directory:** `/somativa-apw-DaniloNunes/projeto-1-classico/backend`
3. **Variables:**

| Variável | Valor |
|---|---|
| `DATABASE_URL` | connection string do Neon |
| `DJANGO_SECRET_KEY` | o valor do `backend/.env` local |
| `DJANGO_DEBUG` | `False` |
| `CORS_ALLOWED_ORIGINS` | `https://<dominio-do-frontend>` (sem barra no fim) |
| `JWT_ACCESS_MINUTES` / `JWT_REFRESH_DAYS` | `1440` / `7` |

4. **Settings → Networking → Generate Domain.**
5. O `railway.json` define o start: `migrate`, estáticos, filmes e Gunicorn. Se **Config-as-code** não for lido, aponte-o para `/somativa-apw-DaniloNunes/projeto-1-classico/backend/railway.json`.

## 3. Railway — frontend
1. **+ Create → GitHub repo**, mesmo repositório.
2. **Root Directory:** `/somativa-apw-DaniloNunes/projeto-1-classico/frontend`
3. **Variables:** `VITE_API_URL` = `https://<dominio-do-backend>/api`
4. **Generate Domain**, e coloque esse domínio em `CORS_ALLOWED_ORIGINS` do backend.

`VITE_API_URL` é gravada no build: se mudar, faça redeploy.

## 4. Superusuário (opcional)
Nas variáveis do backend defina `DJANGO_SUPERUSER_USERNAME`, `DJANGO_SUPERUSER_EMAIL` e `DJANGO_SUPERUSER_PASSWORD`; em um deploy, use o pre-deploy `python manage.py migrate && python manage.py createsuperuser --noinput` e depois volte ao original.

## 5. App Android
```bat
flutter build apk --release --dart-define=API_URL=https://<dominio-do-backend>/api
```

## CI/CD
O GitHub Actions (`.github/workflows/ci.yml`) testa backend, frontend e mobile. Na Railway, ligue **Settings → Wait for CI** nos dois serviços: cada push na `main` só vai ao ar se os testes passarem.

## Conferir no Neon (SQL Editor)
```sql
SELECT titulo, duracao, nota FROM api_filme;
SELECT * FROM api_favorito;
```
Os dados do SQLite local não são transferidos; os 19 filmes são criados no start.
