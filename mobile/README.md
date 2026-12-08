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

**Clean Architecture** with shared `domain` / `data` under `lib/`, and feature UI under `features/`:

```text
lib/
  app/                 # App widget / composition
  core/                # DI, errors, use case base, constants
  domain/              # entities, repository contracts, use cases
    auth/
  data/                # models, mappers, datasources, repository impl
    auth/
  features/            # presentation only (BLoC, pages, widgets)
    auth/presentation/
    home/presentation/
```

- **get_it** — centralized DI in `lib/core/di/injection.dart`
- **flutter_bloc** — presentation state (immutable events/states)
- Domain does not depend on Data or Presentation

## Run

Start `api_for_app` on port **8001**, then:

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
