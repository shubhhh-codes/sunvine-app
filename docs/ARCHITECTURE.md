# Mobile Architecture

## Boundary and layout

This is the Flutter customer app at `D:/Repo/sunvine-ev-app`. Existing `D:/Repo/ev-platform-api` remains separate and unchanged; its actual readiness/contracts are unconfirmed. Old Ionage APIs are not our new backend contract.

```text
lib/
  main.dart                     stable platform entrypoint
  app/
    bootstrap.dart              explicit configuration and composition
    app.dart                    application root
    config/                     validated public build configuration
    theme/                      app theme
  core/                         shared technical infrastructure when needed
  shared/                       reusable presentation when needed
  features/
    home/presentation/          initial shell only
    auth/                       scope README; not implemented
    discovery/                  scope README; not implemented
    charging/                   scope README; not implemented
    wallet/                     scope README; not implemented
    history/                    scope README; not implemented
    support/                    scope README; not implemented
test/                           configuration/policy tests
tool/                           modular local quality tools
config/                         public config example
android/                        Android host, provisional dev identity
.githooks/                      repository-local checks
.cursor/rules/                  editor agent rules
docs/                           business/architecture/development
AGENTS.md                       canonical agent instructions
CONTINUITY.md                   single bounded briefing
```

Feature READMEs preserve ownership. Add source folders with implementation, not placeholder classes to fill an empty architecture.

## Dependency direction

- `presentation/`: views and feature state/view models. Depend on repositories/application logic, not direct SDK/HTTP calls.
- `data/`: repositories, DTO mapping and narrow service adapters. Add cross-feature transport/errors to `core/` when needed.
- `domain/`: only when business rules justify the extra layer; free of Flutter/provider details.
- `app/`: composition supplies actual dependencies. No silent fake clients or fallback service locators.
- Features do not import one another's internals. Extract a real shared contract/component for demonstrated reuse.

The UI/data separation follows Flutter guidance, adapted to customer journeys: https://docs.flutter.dev/app-architecture/recommendations

## Stable seams and open choices

`main.dart` stays minimal; configuration/composition evolves in `app/bootstrap.dart`. `AppEnvironment.parse` rejects missing/invalid configuration. No service URL is selected without an adapter and contract.

State management, routing, networking, auth, maps and payment libraries are unselected. Qualify with the user before adoption. Contracts must define request identity, error/status semantics, money/units, time and reconciliation.

No direct mobile OCPP: persistent charger connections belong to the charger service. The app uses company APIs. Wallet, billing, reservations and payment validation are backend authority.

Environment-specific package IDs/flavors, endpoints and signing require a verified matrix before staging/production rollout. Current Android ID is development-only, not the existing store ID.

Every first-party code file is <=300 physical lines, including comments/blanks. Documentation is uncapped. Generated code needs modularity planning too. Formatting is tool-owned; existing import order is preserved.

The initial shell is a title/tagline only. Build feature UX from customer tasks, the design handoff and real state contracts; do not expose developer setup panels in customer journeys.
