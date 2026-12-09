# Partner integration

Use this when another app (for example a Flutter app) must open the Moc Works web library in a WebView **without** showing the Moc Works email/password form.

The other app’s **backend** talks to the Moc Works API. The mobile client should not hold `PARTNER_API_KEY` and should not call `/api/v1/auth/partner` itself.

This repo includes a ready mobile backend in [`api_for_app/`](../api_for_app/). It owns email/password login for the Flutter app, then calls this partner endpoint for you. Step-by-step mobile usage: [`api_for_app/README.md`](../api_for_app/README.md).

## Architecture

```text
Other app (Flutter / native)
        |
        | 1. User taps a button
        v
Other app backend
        |
        | 2. POST /api/v1/auth/partner  + header X-Partner-Key
        v
Moc Works API
        |
        | 3. Returns short-lived handoff_code
        v
Other app backend → Flutter
        |
        | 4. WebView opens /handoff?code=...
        v
Moc Works web
        |
        | 5. POST /api/v1/auth/handoff { "code": "..." }
        | 6. Saves moc_session in sessionStorage
        v
/videos (Home)
```

Moc Works does **not** accept the other app’s own JWT. Only a Moc Works access token (created by this API) can call `/api/v1/videos` and the rest of the library.

## Configuration

Set these in `api/.env` (see [`api/.env.example`](../api/.env.example)):

| Variable                      | Required | Meaning                                              |
| ----------------------------- | -------- | ---------------------------------------------------- |
| `PARTNER_API_KEY`             | Yes      | Shared secret your backend sends as `X-Partner-Key`  |
| `HANDOFF_CODE_EXPIRE_SECONDS` | No       | How long a handoff code lasts (default `60`)         |
| `ACCESS_TOKEN_EXPIRE_MINUTES` | No       | How long the issued access token lasts after handoff |
| `SECRET_KEY`                  | Yes      | Signs Moc Works JWTs                                 |
| `CORS_ORIGINS`                | No       | Must allow the web origin if it is not `*`           |

Change `PARTNER_API_KEY` from the development default before production.

Base URL examples:

- Local API: `http://127.0.0.1:8000`
- Local web: `http://127.0.0.1:8080`
- On a phone, use a LAN or public host the device can reach. `127.0.0.1` on the phone is the phone itself, not your computer.

## Step 1 — Partner login (server to server)

**Endpoint:** `POST /api/v1/auth/partner`

**Auth:** header `X-Partner-Key: <PARTNER_API_KEY>`

**Content-Type:** `application/json`

### Request body

| Field             | Type           | Required | Description                                                                     |
| ----------------- | -------------- | -------- | ------------------------------------------------------------------------------- |
| `partner_user_id` | string (1–128) | Yes      | Stable user id from your system                                                 |
| `email`           | string (email) | No       | If omitted, Moc Works creates `partner+<id>@partners.moc.works`                 |
| `fullname`        | string         | No       | Display name                                                                    |
| `address`         | string         | No       | Address stored on the Moc Works user                                            |
| `include_tokens`  | boolean        | No       | Default `false`. If `true`, also returns access/refresh tokens in this response |

### Partner success response — `200`

```json
{
  "handoff_code": "AbCdEf...",
  "expires_in_seconds": 60
}
```

With `"include_tokens": true`:

```json
{
  "handoff_code": "AbCdEf...",
  "expires_in_seconds": 60,
  "access_token": "...",
  "refresh_token": "...",
  "token_type": "bearer",
  "session_duration_minutes": 3
}
```

Prefer the handoff code for WebView sign-in. Use `include_tokens` only when your backend needs the tokens for its own server-side calls.

### Partner error responses

| Status | When                                                 |
| ------ | ---------------------------------------------------- |
| `401`  | Missing or wrong `X-Partner-Key`                     |
| `409`  | `email` already belongs to another partner / account |
| `422`  | Invalid body                                         |

### Example

```bash
curl -X POST http://127.0.0.1:8000/api/v1/auth/partner \
  -H "Content-Type: application/json" \
  -H "X-Partner-Key: YOUR_PARTNER_API_KEY" \
  -d '{
    "partner_user_id": "flutter-user-123",
    "email": "user@example.com",
    "fullname": "Grace Hopper"
  }'
```

### What the API does with the user

1. Looks up an existing user by `partner_user_id`.
2. If none, links or creates a Moc Works user (password is random and not returned).
3. Creates a **one-time** handoff code for that user.
4. Returns the code (and tokens only if requested).

The same `partner_user_id` on later calls reuses the same Moc Works user.

## Step 2 — Open the web handoff page

Your Flutter (or other) app opens the Moc Works web app:

```text
https://<WEB_HOST>/handoff?code=<handoff_code>
```

Local example:

```text
http://127.0.0.1:8080/handoff?code=AbCdEf...
```

That page:

1. Reads `code` from the query string.
2. Calls `POST /api/v1/auth/handoff`.
3. Stores the session in `sessionStorage` key `moc_session`.
4. Redirects to `/videos`.

The user never types email or password on Moc Works.

Open the handoff URL soon. The code expires after `HANDOFF_CODE_EXPIRE_SECONDS` and can be used **once**.

## Step 3 — Handoff exchange (done by the web page)

**Endpoint:** `POST /api/v1/auth/handoff`

**Auth:** none (the one-time code is the secret)

```bash
curl -X POST http://127.0.0.1:8000/api/v1/auth/handoff \
  -H "Content-Type: application/json" \
  -d '{"code":"AbCdEf..."}'
```

### Handoff success response — `200`

Same shape as normal login:

```json
{
  "access_token": "...",
  "refresh_token": "...",
  "token_type": "bearer",
  "session_duration_minutes": 3
}
```

### Handoff error responses

| Status | When                                   |
| ------ | -------------------------------------- |
| `401`  | Code missing, already used, or expired |
| `422`  | Invalid body                           |

## Flutter WebView checklist

1. User is already known to **your** app (your own login).
2. Your **backend** calls `POST /api/v1/auth/partner` with `X-Partner-Key`.
3. Backend returns only `handoff_code` (or a full handoff URL) to the app.
4. App opens WebView at `https://<WEB_HOST>/handoff?code=...`.
5. Do not put `PARTNER_API_KEY` in the Flutter app.
6. Do not inject another product’s JWT into `sessionStorage`; Moc Works will reject it on API calls.
7. Ensure the WebView can reach both the web host and the API host used by the web app (`API_BASE` in the web code).

Optional Dart sketch:

```dart
// After your backend returns handoffCode:
final url = Uri.parse('https://WEB_HOST/handoff').replace(
  queryParameters: {'code': handoffCode},
);
// Load `url` in your WebView.
```

## Session behavior after handoff

- Home and Watch Later start a timer from the access token `exp`.
- When the token expires, the web app clears the session and returns to login (`/`).
- On the player, **Stop playback** also stops when the token expires; **Keep playing** does not redirect on expiry.
- Raise `ACCESS_TOKEN_EXPIRE_MINUTES` if users need a longer silent session.

### Partner app option: silent re-handoff (Flutter)

The ready client in [`../mobile/`](../mobile/) does **not** show the Moc Works login page on expiry. It:

1. Detects navigation to `/` in the WebView and blocks/hides it.
2. Calls its backend again (`POST /api/v1/library/handoff` on `api_for_app`).
3. Reloads the WebView with the new `handoff_url`.

That keeps the library experience password-free as long as the **mobile** session is still valid. Details: [`../mobile/README.md`](../mobile/README.md#silent-re-handoff-session-timeout).

Alternative (web-side): exchange the stored `refresh_token` via `POST /api/v1/auth/refresh` before redirecting to `/`. The stock web app does not do this yet.

## Security notes

- Treat `PARTNER_API_KEY` like a password. Rotate it if it leaks.
- Call `/partner` only from a trusted server, over HTTPS in production.
- Handoff codes are single-use and short-lived; do not log them in public analytics.
- Prefer sending the code in the WebView URL over shipping long-lived tokens to the device.
- If you must use `include_tokens: true`, keep those tokens on the server unless you have a clear injection plan.

## Quick test

1. Start the API and web app.
2. Request a code:

   ```bash
   curl -s -X POST http://127.0.0.1:8000/api/v1/auth/partner \
     -H "Content-Type: application/json" \
     -H "X-Partner-Key: dev-partner-key-change-me" \
     -d '{"partner_user_id":"demo-1","fullname":"Demo User"}'
   ```

3. Copy `handoff_code` and open:

   ```text
   http://127.0.0.1:8080/handoff?code=<handoff_code>
   ```

4. You should land on Home without using the login form.
