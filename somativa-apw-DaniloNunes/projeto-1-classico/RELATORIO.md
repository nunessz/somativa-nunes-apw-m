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
| POST | `/api/favoritos/` | adiciona aos favoritos (`{"filme_id": 1}`) |
| DELETE | `/api/favoritos/{id}/` | remove dos favoritos |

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
| `python manage.py test` | 17 testes, OK |
| `npm run test:e2e` (web) | 4 testes, OK |
| `flutter analyze` | nenhum problema |
| `flutter test` | 6 testes, OK |
| API em modo produção (`DEBUG=False`) | cadastro, token, filmes, pôster e estáticos OK |
| `ApiService` do Flutter com a API real | 19 filmes recebidos |

Log do teste de widgets:
```
00:01 +1: detalhes mostram a sinopse e favoritam o filme
00:02 +2: mostra erro de credenciais inválidas
00:02 +3: mostra erro de comunicação
[API] falha de comunicação: ClientException: offline
00:02 +4: valida campos vazios sem chamar a API
00:02 +5: cadastro envia POST e volta ao login
00:02 +6: All tests passed!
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
| `lib/screens/movies_screen.dart` | `MoviesScreen` (StatefulWidget), busca os filmes ao abrir; filtro Todos/Favoritos |
| `lib/screens/filme_detalhe_screen.dart` | detalhes (sinopse, gênero, duração, ano, nota) e botão de adicionar/remover dos favoritos |
| `lib/widgets/poster.dart` | pôster com animação Hero entre a lista e os detalhes |
| `lib/widgets/`, `lib/tema.dart` | componentes e cores |

Endereço da API: no emulador Android o computador é `10.0.2.2`. Celular físico ou produção:
`flutter run --dart-define=API_URL=http://<ip-do-pc>:8000/api` (inclua o IP em `DJANGO_ALLOWED_HOSTS` e use `runserver 0.0.0.0:8000`).

Fluidez: os cards entram em sequência, encolhem levemente ao toque e o pôster "voa" da lista para a tela de detalhes (Hero). Enquanto a API responde aparecem cards de carregamento pulsando. A troca de telas usa fade com leve deslize.

Ao tocar em um filme abre a tela de detalhes. O botão **Adicionar aos favoritos** chama `POST /api/favoritos/`; tocando de novo (**Remover dos favoritos**) chama `DELETE /api/favoritos/{id}/`. A lista é atualizada na hora e os favoritos são os mesmos do site, pois ficam no mesmo banco.

O token fica só na memória: ao reiniciar o app, o usuário entra de novo e os filmes são buscados outra vez na API.

## 8. Problemas resolvidos
- **Ambiente virtual inválido:** o `venv` copiado de outro computador apontava para um Python inexistente; foi criado o `.venv`.
- **Pôsteres sem HTTPS no deploy:** resolvido com `SECURE_PROXY_SSL_HEADER`.
- **Imagens com `DEBUG=False`:** o Django não as servia; a rota `media/` passou a funcionar em produção.
- **Flutter fora do PATH:** usado o SDK de `Downloads\flutter_windows_3.44.8-stable\flutter\bin`.
- **Migrações não rodavam na Railway:** o `preDeployCommand` não era executado; o `migrate` passou para o comando de início.
- **Pôsteres somem a cada deploy:** o disco da Railway é temporário; o `seed_filmes` recria o pôster que estiver faltando.

## 9. Teste do app no emulador Android
APK de produção (aponta para a API publicada): `mobile/build/app/outputs/flutter-apk/app-release.apk`.
```bat
flutter build apk --release --dart-define=API_URL=https://backend-production-109eb12f.up.railway.app/api
```
Emulador `Medium_Phone_API_36` (Android 16). Log do app durante o teste:
```
[API] POST /api/token/ -> 200
[API] GET /api/filmes/ -> 200
```
| Passo | Resultado |
|---|---|
| Abrir o app | tela de login |
| Entrar com campos vazios | mensagens de validação nos campos |
| Cadastrar novo usuário | "Conta criada com sucesso! Entre com seus dados." |
| Entrar com senha errada | "Usuário ou senha inválidos." |
| Entrar com os dados certos | indicador de carregamento e lista de filmes |
| Fechar e abrir o app de novo | novo login, filmes buscados outra vez na API |

| Login | Validação | Cadastro | Cadastro OK |
|---|---|---|---|
| ![](docs/prints/app_login.png) | ![](docs/prints/app_validacao.png) | ![](docs/prints/app_cadastro.png) | ![](docs/prints/app_cadastro_ok.png) |

| Erro de login | Carregando | Filmes | Após reiniciar |
|---|---|---|---|
| ![](docs/prints/app_login_erro.png) | ![](docs/prints/app_carregando.png) | ![](docs/prints/app_catalogo.png) | ![](docs/prints/app_reiniciado.png) |

## 10. Deploy
| Parte | Endereço |
|---|---|
| Site (Vue) | https://frontend-production-fdb3f794.up.railway.app |
| API | https://backend-production-109eb12f.up.railway.app/api/ |
| Admin do Django | https://backend-production-109eb12f.up.railway.app/admin/ |

Banco PostgreSQL no Neon (`DATABASE_URL` nas variáveis da Railway). O superusuário é criado ao iniciar o servidor pelo comando `garantir_superusuario`, a partir de `DJANGO_SUPERUSER_USERNAME` e `DJANGO_SUPERUSER_PASSWORD`. A senha fica só nas variáveis da Railway. Detalhes em `DEPLOY.md`.

## 11. Site web (Somativa APW)
| Login | Erro de login |
|---|---|
| ![](docs/prints/web_login.png) | ![](docs/prints/web_login_erro.png) |

| Validação do cadastro | Cadastro OK |
|---|---|
| ![](docs/prints/web_cadastro_validacao.png) | ![](docs/prints/web_cadastro_ok.png) |

| Catálogo | Favoritando |
|---|---|
| ![](docs/prints/web_catalogo.png) | ![](docs/prints/web_catalogo_favoritado.png) |

| Meus favoritos | Favoritos vazio |
|---|---|
| ![](docs/prints/web_favoritos.png) | ![](docs/prints/web_favoritos_vazio.png) |

Versão para celular (390 px):

| Celular |
|---|
| ![](docs/prints/web_celular.png) |
