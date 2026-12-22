# Business Goals and MVP Boundaries

## Purpose and evidence

Build Sunvine's company-controlled EV charging platform: customer app, operations portal, company APIs, and charger-facing CSMS. This repository contains only the Android-first Flutter customer app, not an ERP or generic CRM.

The prior Ionage engagement ended after recurring per-charger fees were proposed. Independence means company control of code, accounts, credentials, data, infrastructure, and releases. Hosting, SMS, maps and payments still have operating costs.

Scope comes from `Sunvine_EV_Charging_Platform_Proposal.pdf` (11 pages) and `Sunvine_EV_Project_Review_for_Sumit.pdf` (5 pages), supplied from the user's Desktop and reviewed on 2026-12-03, plus user clarifications recorded in the ledger. The PDFs are business plans, not deployed capabilities.

The documents report zero live users, wallet balances, and chargers in Ionage; verify that during handover. No live-data migration is planned on that reported basis. Company database access/export and a restore-verified backup remain handover tasks.

Old Android APK findings describe a React Native/Hermes client, not this Flutter implementation. They do not select our providers or backend contracts, establish transfer rights, or authorize reuse of vendor code/credentials.

## Outcomes

1. Customers can find suitable Sunvine connectors, understand tariffs, enter through QR/app and charge with clear status.
2. Customers can prepay, understand available/held funds, receive receipts and reach support.
3. Operations can manage chargers, sessions, incidents and authorized refunds in a separate portal.
4. Finance can reconcile gateway payments, wallet ledger, charging bills, refunds and incomplete readings.
5. Sunvine can deploy, operate, recover and hand over the system through company-owned accounts and documented procedures.

## MVP scope

| Area | Included | Boundary |
| --- | --- | --- |
| Customer platform | Android-first Flutter (5-tab shell: Map, Wallet, Sessions, Buzz, Trips) | iOS is later work |
| Authentication | Phone-only OTP app login + Play Store-compliant in-app account deletion | SMS provider + TRAI DLT setup required before production launch |
| Discovery | Live nearby search, connector/power filters, details, maps, QR deep-linking (`sunvine://charge`), Trips corridor stops, and directions | External public stations are discovery-only; verify source, freshness and license |
| Charging | Owned-network AC Type-2 & DC CCS2 (4G SIM + Ethernet); Phase 1: App QR + RFID; Phase 2: AutoCharge (`EVCCID`/`MAC`), tracked start, live state, stop, GST receipt share/PDF, and history | No roaming or third-party control; AutoCharge requires DC CCS2 hardware verification |
| Money | Prepaid Razorpay top-ups, Option B (`minBalance` hold + incremental `METER_DEBIT`), metered billing, sequential GST receipts and refund visibility | Backend ledger/webhook validation are authoritative; MILES membership is Coming Soon |
| Support | Sparky static FAQs, toll-free (`1800 410 4844`), WhatsApp support, and explicit exception states | Operations owns support, force-stop, provisional review, and authorized refunds |
| Operations portal | Web Ops Console (`/admin`): stations, tariffs, charger OCPP provisioning, QR generation, sessions, force-stop, ledger, and Buzz feed | Separate system (`sunvine-backend`), protected by `X-Ops-Key` |
| Backend and CSMS | TypeScript/Fastify APIs, OCPP 1.6J persistent WebSocket CSMS, simulator, PostgreSQL/PostGIS, Redis, and ops tooling | Verify real charger firmware behavior (TLS/`wss://`, RFID `Authorize`, offline limits) |

Guest browser charging, fleet multi-car concurrency, roaming and iOS are outside MVP. QR entry deep-links to the app; login is required.

## Financial and session invariants

- Prepay, hold `minBalance` at session start (`held_paise`), deduct incrementally from `available_paise` (`METER_DEBIT`) on verified meter ticks, settle remaining/release unused funds on stop, and issue a sequential GST receipt.
- One active session per account. Backend must separately reserve the connector atomically against competing customers.
- Preserve command/session identity. Request acceptance is not charger transaction confirmation.
- Start/stop timeout means uncertain state until reconciled. Do not automatically retry or release holds as if failure were confirmed.
- Hold expiry, liability for late starts and safe-stop/review policy require a business decision before production implementation.
- Local caps and disconnect behavior (`LocalAuthorizeOffline`, `AllowOfflineTxForUnknownId`, `StopTransactionOnEVSideDisconnect`, `MeterValueSampleInterval`) need validation on the exact vendor charger firmware. The app cannot guarantee remote stopping during a 4G disconnection.
- Missing final readings mean explicit provisional billing and Finance review under an approved policy; do not hide the uncertainty.
- Checkout success alone cannot credit a wallet. Server-side validation, Razorpay webhooks, idempotency, ledger integrity and reconciliation are required.
- Define money representation, meter units, timestamps and tariff snapshots in backend contracts. Client display calculations are not financial authority.

## Responsibilities

| Owner | Responsibility |
| --- | --- |
| Shubham | Full-time project lead: architecture, implementation, integration, tests, releases and handover |
| Sumit | Part-time UI/UX: journeys, wireframes, screens, reusable components and design review |
| Management | Scope, budget, pilot acceptance, production launch and operational owners |
| Operations/Finance | Support, incidents, authorized refunds, disputes and reconciliation |
| Vendor/site technician | Configuration access, firmware documentation, connectivity and qualified commissioning |

## Acceptance gates

1. Discovery: confirm pilot/site, account owners, configuration access, commercial questions and simulator feasibility.
2. Prototype: demonstrate login, station selection, simulated start/metering/stop and computed billing with repeatable evidence.
3. Pilot: one compatible charger, internal staff, at least 20 successful sessions and exception tests for reconnect, failed start, stop and payments.
4. Production: reconciliation, security/access review, monitoring, restore/rollback checks, runbooks, training and sponsor acceptance.

Month 8 is the proposal's forecast, not a commitment: Months 9-10 are contingency, with possible hardening through Month 12. Real hardware, account and payment approvals determine dates. Foundation completion does not certify these gates.

## Service and account dependencies to qualify

| Need | Required decision or evidence |
| --- | --- |
| OCPP/charger hosting | Model/firmware, OCPP version, persistent connections, credentials, endpoint access, SIM/network and offline behavior |
| API and database | Assess existing backend/contracts; proposal suggests TypeScript APIs and PostgreSQL/PostGIS, not verified implementation |
| OTP/auth | Delivery provider, sender ownership, applicable DLT setup and abuse controls |
| Gateway | Company merchant entity/approval, order validation/webhooks, refunds and reconciliation |
| Maps/station data | Provider, licensing, attribution, freshness, coverage and cost |
| Push/files | Company account ownership, notification behavior, invoice/profile storage and retention |
| Operations infrastructure | Hosting, environments, DNS/TLS, secrets, monitoring, backups, restore and support coverage |
| Release | Store control, package/signing assets and secure handover/rotation |

AWS SNS/DLT in the proposal is a handover question, not a confirmed old-app integration. APK analysis did not identify its SMS provider/DLT configuration. New libraries/providers require user-reviewed selection; this scaffold selects none.

## Foundation success criteria

Documented modular layout, runnable non-networked shell, explicit environment validation, lockfile, local hooks/rules, bounded ledger and passing policy/analyzer/tests. No implemented charging/payment feature or production readiness is implied.
