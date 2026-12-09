# Mobile app API (`api_for_app`)

Backend used by the **mobile application**.

It does two jobs:

1. Mobile login with **email + password** (this API’s own users).
2. After login, ask **Moc Works** for a silent WebView handoff by calling  
   `POST /api/v1/auth/partner`.

The Flutter app never calls Moc Works with `PARTNER_API_KEY`. Only this server does.

## How the pieces fit

```text
Flutter app
    |
    | 1. POST /api/v1/auth/login  (email + password)
    v
api_for_app  (this project, port 8001)
    |
    | 2. POST /api/v1/library/handoff  (Bearer mobile token)
    | 3. server → POST Moc Works /api/v1/auth/partner + X-Partner-Key
    v
Moc Works API (port 8000)
    |
    | 4. returns handoff_code
    v
api_for_app → Flutter
    |
    | 5. WebView opens handoff_url
    v
Moc Works web /handoff?code=... → /videos
```

## Step-by-step setup

### 1. Start Moc Works API

From `api/`:

```bash
source .venv/bin/activate
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Confirm `PARTNER_API_KEY` in `api/.env` (default for local: `dev-partner-key-change-me`).

### 2. Start Moc Works web

From `web/`:

```bash
npm run dev
```

Web runs at `http://127.0.0.1:8080/`.

### 3. Create the Postgres database

Same Postgres server as Moc Works (`postgres` / `root`). Create a separate database:

```bash
psql -U postgres -h localhost -c "CREATE DATABASE moc_works_app;"
```

### 4. Configure this mobile API

From `api_for_app/`:

```bash
cp .env.example .env
```

Important settings in `.env`:

| Variable                | Meaning                                                            |
| ----------------------- | ------------------------------------------------------------------ |
| `SECRET_KEY`            | Signs this API’s mobile access tokens                              |
| `MOC_WORKS_API_BASE`    | Moc Works API base (`http://127.0.0.1:8000`)                       |
| `MOC_WORKS_PARTNER_KEY` | Must match `PARTNER_API_KEY` in `api/.env`                         |
| `MOC_WORKS_WEB_BASE`    | Web host used to build `handoff_url`                               |
| `DATABASE_URL`          | `postgresql+psycopg2://postgres:root@localhost:5432/moc_works_app` |

### 5. Install and run

```bash
cd api_for_app
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 127.0.0.1 --port 8001
```

- Health: `http://127.0.0.1:8001/health`
- Docs: `http://127.0.0.1:8001/docs`

### 6. Seed the demo user (local testing)

```bash
cd api_for_app
source .venv/bin/activate
python -m scripts.seed_demo_user
```

| Field    | Value               |
| -------- | ------------------- |
| Email    | `demo@mocworks.com` |
| Password | `demo1234`          |

Use these credentials in the Flutter login screen or the Step B curl below. Re-running the seed is safe (it skips if the user already exists).

## Step-by-step usage (mobile client)

### Step A — Create a mobile account (once)

Signup is `multipart/form-data`. All fields are required: `fullname`, `email`, `password`, `address`, `image`.

```bash
curl -X POST http://127.0.0.1:8001/api/v1/auth/signup \
  -F "fullname=Mobile User" \
  -F "email=mobile.user@example.com" \
  -F "password=password123" \
  -F "address=123 Main Street" \
  -F "image=@/path/to/photo.jpg"
```

Response `201`:

```json
{
  "id": "...",
  "email": "mobile.user@example.com",
  "fullname": "Mobile User",
  "address": "123 Main Street",
  "image_url": "http://127.0.0.1:8001/uploads/....jpg",
  "created_at": "..."
}
```

### Step B — Log in

Demo credentials (after seeding):

| Field    | Value               |
| -------- | ------------------- |
| Email    | `demo@mocworks.com` |
| Password | `demo1234`          |

```bash
curl -X POST http://127.0.0.1:8001/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "demo@mocworks.com",
    "password": "demo1234"
  }'
```

Response `200`:

```json
{
  "access_token": "...",
  "token_type": "bearer",
  "session_duration_minutes": 60,
  "user_id": "...",
  "email": "demo@mocworks.com",
  "fullname": "Demo User"
}
```

Save `access_token` in the Flutter app (secure storage).

### Step C — Open the wellness library (silent handoff)

When the user taps “Open library”:

```bash
curl -X POST http://127.0.0.1:8001/api/v1/library/handoff \
  -H "Authorization: Bearer <access_token from Step B>"
```

Response `200`:

```json
{
  "handoff_code": "...",
  "expires_in_seconds": 60,
  "handoff_url": "http://127.0.0.1:8080/handoff?code=...",
  "web_base": "http://127.0.0.1:8080"
}
```

What this API does internally:

1. Checks the mobile Bearer token.
2. Calls Moc Works `POST /api/v1/auth/partner` with header `X-Partner-Key`.
3. Sends `partner_user_id` = this user’s id, plus email and fullname.
4. Builds `handoff_url` from `MOC_WORKS_WEB_BASE`.

### Step D — Load the WebView

In Flutter, open `handoff_url` in a WebView **soon** (the code expires in about 60 seconds and works once).

The Moc Works web page exchanges the code, stores the session, and opens Home. No Moc Works email/password form.

### Step E — Session timeout (silent re-handoff)

When the Moc Works **web** access token expires, the site navigates to `/` (login). The Flutter client in [`../mobile/`](../mobile/) intercepts that URL, requests a **new** handoff with the same mobile Bearer token, and reloads the WebView — so the user never sees the Moc Works login form.

See [`../mobile/README.md`](../mobile/README.md#silent-re-handoff-session-timeout).

## Endpoints

| Method | Path                      | Auth   | Purpose                                   |
| ------ | ------------------------- | ------ | ----------------------------------------- |
| POST   | `/api/v1/auth/signup`     | none   | Create mobile account                     |
| POST   | `/api/v1/auth/login`      | none   | Email + password → mobile access token    |
| GET    | `/api/v1/auth/me`         | Bearer | Current mobile user                       |
| POST   | `/api/v1/library/handoff` | Bearer | Get Moc Works WebView URL via partner API |
| GET    | `/health`                 | none   | Liveness check                            |

## Flutter checklist

1. Call this API for signup/login (port **8001**).
2. Store the mobile `access_token`.
3. On “Open library”, call `/api/v1/library/handoff` with that token.
4. Load `handoff_url` in the WebView.
5. On web session expiry (WebView → `/`), call `/library/handoff` again and reload — do not show Moc Works login.
6. Do **not** put `MOC_WORKS_PARTNER_KEY` or `PARTNER_API_KEY` in the app.
7. On a real phone, change `127.0.0.1` hosts to LAN/public URLs the phone can reach.

## Errors you may see

| Status | Where              | Meaning                                                        |
| ------ | ------------------ | -------------------------------------------------------------- |
| `401`  | `/login`           | Wrong email or password                                        |
| `401`  | `/library/handoff` | Missing/expired mobile token                                   |
| `409`  | `/signup`          | Email already registered                                       |
| `409`  | `/library/handoff` | Email conflict on Moc Works partner user                       |
| `502`  | `/library/handoff` | Moc Works API down, wrong partner key, or bad partner response |

## Related docs

- Moc Works partner contract: [`../docs/PARTNER.md`](../docs/PARTNER.md)
- Moc Works API: [`../api/README.md`](../api/README.md)
