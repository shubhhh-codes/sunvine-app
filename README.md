# Sunvine EV Customer App

Android-first Flutter app for Sunvine's company-owned charging network. This is a codebase foundation, not a working charging/payment product.

## Start

```powershell
cd D:\Repo\sunvine-ev-app
dart run tool/setup.dart
dart run tool/check.dart
flutter run --dart-define-from-file=config/development.example.json
```

Requires Flutter 3.50.1 / Dart 3.14.0 and Git. Android build/device readiness is checked separately. `APP_ENV` is explicit; launching without it fails intentionally.

## Read first

- [Agent rules](AGENTS.md) and [continuity ledger](CONTINUITY.md)
- [Business goals and MVP](docs/BUSINESS_GOALS.md)
- [Architecture and folders](docs/ARCHITECTURE.md)
- [Development and guardrails](docs/DEVELOPMENT.md)
- [Tool commands](tool/README.md) and [hooks](.githooks/README.md)

Includes a minimal shell, explicit configuration, feature ownership, local hooks, policies and tests. No extra runtime provider/library is selected beyond generated Flutter dependencies.

Company APIs, operations portal, OCPP service and ledger are separate systems. No live backend is contacted. The Android identity is development-only; production signing/store access are not configured.

Chat is Hinglish; code/docs are English. Code is capped at 300 physical lines. Tooling owns formatting and preserves existing import order.
