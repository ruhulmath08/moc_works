# Moc Works web

React app for signup, login, the wellness video list, and the video player. It calls the API at `http://127.0.0.1:8000`.

## Run

Start the API first, from the `api` directory. Then, from this `web` directory:

```bash
npm install
npm run dev
```

Open http://127.0.0.1:8080/

## Pages

| Page | Path | What it does |
| ---- | ---- | ------------ |
| Log in | `/` | Email and password. Stores the session and opens the video list. |
| Sign up | `/signup` | Email, password, address, full name, and an image. Then returns to login. |
| Handoff | `/handoff?code=` | Silent partner sign-in. Exchanges a one-time code, stores the session, opens Home. See [`../docs/PARTNER.md`](../docs/PARTNER.md). |
| Video list | `/videos` | Category filter, sort, pagination, and a grid of videos. Requires a session. |
| Watch Later | `/watch-later` | Locally saved videos. |
| Player | `/watch/:id` | Plays one video. Choose **Keep playing** or **Stop playback** before pressing play. |

A card opens `/watch/<video id>`. `?playback=continue` or `?playback=stop` selects the playback rule on load.

## Session

Login saves `access_token`, `refresh_token`, `token_type`, and `session_duration_minutes` in `sessionStorage` under `moc_session`. Requests send the access token as a Bearer token. A `401` clears the session and returns to login.

The video list logs out when the access token expires. On the player, the two playback endpoints decide what happens:

- `POST /api/v1/videos/{id}/playback/continue` keeps the video playing after the access token expires.
- `POST /api/v1/videos/{id}/playback/stop` pauses the video and returns to login when the access token expires.

Session length comes from `ACCESS_TOKEN_EXPIRE_MINUTES` in `api/.env`.

`API_BASE` uses the page hostname (port `8000`) so an Android emulator WebView opened via `http://10.0.2.2:8080` calls `http://10.0.2.2:8000` instead of the emulator’s own `127.0.0.1`.

## Partner / Flutter WebView

Another app should not call the partner API from the device. Its backend requests a `handoff_code`, then the WebView opens:

```text
http://127.0.0.1:8080/handoff?code=<handoff_code>
```

On access-token expiry this app still navigates to `/`. The Flutter client can intercept that and silently request a new handoff instead of showing login — see [`../mobile/README.md`](../mobile/README.md#silent-re-handoff-session-timeout).

Full request/response details, headers, errors, and security notes: [`../docs/PARTNER.md`](../docs/PARTNER.md).
