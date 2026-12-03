# Como testar o MangeFlix

Tutorial para ver tudo funcionando, em qualquer computador.

- **Parte 1:** ver o projeto no ar, sem instalar nada.
- **Parte 2:** rodar tudo no seu PC.
- **Parte 3:** rodar os testes automáticos.

---

## Parte 1 — Já está no ar (não precisa instalar nada)

| O quê | Endereço |
|---|---|
| Site (Vue) | https://frontend-production-fdb3f794.up.railway.app |
| API (Django) | https://backend-production-109eb12f.up.railway.app/api/ |
| Painel admin | https://backend-production-109eb12f.up.railway.app/admin/ |

### Testar o site
1. Abra o site e clique em **Cadastre-se**.
2. Crie uma conta (nome, e-mail, senha com 8+ caracteres).
3. Entre com o e-mail e a senha.
4. No catálogo, clique em **Adicionar aos favoritos** em alguns filmes.
5. Abra **Meus favoritos**: os filmes estão lá.
6. Clique em **Sair** e entre de novo: os favoritos continuam salvos.
7. Teste também pelo celular: o layout se adapta.

### Painel admin
Entre em `/admin/` com o usuário **Danilo** e a senha combinada. Lá dá para ver usuários, filmes e favoritos.

### Testar o app no celular Android
1. Pegue o arquivo `app-release.apk`. Ele está na página **Releases** do repositório `somativa-nunes-apw-m` no GitHub, ou gere um novo (Parte 2.3).
2. Passe o arquivo para o celular e abra-o (permita "instalar apps desconhecidos").
3. Crie uma conta no app ou entre com a conta criada no site: é o mesmo banco.
4. Toque em um filme: abre a tela de detalhes com a sinopse.
5. Toque em **Adicionar aos favoritos**. Depois use o filtro **Favoritos** na lista.

> Se o site ou a API demorarem na primeira vez, espere uns segundos e recarregue: o servidor pode estar "acordando".

---

## Parte 2 — Rodar no seu PC

### O que instalar
| Programa | Para quê | Onde baixar |
|---|---|---|
| Python 3.12 ou mais novo | backend | https://www.python.org (marque **Add to PATH**) |
| Node.js 20 ou mais novo | site | https://nodejs.org |
| Git | baixar o código | https://git-scm.com |
| Flutter + Android Studio | app | https://docs.flutter.dev/get-started/install |

Baixe o código:
```bat
git clone https://github.com/nunessz/somativa-nunes-apw-m.git
cd somativa-nunes-apw-m\somativa-apw-DaniloNunes\projeto-1-classico
```

### 2.1 Backend (Django) — Terminal 1
```bat
cd backend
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
- Deixe esse terminal aberto. A API fica em http://127.0.0.1:8000/api/.
- Se o PowerShell bloquear o `activate`, rode `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` e tente de novo.
- Sem `DATABASE_URL` no `.env`, o banco é um SQLite local (`db.sqlite3`).

### 2.2 Site (Vue) — Terminal 2
```bat
cd frontend
npm install
copy .env.example .env
npm run dev
```
Abra http://localhost:5173 e faça o roteiro da Parte 1.

### 2.3 App (Flutter) — Terminal 3
1. No Android Studio, abra **Device Manager** e ligue um emulador.
2. Rode:
```bat
cd mobile
flutter pub get
flutter run
```
- No emulador, o app usa sozinho o backend do seu PC (`10.0.2.2:8000`).
- Para usar a API que está no ar em vez da local:
  `flutter run --dart-define=API_URL=https://backend-production-109eb12f.up.railway.app/api`
- Para gerar o APK que aponta para a API no ar:
  `flutter build apk --release --dart-define=API_URL=https://backend-production-109eb12f.up.railway.app/api`
  O arquivo sai em `mobile\build\app\outputs\flutter-apk\app-release.apk`.

**Celular físico com o backend local:**
1. Rode o servidor com `python manage.py runserver 0.0.0.0:8000`.
2. Coloque o IP do PC em `DJANGO_ALLOWED_HOSTS` no `.env`.
3. Rode o app com `flutter run --dart-define=API_URL=http://<ip-do-pc>:8000/api`.
4. Celular e PC precisam estar no mesmo Wi-Fi.

---

## Parte 3 — Testes automáticos
| Parte | Comando (dentro da pasta) | Esperado |
|---|---|---|
| Backend | `python manage.py test` (com o `.venv` ativo) | 17 testes OK |
| Site (E2E) | `npx playwright install chromium` uma vez, depois `npm run test:e2e` | 4 testes OK |
| App | `flutter analyze` e `flutter test` | sem problemas, 6 testes OK |

O E2E do site sobe sozinho um backend de teste, por isso precisa do `.venv` do backend já criado (Parte 2.1).

No GitHub, a aba **Actions** roda esses testes a cada push (CI).

---

## Publicar uma nova versão (deploy)
- O código principal fica em `somativa-nunes-apw-m`.
- A Railway publica a partir de dois repositórios separados:
  - `mangeflix-backend`, que recebe a pasta `backend/`;
  - `mangeflix-frontend`, que recebe a pasta `frontend/`.
- Cada push na branch `main` desses repositórios publica sozinho.

Depois de mudar algo, mande as pastas para os repositórios separados, a partir da raiz do `somativa-nunes-apw-m`:
```bat
git push origin dev:main
git subtree push --prefix=somativa-apw-DaniloNunes/projeto-1-classico/backend https://github.com/nunessz/mangeflix-backend.git main
git subtree push --prefix=somativa-apw-DaniloNunes/projeto-1-classico/frontend https://github.com/nunessz/mangeflix-frontend.git main
```
Mais detalhes de Neon e Railway em [DEPLOY.md](DEPLOY.md).

---

## Problemas comuns
| Sintoma | Solução |
|---|---|
| `python` não é reconhecido | reinstale o Python marcando **Add to PATH** |
| Site mostra "não foi possível conectar" | o backend (Terminal 1) está rodando? Confira `VITE_API_URL` no `frontend\.env` |
| Erro de CORS no navegador | o endereço do site precisa estar em `CORS_ALLOWED_ORIGINS` no `backend\.env` |
| App no emulador não conecta | backend rodando em `:8000`? No emulador use `10.0.2.2`, não `localhost` |
| `flutter` não é reconhecido | adicione a pasta `flutter\bin` ao PATH do Windows |
| Filmes sem pôster | rode `python manage.py seed_filmes` de novo |
| Token expirado no app | saia e entre de novo |

## Roteiro para apresentar ao professor
1. Mostrar o site no ar: cadastro com erro e depois certo, login, catálogo, favoritar, Meus favoritos, sair.
2. Mostrar o app: login com erro, lista com carregamento, detalhes do filme, favoritar, filtro Favoritos.
3. Mostrar que o favorito feito no app aparece no site (mesmo banco no Neon).
4. Mostrar o GitHub:
   - repositórios separados;
   - branches `main` e `dev`;
   - aba **Actions** com o CI verde.
5. Mostrar o código: `backend/api/views.py`, `frontend/src/services/`, `mobile/lib/services/api_service.dart`.
