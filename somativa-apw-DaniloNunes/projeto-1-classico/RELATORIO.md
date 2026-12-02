# Relatório — MangeFlix (APM)

Aplicativo Flutter integrado a uma API Django REST Framework, com JWT e SQLite.

## 1. Ambiente virtual Python
```bat
cd backend
python -m venv .venv
.venv\Scripts\activate
```
Se o PowerShell bloquear: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`.

## 2. Instalação do Django e do DRF
```bat
pip install -r requirements.txt
copy .env.example .env
```
Gere a `DJANGO_SECRET_KEY`:
```bat
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

## 3. Banco de dados
Sem `DATABASE_URL`, o projeto usa SQLite (`db.sqlite3`). Com ela, usa o PostgreSQL do Neon.
```bat
python manage.py migrate
python manage.py seed_filmes
python manage.py importar_filmes
```
`importar_filmes` grava os 7 filmes do JSON de referência (cópia em `api/dados/filmes.json`). O JSON não traz gênero e sinopse, que foram completados no comando. `seed_filmes` grava 12 filmes de exemplo; as notas deles são ilustrativas (escala 0–5).

## 4. Modelos, serializers, views e rotas
| Arquivo | Conteúdo |
|---|---|
| `api/models.py` | `Filme` (título, sinopse, gênero, ano, duração, nota, imagem) e `Favorito` |
| `api/serializers.py` | validação do cadastro, login/token e formato dos filmes |
| `api/views.py` | cadastro, token, login, filmes e favoritos |
| `api/urls.py` | rotas |

| Método | Rota | Função |
|---|---|---|
| POST | `/api/usuarios/cadastro/` | cadastra usuário |
| POST | `/api/token/` | autentica e devolve o JWT |
| GET | `/api/filmes/` | lista os filmes (exige token) |

## 5. Autenticação
Simple JWT sobre o `auth.User` do Django, que guarda a senha com hash. O token vai no cabeçalho `Authorization: Bearer <access>`.

## 6. Execução e testes da API
```bat
python manage.py runserver
python manage.py test
```
Exemplo de cadastro:
```json
{"usuario": "ana", "nome": "Ana", "email": "ana@teste.com", "senha": "Filmes#2026", "confirmar_senha": "Filmes#2026"}
```
Login: `{"username": "ana", "password": "Filmes#2026"}`

| Teste executado | Resultado |
|---|---|
| `python manage.py test` | 16 testes, OK |
| `npm run test:e2e` (web) | 4 testes, OK |
| `flutter analyze` | nenhum problema |
| `flutter test` | 5 testes, OK |
| API em modo produção (`DEBUG=False`) | cadastro, token, filmes, pôster e estáticos OK |
| `ApiService` do Flutter com a API real | 19 filmes recebidos |

Log do teste de widgets:
```
00:02 +1: mostra erro de credenciais inválidas
00:03 +2: mostra erro de comunicação
[API] falha de comunicação: ClientException: offline
00:03 +3: valida campos vazios sem chamar a API
00:03 +4: cadastro envia POST e volta ao login
00:04 +5: All tests passed!
```

## 7. Integração do Flutter com o backend
```bat
cd mobile
flutter pub get
flutter run
```
| Arquivo | Responsabilidade |
|---|---|
| `lib/services/api_service.dart` | requisições GET/POST, token e mensagens de erro |
| `lib/models/filme.dart` | modelo do filme |
| `lib/screens/login_screen.dart`, `cadastro_screen.dart` | autenticação e cadastro |
| `lib/screens/movies_screen.dart` | `MoviesScreen` (StatefulWidget), busca os filmes ao abrir |
| `lib/widgets/`, `lib/tema.dart` | componentes e cores |

Endereço da API: no emulador Android o computador é `10.0.2.2`. Celular físico ou produção:
`flutter run --dart-define=API_URL=http://<ip-do-pc>:8000/api` (inclua o IP em `DJANGO_ALLOWED_HOSTS` e use `runserver 0.0.0.0:8000`).

O token fica só na memória: ao reiniciar o app, o usuário entra de novo e os filmes são buscados outra vez na API.

## 8. Problemas resolvidos
- **Ambiente virtual inválido:** o `venv` copiado de outro computador apontava para um Python inexistente; foi criado o `.venv`.
- **Pôsteres sem HTTPS no deploy:** resolvido com `SECURE_PROXY_SSL_HEADER`.
- **Imagens com `DEBUG=False`:** o Django não as servia; a rota `media/` passou a funcionar em produção.
- **Flutter fora do PATH:** usado o SDK de `Downloads\flutter_windows_3.44.8-stable\flutter\bin`.
