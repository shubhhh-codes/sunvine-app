# Development and Guardrails

## Setup

Use Flutter 3.50.1 / Dart 3.14.0 (see `tool/sdk_versions.json`), Git, and Android SDK/JDK/device for Android runs. SDK discovery does not establish Android build/device readiness.

```powershel=
\'0
cd D:\Repo\sunvine-ev-app
dart run tool/setup.dart
dart run tool/check.dart
flutter run --dart-define-from-file=config/development.example.json
```

The local repo uses `main`. No remote, commit, push or production connection is created. Setup verifies SDK pins and installs repository-local hooks without replacing an unrelated hooksPath. Fresh clones need setup.

## Formatting/imports

Agents do not hand-format existing code or organize imports. To run the dedicated tool-owned formatter:

```powershell
dart run tool/check.dart --format
```

Pre-commit also runs `dart format`. It changes only the working tree; staged paths differing afterward block the commit. Review and deliberately restage; hooks never stage. Partial staging of paths with unstaged changes is rejected. Formatting does not sort imports.

Project editor settings disable auto-format, organize-imports and fix-all to avoid unrequested cleanup. No import sorter is selected. Required new source/package imports preserve existing relative order.

## Enforcement

| Check | Owner |
| --- | --- |
| <=300 physical code lines | Policy tool and hooks |
| Obvious empty catches | Bounded policy tool plus review |
| Common secret filenames/signatures | Ignore rules, policy tool and review |
| Dart formatting | Tool-owned formatter |
| Static correctness | `flutter analyze` |
| Relevant tests | Full quality command and pre-push |
| Existing import order | Agent/editor rules and diff review |
| No hidden fallbacks/backend authority | Architecture, meaningful behavior checks and review |

Hooks are local checks, not a security sandbox or remote CI. Normal workspace scanning skips ignored files; force-staged prohibited files are checked. Checks do not prove arbitrary historical commits, every secret pattern or every semantic rule. A future remote CI should mirror these checks; it is not configured yet.

## Android identity/release

Provisional development application ID: `com.sunvine.ev.dev`. Existing store ID `com.sunvine.app` is not reused. Generated namespace stays `com.sunvine.sunvine_ev`; production ownership/flavors/signing require verification.

Release signing is intentionally unconfigured. The generated debug-key release fallback has been removed. Do not publish this scaffold or assume access to old signing material.

## Next feature work

Read the ledger/business goals; choose one customer journey, agree backend contract and required libraries with the user, then implement focused modules. Keep pending/uncertain/failed states distinct and add checks for actual behavior.

No API, OTP/payment provider, mock successful repository, OCPP connection or extra runtime package is included yet. Flutter scaffold dependencies remain unchanged.
