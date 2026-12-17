# Explicit public configuration

The foundation requires `APP_ENV`, with exactly one value: `development`, `staging`, or `production`. A missing/invalid value fails at bootstrap; there is no default environment.

```powershell
flutter run --dart-define-from-file=config/development.example.json
```

The checked-in example contains public configuration only. Non-example `config/*.json` files are ignored. Dart defines are embedded in a mobile build; never put server secrets, signing material, private keys, or SMS/payment credentials in them.

There is no API client, fallback backend, mock payment implementation, or live integration yet. Add adapter-specific configuration when that integration is selected, require it explicitly, and document how it is validated. Production service configuration and store release identity remain unconfirmed.
