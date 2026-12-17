# Continuity Ledger

## Snapshot
- 2026-12-03 [USER] Goal: establish a modular Android-first Flutter customer app repository, agent rules, hooks, and business boundaries before feature implementation.
- 2026-12-03 [USER] Chat in Roman-script Hinglish; source and project documentation in English.
- 2026-12-03 [USER] Code files must remain at most 300 lines; stable entrypoints, explicit failures, no empty catches, end-user-oriented UI.
- 2026-12-03 [USER] Preserve existing imports; change imports only for a new required dependency. Tools handle formatting; agents do not manually format.
- 2026-12-03 [USER] Discuss and qualify new open-source/self-hosted library selections with the user before adoption.
- 2026-12-17 [TOOL] Now: Real OpenStreetMap (`flutter_map` + `latlong2`) + official `sunvine.in` colors (`#B0CB1F`, `#000712`, `#F4F0DF`) + responsive UI prototype passing `tool/check.dart`.
- 2026-12-17 [USER] Next: run prototype on Android device (`npm run app:dev`) and review UX before backend/library selection.
- 2026-12-03 [USER] Open questions: library/provider choices, pilot hardware and OCPP version, account recovery, merchant setup, and billing exceptions are UNCONFIRMED.

## Decisions
- 2026-12-03 [CODE] D001 ACTIVE: mobile workspace is D:/Repo/sunvine-ev-app; existing D:/Repo/ev-platform-api remains separate and unchanged.
- 2026-12-03 [USER] D002 ACTIVE: owned-network charging/payments; external stations are discovery/directions only. No roaming, guest browser charging, fleet concurrency, or iOS in MVP.
- 2026-12-03 [CODE] D003 ACTIVE: feature-first Flutter layout; repositories isolate data access; add domain abstractions only for demonstrated complexity.
- 2026-12-03 [CODE] D004 ACTIVE: development Android application ID is provisional; no existing com.sunvine.app signing or store identity is assumed.
- 2026-12-17 [USER] D006 ACTIVE: Prototype map uses `flutter_map` + `latlong2` (OpenStreetMap, zero API key, BSD-3-Clause) with `sunvine.in` palette (`#B0CB1F`, `#000712`, `#F4F0DF`).

## Done (recent)
- 2026-12-03 [TOOL] Created Android-only Flutter scaffold using installed Flutter 3.50.1 / Dart 3.14.0.
- 2026-12-03 [USER] Captured scope and role decisions from the supplied project PDFs and conversation; these describe planned business behavior, not deployed capabilities.
- 2026-12-03 [CODE] Added stable app/config/theme entrypoints, feature ownership READMEs, AGENTS/Cursor rules, and business/architecture/development documentation.
- 2026-12-03 [TOOL] Local main repo initialized; hooks installed. No staged files, commit, remote, push, live API integration, or device installation.
- 2026-12-03 [TOOL] Verified clean pre-commit acceptance and force-staged private-config rejection using an isolated temporary index; fixtures removed.
- 2026-12-17 [CODE] Integrated real interactive `FlutterMap` (`map_canvas.dart`, `map_home_screen.dart`), `sunvine.in` color tokens (`app_tokens.dart`), `INTERNET` permission, and responsive layouts across auth/discovery/wallet.
- 2026-12-17 [TOOL] `dart run tool/check.dart` passed across all 89 paths (300-line cap, formatting, `flutter analyze`, and 6 tests).
- 2026-12-17 [CODE] Added `package.json` (`app:dev`, `app:debug`, `app:install`, `app:logs`, `setup`, `check`, `format`, `analyze`, `test`) and `tool/android-app.mjs` (239 lines). Release signing/Shorebird/iOS scripts omitted per scaffold/MVP rules.

## Now / Next
- 2026-12-03 [TOOL] Now: ready for review of the completed foundation; no customer feature is implemented beyond the shell.
- 2026-12-03 [ASSUMPTION] Next: review UI journeys and qualify state management/routing/networking/integration choices with the user.

## Working set
- 2026-12-03 [CODE] AGENTS.md
- 2026-12-03 [CODE] .cursor/rules/project.mdc
- 2026-12-03 [CODE] docs/BUSINESS_GOALS.md
- 2026-12-03 [CODE] docs/ARCHITECTURE.md
- 2026-12-03 [CODE] docs/DEVELOPMENT.md
- 2026-12-03 [CODE] lib/main.dart
- 2026-12-03 [CODE] lib/app/
- 2026-12-03 [CODE] lib/features/
- 2026-12-03 [CODE] tool/
- 2026-12-03 [CODE] test/
- 2026-12-03 [CODE] .githooks/

## Receipts
- 2026-12-03 [TOOL] flutter --version: Flutter 3.50.1 stable, Dart 3.14.0.
- 2026-12-03 [TOOL] flutter create --empty --platforms=android completed; dependency resolution succeeded.
- 2026-12-03 [TOOL] No pre-existing D:/Repo/CONTINUITY.md or project ledger was present at setup.
- 2026-12-03 [TOOL] tool/setup.dart verified pinned SDK and installed local core.hooksPath=.githooks; repeat setup succeeded and unrelated hook-path replacement was rejected.
- 2026-12-03 [TOOL] tool/check.dart passed source policies, formatter check, flutter analyze, and all 6 tests after the final source change.
- 2026-12-03 [TOOL] Actual pre-commit accepted clean staged content and rejected ignored config/hook-probe.json when force-staged in a temporary index.
- 2026-12-03 [TOOL] flutter doctor -v: Android toolchain/licenses ready; Windows desktop Visual Studio absent and outside Android-only scope.
- 2026-12-03 [TOOL] flutter build apk --debug --dart-define-from-file=config/development.example.json succeeded; APK at build/app/outputs/flutter-apk/app-debug.apk.
- 2026-12-03 [TOOL] Largest Dart source file: 100 physical lines. APP_ENV missing/invalid input rejection covered by tests.
- 2026-12-17 [TOOL] `flutter pub get` resolved `material_ui` and `flutter_lints` cleanly.
- 2026-12-17 [TOOL] `node --check tool/android-app.mjs` (239 lines) and `npm run check` (`dart run tool/check.dart`) passed (91 paths, 38 formatted files, 0 analyze issues, 6/6 tests).
