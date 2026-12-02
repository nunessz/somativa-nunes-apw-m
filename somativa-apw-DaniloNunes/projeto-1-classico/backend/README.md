# MangeFlix — Backend (Projeto 1 · Clássico)

API REST em **Django + Django REST Framework** com autenticação **JWT** (Simple JWT).

## Estrutura

```
config/            configurações do projeto (settings, urls, wsgi)
api/
  models.py        Filme e Favorito (usuário = auth.User nativo do Django)
  serializers.py   validações e formato dos dados
  views.py         endpoints da API
  urls.py          rotas
  admin.py         cadastro de filmes pelo Django Admin
  posters.py       gerador dos pôsteres de exemplo
  management/commands/seed_filmes.py   cadastra 12 filmes de exemplo
```

## Como rodar (Windows / PowerShell ou CMD)

```bat
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt

copy .env.example .env
python manage.py migrate
python manage.py seed_filmes
python manage.py importar_filmes
python manage.py createsuperuser
python manage.py runserver
```

API em `http://127.0.0.1:8000/api/` · Admin em `http://127.0.0.1:8000/admin/`.

> No Linux/macOS: `source .venv/bin/activate` e `cp .env.example .env`.

## Variáveis de ambiente (`.env`)

| Variável | Para que serve |
|---|---|
| `DJANGO_SECRET_KEY` | chave secreta (obrigatória, nunca vai para o GitHub) |
| `DJANGO_DEBUG` | `True` só em desenvolvimento |
| `DATABASE_URL` | PostgreSQL (Neon); sem ela usa SQLite |
| `DJANGO_ALLOWED_HOSTS` | hosts permitidos, separados por vírgula |
| `CORS_ALLOWED_ORIGINS` | endereços do frontend autorizados |
| `JWT_ACCESS_MINUTES` / `JWT_REFRESH_DAYS` | validade dos tokens |

## Endpoints

| Método | Rota | Autenticação | O que faz |
|---|---|---|---|
| POST | `/api/cadastro/` | não | cria usuário (`nome`, `email`, `senha`, `confirmar_senha`) |
| POST | `/api/usuarios/cadastro/` | não | igual, aceitando também `usuario` (app mobile) |
| POST | `/api/token/` | não | `username` + `password` → token JWT (app mobile) |
| POST | `/api/login/` | não | `identificador` (e-mail ou usuário) + `senha` → token JWT |
| GET | `/api/filmes/` | sim | lista os filmes (com `favorito_id` do usuário logado) |
| GET | `/api/filmes/{id}/` | sim | detalhes de um filme |
| GET | `/api/favoritos/` | sim | favoritos do usuário logado |
| POST | `/api/favoritos/` | sim | `{"filme_id": 1}` adiciona (sem duplicar) |
| DELETE | `/api/favoritos/{id}/` | sim | remove um favorito **do próprio usuário** |

Cabeçalho das rotas protegidas: `Authorization: Bearer <access>`.

## Regras de negócio garantidas no servidor

- O usuário dono do favorito vem **do token**, nunca do corpo da requisição.
- Duplicados bloqueados por validação **e** por `UniqueConstraint(usuario, filme)` no banco.
- Cada usuário só enxerga/remove os próprios favoritos (consulta filtrada por `request.user`).
- Senhas são guardadas com hash pelo `auth.User` do Django e validadas pelos validators padrão.
