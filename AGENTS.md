# Sunvine EV Agent Instructions

## Start here

Read `CONTINUITY.md` at the start of every assistant turn before taking action. It is the canonical project briefing across compaction. Read `docs/BUSINESS_GOALS.md` before making product or architecture decisions. Keep chat in Roman-script Hinglish and files in English.

Work within the current authorized task. Complete routine reversible implementation and verification without adding approval gates. Do not copy restrictions from sibling repositories. Never claim a check passed unless it was run.

## Business core

Sunvine is building a company-controlled EV charging platform after the prior Ionage engagement ended. This repository is its Android-first Flutter customer app. Company APIs, CSMS, operations portal, and infrastructure are separate systems.

- The MVP operates and takes payments only for Sunvine-owned chargers. External public stations are discovery/directions only; do not imply live availability or charging control without verified integration.
- Customer journeys: OTP login, station/connector discovery, QR entry, prepaid top-ups, start/live/stop charging, receipts/history, and support.
- Backend owns authentication validation, wallet ledger, holds, connector reservation, session authority, tariff snapshots, billing, and reconciliation. The client displays authoritative responses and initiates tracked requests.
- The MVP allows one active session per account. Separate connector-level contention must be resolved atomically on the backend.
- A start timeout is an uncertain state, not a confirmed failure. Preserve request identity; reconcile before retrying. Never fabricate a successful start, stop, payment, or wallet credit.
- Missing final meter readings require explicit provisional billing and Finance review. Offline limits must be proven on the actual charger/firmware.
- No direct phone-to-charger OCPP connection belongs in the customer app. Charger protocol/version remains subject to hardware verification.
- Roaming, fleet concurrency, guest browser charging, and iOS are outside the MVP.
- Existing APK findings are reference evidence, not a contract for the new backend or permission to reuse vendor services/credentials.

See `docs/BUSINESS_GOALS.md` for responsibilities, gates, source documents, and open decisions.

## Modular implementation

- Hard limit: no first-party code file over 300 physical lines, including comments and blank lines. Documentation may be longer. Split responsibilities instead of omitting required behavior.
- Keep entrypoints stable. Put configuration, views, state, repositories, and integrations in focused modules. Plan foreseeable extension seams; do not introduce placeholder interfaces or speculative packages without a need.
- Use the feature-first structure in `docs/ARCHITECTURE.md`. Views do not call remote services or calculate authoritative wallet/billing values.
- No silent default fallbacks during development. Missing configuration, invalid states, and unavailable dependencies must fail explicitly. User-facing error states may explain recoverable failures without hiding the underlying error.
- Never leave empty try/catch blocks or suppress errors just to pass checks. Preserve diagnostic context while redacting sensitive data.
- Prefer maintained open-source libraries over custom implementations of solved problems. Before introducing a new package/provider, explain need, alternatives, maintenance, license, self-hosting suitability where relevant, and obtain the user's selection. Flutter scaffold dependencies already exist; no extra runtime libraries have been selected.
- Design around customer tasks and understandable states, not database tables or developer setup details.

## Imports and formatting

Hard rule: "Never re-order or touch imports unless you are adding a new dependency. Preserve existing order."

For a required new package or source-module import, make the smallest necessary addition and preserve existing relative order. New source files declare only their required imports. Do not organize imports, remove/reorder unrelated imports, or perform cleanup-only edits. If removing an import is required for a passing analyzer and no new dependency is being added, flag the conflict rather than silently overriding this rule.

"Do not format, linter will run after you."

Agents do not hand-format existing code or run broad automatic cleanup. Formatting is owned by `dart format`, invoked through the documented tooling and pre-commit hook. `dart format` does not sort imports. No import-sorting tool has been selected. Keep editor import organization disabled. Do not add ESLint/Biome to a Dart-only project.

## Practical guardrails

- No secrets, service-account keys, signing keys, real OTPs, bearer tokens, or personal/payment data in source, logs, examples, or commits. Public mobile config is not a secret vault.
- No live API calls, OTP sends, account login, charging commands, payments, production deployment, store publication, or vendor access changes under a scaffold-only task.
- Keep company accounts, development/staging/production configuration, and service adapters explicit. Do not embed Ionage endpoints or assume Firebase/Razorpay for the new product.
- Do not modify global Git/IDE settings, disable security controls, or bypass hooks to get green checks. Local Git initialization and hook setup are authorized for this foundation task; commits and pushes are not part of it.
- Generated code also needs modularity planning. Do not vend generated or third-party source into this repo to evade the line limit.
- Tests must exercise useful behavior or business risk; avoid tests that only mirror implementation. Run the relevant checks after code changes.

## Verification

- `dart run tool/check.dart`: source policy checks, formatting check, analysis, and tests.
- `dart run tool/check.dart --pre-commit`: staged content policies, tool-owned formatting, analysis. Formatter changes to staged paths cause the commit to stop; inspect and restage deliberately.
- `dart run tool/check.dart --pre-push`: tracked source policies, formatting check, analysis, and tests.
- Local bootstrap: `dart run tool/setup.dart` installs repository-local hooks and checks SDK pins. It never stages, commits, pushes, or edits global configuration.
- Policies include the 300-line cap, obvious empty catches, common private credential signatures and filenames. These are bounded checks, not proof that all secrets or errors are absent.

## Continuity

Maintain only `CONTINUITY.md` as the workspace continuity ledger. Update it for meaningful changes in goals, invariants, decisions, state, questions, working set, or important tool outcomes. Facts only; unknowns are `UNCONFIRMED`. Supersede changed decisions explicitly.

Every ledger entry needs a date/ISO timestamp and `[USER]`, `[CODE]`, `[TOOL]`, or `[ASSUMPTION]` provenance. Keep Snapshot <=25 lines, Done <=7 bullets, Working set <=12 paths, and Receipts at the latest 10-20 meaningful entries. Compress older entries into milestones with evidence pointers.

Use `update_plan` for short-term execution when available; otherwise use concise progress updates without pretending the tool exists. Keep plans and ledger consistent. Record recurring incidents as Symptoms / Evidence / Mitigation / Status capsules when they occur.

Start replies with a brief **Ledger Snapshot** covering Goal, Now, Next, and Open Questions. Do not dump the full ledger unless requested or a material ledger change warrants it. Final replies report changes, observed verification, and material limitations concisely.
