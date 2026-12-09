# Moc Works API

FastAPI service for account signup and login.

## Run

From this `api` directory:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload
```

Interactive docs: `http://127.0.0.1:8000/docs`

The app uses PostgreSQL. `DATABASE_URL` points at `postgresql+psycopg2://postgres:root@localhost:5432/moc_works`. Tables are created on startup.

Set `SECRET_KEY` and `PARTNER_API_KEY` in `.env` before deploying. `ACCESS_TOKEN_EXPIRE_MINUTES` is the session length returned at login (default 30).

## Endpoints

| Method | Path                                    | Body                                                                                                       |
| ------ | --------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| POST   | `/api/v1/auth/signup`                   | multipart form: `email`, `password`, `address`, `fullname`, `image`                                        |
| POST   | `/api/v1/auth/login`                    | JSON: `email`, `password`                                                                                  |
| POST   | `/api/v1/auth/partner`                  | Header `X-Partner-Key`. JSON: `partner_user_id`, optional `email`, `fullname`, `address`, `include_tokens` |
| POST   | `/api/v1/auth/handoff`                  | JSON: `code` (one-time handoff code from `/partner`)                                                       |
| POST   | `/api/v1/auth/refresh`                  | JSON: `refresh_token`                                                                                      |
| GET    | `/api/v1/auth/me`                       | `Authorization: Bearer <access_token>`                                                                     |
| GET    | `/api/v1/videos`                        | Bearer token. Optional `category` and `sort` (`newest`, `title`, `views`)                                  |
| GET    | `/api/v1/videos/{id}`                   | Bearer token                                                                                               |
| POST   | `/api/v1/videos/{id}/playback/continue` | Bearer token. Playback keeps going after the access token expires                                          |
| POST   | `/api/v1/videos/{id}/playback/stop`     | Bearer token. Playback stops when the access token expires                                                 |
| POST   | `/api/v1/videos/{id}/views`             | Bearer token. Counts one play                                                                              |

Signup accepts a JPEG, PNG, GIF, or WebP image up to 5 MB. Login returns `access_token`, `refresh_token`, `token_type`, and `session_duration_minutes`. Send the access token as a Bearer token. Refresh rotates the refresh token and issues a new access token.

```bash
curl -X POST http://127.0.0.1:8000/api/v1/auth/signup \
  -F "email=ada@example.com" \
  -F "password=password123" \
  -F "address=12 Serenity Lane" \
  -F "fullname=Ada Lovelace" \
  -F "image=@avatar.png"

curl -X POST http://127.0.0.1:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"ada@example.com","password":"password123"}'
```

## Partner silent login

For another server or Flutter WebView that must open Moc Works without the email/password form, see **[docs/PARTNER.md](../docs/PARTNER.md)**.

Summary:

1. Partner backend calls `POST /api/v1/auth/partner` with header `X-Partner-Key`.
2. API returns a one-time `handoff_code`.
3. Client opens `http://<web-host>/handoff?code=<handoff_code>`.
4. The web page exchanges the code, stores the session, and opens Home.

```bash
curl -X POST http://127.0.0.1:8000/api/v1/auth/partner \
  -H "Content-Type: application/json" \
  -H "X-Partner-Key: YOUR_PARTNER_API_KEY" \
  -d '{"partner_user_id":"flutter-user-123","fullname":"Grace Hopper"}'
```
