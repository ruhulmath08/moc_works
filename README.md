# Moc Works

Wellness video platform with:

- A **FastAPI** library backend (`api/`) and **React** web app (`web/`)
- A separate **mobile-app backend** (`api_for_app/`) for Flutter email/password login and silent WebView handoff into Moc Works
- A **Flutter** client (`mobile/`) that signs into `api_for_app` and opens the library via WebView handoff

## Repository layout

| Path                           | Role                                                                     |
| ------------------------------ | ------------------------------------------------------------------------ |
| [`api/`](api/)                 | Moc Works API — auth, videos, partner handoff (port **8000**)            |
| [`web/`](web/)                 | Moc Works React UI — login, catalog, player (port **8080**)              |
| [`api_for_app/`](api_for_app/) | Mobile backend — app users + partner handoff for Flutter (port **8001**) |
| [`mobile/`](mobile/)           | Flutter client — login, session, library WebView handoff                 |
| [`docs/`](docs/)               | Cross-cutting guides (partner / silent WebView login)                    |

## How the pieces fit

```text
Browser  ──►  web/ (:8080)  ──►  api/ (:8000)  ──►  Postgres `moc_works`

Flutter  ──►  api_for_app/ (:8001)  ──►  Postgres `moc_works_app`
                 │
                 │  POST /api/v1/auth/partner + X-Partner-Key
                 v
              api/ (:8000)  →  handoff_code
                 │
                 v
Flutter WebView → web/handoff?code=… → /videos
```

- Moc Works users and videos live in database **`moc_works`**.
- Mobile-app accounts live in database **`moc_works_app`** (table `app_users`).
- The Flutter app never holds `PARTNER_API_KEY`; only `api_for_app` calls the partner endpoint.

## Quick start

### 1. Postgres

Create both databases (same server; local defaults use user `postgres` / password `root`):

```bash
psql -U postgres -h localhost -c "CREATE DATABASE moc_works;"
psql -U postgres -h localhost -c "CREATE DATABASE moc_works_app;"
```

### 2. Moc Works API

```bash
cd api
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # set SECRET_KEY, PARTNER_API_KEY, DATABASE_URL
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

- Docs: `http://127.0.0.1:8000/docs`
- Health: `http://127.0.0.1:8000/health`

### 3. Moc Works web

```bash
cd web
npm install
npm run dev
```

Open `http://127.0.0.1:8080/`

### 4. Mobile API (optional, for Flutter)

```bash
cd api_for_app
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env   # MOC_WORKS_PARTNER_KEY must match api/.env PARTNER_API_KEY
uvicorn app.main:app --reload --host 127.0.0.1 --port 8001
python -m scripts.seed_demo_user
```

- Docs: `http://127.0.0.1:8001/docs`
- Health: `http://127.0.0.1:8001/health`

### Demo mobile login (local)

| Field    | Value               |
| -------- | ------------------- |
| Email    | `demo@mocworks.com` |
| Password | `demo1234`          |

Seeded into `moc_works_app.app_users` by `python -m scripts.seed_demo_user` in [`api_for_app/`](api_for_app/).

## Documentation index

| Document                                         | What it covers                                                                        |
| ------------------------------------------------ | ------------------------------------------------------------------------------------- |
| [`api/README.md`](api/README.md)                 | Moc Works API setup, endpoints, signup/login examples, partner summary                |
| [`web/README.md`](web/README.md)                 | React app setup, pages, session storage, continue/stop playback                       |
| [`api_for_app/README.md`](api_for_app/README.md) | Mobile API setup, email/password signup (multipart), handoff step-by-step for Flutter |
| [`mobile/README.md`](mobile/README.md)           | Flutter client setup (FVM), handoff, silent re-handoff, emulator hosts                |
| [`docs/PARTNER.md`](docs/PARTNER.md)             | Full partner / silent WebView login: architecture, headers, handoff flow, security    |

### When to read which

1. **Run the website only** → [`api/README.md`](api/README.md) then [`web/README.md`](web/README.md)
2. **Run the Flutter app** → [`api_for_app/README.md`](api_for_app/README.md) then [`mobile/README.md`](mobile/README.md)
3. **Integrate Flutter / another app** → [`docs/PARTNER.md`](docs/PARTNER.md) and/or the ready backend in [`api_for_app/README.md`](api_for_app/README.md)
4. **Partner API details** (codes, errors, `X-Partner-Key`) → [`docs/PARTNER.md`](docs/PARTNER.md)

## Local URLs

| Service            | URL                          |
| ------------------ | ---------------------------- |
| Moc Works API      | `http://127.0.0.1:8000`      |
| Moc Works API docs | `http://127.0.0.1:8000/docs` |
| Moc Works web      | `http://127.0.0.1:8080`      |
| Mobile API         | `http://127.0.0.1:8001`      |
| Mobile API docs    | `http://127.0.0.1:8001/docs` |
