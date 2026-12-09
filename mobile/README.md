# Moc Mobile (`moc_mobile`)

Flutter client for Android and iOS. Talks to the mobile backend in `../api_for_app`.

## Flutter SDK (FVM)

This project is pinned to **Flutter 3.50.1** via FVM.

```bash
# From this directory
fvm use 3.50.1
fvm flutter pub get
```

Always prefer `fvm flutter` / `fvm dart` (or enable FVM’s global aliases).  
VS Code / Cursor uses `.fvm/flutter_sdk` via [`.vscode/settings.json`](.vscode/settings.json).

## Architecture

**Clean Architecture** under `lib/`:

```text
lib/
  app/                 # App widget / composition
  core/                # DI, network, theme, constants
  domain/              # entities, repository contracts, use cases
  data/                # models, mappers, datasources, repository impl
    data_source/
      auth/            # login + secure session store
      handoff/         # library handoff API
  presentation/        # BLoC, pages, shared widgets
    auth/
    home/
```

- **get_it** — centralized DI in `lib/core/di/injection.dart`
- **flutter_bloc** — presentation state (immutable events/states)
- **webview_flutter** — opens the Moc Works library after handoff
- Domain does not depend on Data or Presentation

## How handoff works

```text
Flutter
  │  POST /api/v1/auth/login
  v
api_for_app (:8001)
  │  POST /api/v1/library/handoff  (Bearer mobile token)
  │  server → POST Moc Works /api/v1/auth/partner + X-Partner-Key
  v
Moc Works API (:8000) → handoff_code
  │
  v
Flutter WebView → web/handoff?code=… → /videos
```

1. Sign in against `api_for_app` and store the mobile `access_token`.
2. Call `POST /api/v1/library/handoff` (see `ApiConstants.handoffPath`).
3. Open the returned `handoff_url` in a WebView soon (code expires in ~60s, one-time use).
4. Never put `MOC_WORKS_PARTNER_KEY` / `PARTNER_API_KEY` in the app.

Handoff domain/data types live under `lib/domain` and `lib/data/.../handoff/`. Wire them in DI and load the WebView from Home when you finish the UI step.

## Run

Start `api_for_app` on port **8001** (and Moc Works `api` + `web` if you will open the library), then:

```bash
fvm flutter run
```

On Android emulator debug builds, the app already uses `http://10.0.2.2:8001`
(host machine loopback). Override anytime with:

```bash
fvm flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8001
```

iOS simulator can use the default `http://127.0.0.1:8001`.

## Demo mobile login (local)

| Field    | Value               |
| -------- | ------------------- |
| Email    | `demo@mocworks.com` |
| Password | `demo1234`          |

Seeded into `moc_works_app.app_users` by `python -m scripts.seed_demo_user` in [`../api_for_app/`](../api_for_app/).

## Test

```bash
fvm flutter test
```

## Build

```bash
fvm flutter build apk
fvm flutter build ios --no-codesign
```
