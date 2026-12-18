# Backend, OCPP CSMS, and Simulator Architecture

## 1. Purpose and Scope

This document defines the strict target architecture for Sunvine's company-controlled backend platform:

1. **Customer & Operations REST API (`api-service`)** — Serves the Android-first Flutter customer app (`sunvine-ev-app`) and future Operations Web Portal.
2. **Charger Management System (`csms-service`)** — Maintains persistent OCPP WebSocket connections with EV chargers, routes charging commands, ingests meter telemetry, and enforces prepaid balance cutoffs.
3. **OCPP Charger Simulator (`simulator`)** — Emulates real EVSE hardware locally for deterministic testing of start, live metering, stop, auto-cutoff, reconnects, and fault scenarios before physical hardware commissioning.

All financial, session, and hardware invariants in [BUSINESS_GOALS.md](file:///d:/Repo/sunvine-ev-app/docs/BUSINESS_GOALS.md) apply strictly. The Flutter app remains a thin, authoritative-state client and never connects directly to chargers over OCPP.

---

## 2. Architectural Decisions and Rationale ("Why We Chose This")

Every choice below is locked for the MVP and Pilot phases so the team builds against one predictable structure without mid-stream rewrites.

### 2.1 Tech Stack: TypeScript (Node.js) + Fastify + PostgreSQL/PostGIS + Redis

| Layer | Chosen Technology | Why We Chose It | Alternatives Rejected & Why |
| --- | --- | --- | --- |
| **Runtime & Language** | **TypeScript on Node.js (LTS)** | Event-driven I/O fits thousands of concurrent OCPP WebSocket connections; JSON-first (OCPP-J is JSON); fast onboarding for a small/junior team; easy sharing of types between API, CSMS, and Simulator. | **Go**: steeper learning curve for rapid iteration. **Python (FastAPI)**: weaker native WebSocket concurrency ergonomics at scale compared to Node/TS event loop. |
| **HTTP Framework** | **Fastify** | Low overhead, built-in JSON schema validation (critical for strict API & OCPP payload validation), clean plugin encapsulation, and TypeScript-first ergonomics. | **Express**: lacks built-in schema validation and modern async error handling. **NestJS**: heavier boilerplate/decorators for a lean team. |
| **Primary Database** | **PostgreSQL + PostGIS** | ACID transactions for wallet ledger, atomic connector reservations, and financial reconciliation. **PostGIS** natively handles nearby station radius queries and map bounding boxes. | **MongoDB/NoSQL**: unsafe for double-entry wallet ledgers and multi-table financial invariants. **Supabase-only**: Edge Functions cannot hold persistent 24x7 OCPP WebSockets. |
| **In-Memory Store** | **Redis** | Sub-millisecond live charger connection state (`chargerId -> csmsInstance`), atomic distributed locks (preventing two users from starting the same connector simultaneously), and Pub/Sub messaging between `api-service` and `csms-service`. | **Database polling**: too slow and creates heavy DB load for live metering and command/response correlation. |

### 2.2 Runtime Topology: Modular Monolith Codebase, Two Runtime Processes

We will write **one unified TypeScript codebase** organized into strict domain modules, but run it as **two separate processes** in production and staging:

1. **`api-service` (HTTP/SSE/App WS)** — Handles OTP login, station discovery, QR resolution, wallet top-ups, payment webhooks, charging initiation/stop requests, receipts, and Operations APIs.
2. **`csms-service` (OCPP WebSocket Server)** — Handles persistent `wss://` connections from EV chargers (`BootNotification`, `Heartbeat`, `StatusNotification`, `StartTransaction`, `MeterValues`, `StopTransaction`, `RemoteStartTransaction`, `RemoteStopTransaction`).

**Why 2 processes instead of 1 single process?**
- **Zero-downtime API deploys**: Restarting or updating `api-service` for an app feature will **never** drop live OCPP WebSocket connections to active EV chargers.
- **Fault isolation**: A heavy API traffic spike or report query will not starve charger heartbeats or meter ingestion.

**Why a Modular Monolith instead of Microservices?**
- **Simplicity for a small team**: One repository, shared TypeScript types, single database migrations pipeline, and easy local debugging (`docker compose up`).
- **Clear upgrade path**: Because modules communicate through defined interfaces and Redis Pub/Sub, any module (e.g., Billing or CSMS) can be extracted into its own repository later if scale demands it.

### 2.3 OCPP Protocol Strategy: OCPP 1.6J Primary + Adapter Seam for 2.0.1

- Charger hardware model, firmware, and OCPP version are still pending vendor confirmation.
- **OCPP 1.6J (JSON over WebSocket)** is the industry baseline across almost all commercial AC/DC chargers in India and is locked as our primary implementation.
- **Strict Adapter Seam**: Internal domain services (`charging`, `billing`) never parse raw OCPP 1.6J JSON directly. A dedicated `ocpp` translation layer maps OCPP messages into internal canonical events (`ChargerConnected`, `ConnectorStatusChanged`, `SessionStarted`, `MeterSampleRecorded`, `SessionStopped`). Adding OCPP 2.0.1 later only requires writing a new protocol adapter without touching wallet, billing, or app APIs.
- **Local OCPP Simulator**: Built in TypeScript inside the same codebase to unblock end-to-end app and billing testing immediately without waiting for physical chargers.

### 2.4 Cloud Hosting: AWS (`ap-south-1`, Mumbai)

- **Compute**: AWS ECS (Fargate or EC2-backed) / EC2 with Docker for `api-service` and `csms-service` behind an Application Load Balancer (ALB) with WebSocket (`wss://`) and TLS termination.
- **Database**: Amazon RDS for PostgreSQL (with PostGIS extension enabled, automated daily snapshots, Multi-AZ for production).
- **Cache/PubSub**: Amazon ElastiCache for Redis.
- **Why AWS Mumbai?**
  - Lowest network latency to Indian EV chargers (4G/SIM modems) and Indian mobile users.
  - Persistent compute supports 24x7 OCPP WebSockets (unlike serverless platforms such as Vercel or AWS Lambda).
  - Standard enterprise compliance, IAM, Secrets Manager, and CloudWatch logging for handover and audits.

### 2.5 Auth (OTP) and Payment Gateway Adapters

- **Adapter Pattern**: Both SMS OTP and Payment Gateway integrations sit behind strict internal interfaces (`SmsProvider`, `PaymentGateway`).
- **Dev / Local Testing**: Uses explicit `MockSmsAdapter` (logs OTP in dev console/endpoint) and `MockPaymentAdapter` (simulates gateway order + signed webhook) so the entire flow works offline/locally with zero cost.
- **Staging / Production**:
  - **OTP**: Plugs into Sunvine's existing **DLT-registered SMS service** (or AWS SNS/MSG91 using DLT templates), with rate-limiting and brute-force protection in Redis.
  - **Payments**: Plugs into **Razorpay / Cashfree** with mandatory **server-side webhook signature verification** and **idempotency keys**. App checkout success alone never credits a wallet.

---

## 3. Strict Codebase Structure & Dependency Rules

Every first-party source file follows strict modularity (target <= 300 lines per file, single responsibility, explicit error handling, zero silent fallbacks).

```text
sunvine-backend/
  package.json
  tsconfig.json
  docker-compose.yml              # Local Postgres (PostGIS) + Redis
  prisma/ or drizzle/             # SQL migrations & schema (single source of truth)
  src/
    apps/
      api/
        server.ts                 # Fastify bootstrap, plugins, healthchecks
        routes/                   # Thin HTTP route handlers (validate -> call module -> respond)
      csms/
        server.ts                 # WebSocket server for OCPP (/ocpp/:chargerIdentity)
        registry.ts               # Active WebSocket map + Redis presence sync
    modules/
      auth/                       # Phone/OTP verification, JWT issuance, session revocation
      stations/                   # Station & connector discovery, PostGIS geo-search, QR lookup
      wallet/                     # Prepaid balance, holds, double-entry ledger, payment webhooks
      charging/                   # Session lifecycle state machine, atomic connector locking
      billing/                    # Tariff snapshots, kWh + GST calculation, auto-cutoff checks, receipts
      ocpp/
        contracts/                # Canonical internal charger events & commands
        v16/                      # OCPP 1.6J schemas, validators, and message handlers
      ops/                        # Admin/Operations endpoints (tariffs, alerts, manual review, refunds)
    shared/
      config/                     # Strict env validation (fail-fast on missing keys)
      db/                         # Postgres pool & transaction helper
      redis/                      # Redis client, distributed lock helper, pub/sub channels
      money/                      # Integer paise/Wh math helpers (no floating-point currency)
      errors/                     # Typed domain & HTTP errors
    simulator/
      cli.ts                      # Simulated OCPP 1.6J charger (connect, heartbeat, meter loop, stop)
  tests/
    unit/                         # Billing, ledger math, state machine transitions
    integration/                  # API + CSMS + Simulator end-to-end session & auto-cutoff tests
```

### Strict Dependency Direction
1. **`apps/api` and `apps/csms`** -> may call `modules/*` and `shared/*`.
2. **`modules/*`** -> own their own business logic and DB queries; communicate across modules via clean service interfaces or domain events, never reaching into another module's raw tables directly for writes.
3. **`modules/ocpp`** -> translates raw OCPP frames into canonical commands/events; contains **zero** wallet, tariff, or user-account logic.
4. **`shared/*`** -> pure technical utilities; never imports from `modules/*` or `apps/*`.

---

## 4. Core Business Flows & Data Invariants

### 4.1 Units and Precision
- **Money**: Stored strictly as **integers in paise** (e.g., `₹500.00` = `50000` paise). Never use floating-point numbers (`float`/`double`) for money.
- **Energy**: Stored as **integer Watt-hours (Wh)** (matching OCPP `MeterValues` base unit). Convert to kWh only for display/receipts.
- **Timestamps**: Stored strictly in **UTC** (`TIMESTAMPTZ`).

### 4.2 Prepaid Wallet & Auto-Cutoff Charging Flow

This implements the exact customer flow:

1. **QR Scan & Discovery**: Customer plugs into the charger and scans the connector QR code in `sunvine-ev-app`. App calls `GET /v1/connectors/resolve?qr=...` to verify the charger is Sunvine-owned, online in Redis, and `Available` (or `Preparing`).
2. **Wallet Recharge**: Customer adds ₹500 via app.
   - `api-service` creates a `payment_orders` record (`PENDING`).
   - Gateway webhook arrives -> `api-service` verifies cryptographic signature -> inside a Postgres `SERIALIZABLE`/`REPEATABLE READ` transaction, marks order `PAID` (idempotent on `gateway_payment_id`) and appends a `+50000` paise credit entry to `wallet_ledger`.
3. **Start Charging Request**:
   - Customer taps **Start Charging**. App sends `POST /v1/sessions/start` with an `idempotencyKey`.
   - Backend checks: (a) user has no other active session, (b) connector is not locked in Redis (`SETNX lock:connector:{id}`), (c) user's `available_balance` meets the minimum start threshold.
   - Backend creates a `charging_sessions` row in `INITIATING` state, records a **tariff snapshot** (rate per kWh, GST %), and places a hold / tracks available funds.
   - `api-service` publishes a `RemoteStartRequest` command over Redis Pub/Sub to `csms-service` with a unique `commandId`.
   - `csms-service` sends OCPP `RemoteStartTransaction` to the charger.
   - **If charger confirms (`StartTransaction`)**: Session moves to `ACTIVE`.
   - **If timeout occurs**: Session moves to `UNCERTAIN_START` (not failed!). Hold is **not** released until `csms-service` reconciles with the charger's next `StatusNotification` / `StartTransaction`.
4. **Live Metering & Auto-Cutoff**:
   - While `ACTIVE`, charger sends periodic `MeterValues` (e.g., every 15–30 seconds).
   - `csms-service` computes running energy cost using the session's **locked tariff snapshot**: `runningCostPaise = ceil(consumedWh * ratePerKwhPaise / 1000) + gst`.
   - **Case A (Normal Stop)**: Customer taps **Stop** at ₹200 cost. `csms-service` sends `RemoteStopTransaction`, receives `StopTransaction` with final meter reading, settles ₹200 in `wallet_ledger`, releases remaining ₹300 back to `available_balance`, and issues a receipt.
   - **Case B (Low/Exhausted Balance Auto-Cutoff)**: If `runningCostPaise` reaches the user's available wallet limit (or configured safety buffer, e.g. when ₹400/₹500 threshold is hit so the account cannot go negative), `csms-service` **automatically sends `RemoteStopTransaction`** to the charger, marks the stop reason as `INSUFFICIENT_FUNDS_AUTO_STOP`, settles the final meter reading, and pushes a real-time alert to `sunvine-ev-app` so the user knows charging stopped due to wallet balance limit.
5. **Missing Final Meter Reading (Safety Rule)**:
   - If the charger disconnects mid-session and never delivers a `StopTransaction` after reconnect grace period, the session is marked `PROVISIONAL_REVIEW` using the last known `MeterValues` and flagged for Finance/Operations review—never silently fabricated.

### 4.3 Core PostgreSQL Tables

| Table | Purpose |
| --- | --- |
| `users` | Customer identity (phone, status, created_at) |
| `stations` | Station metadata + `GEOGRAPHY(Point, 4326)` for PostGIS queries |
| `chargers` | Physical EVSE identity (`ocpp_identity`, vendor, model, firmware, ocpp_version) |
| `connectors` | Connector index (`1, 2...`), type (`CCS2`, `Type2`), max_kw, qr_code, live status |
| `tariffs` | Versioned pricing rules (energy_rate_paise_per_kwh, gst_bps, min_balance_paise) |
| `wallet_accounts` | Current cached `available_paise` and `held_paise` per user |
| `wallet_ledger` | Immutable append-only double-entry journal (`TOPUP`, `HOLD`, `DEBIT_SESSION`, `RELEASE`, `REFUND`) |
| `payment_orders` | Gateway order tracking, idempotency keys, and webhook reconciliation status |
| `charging_sessions` | Full lifecycle (`INITIATING`, `ACTIVE`, `STOPPING`, `COMPLETED`, `UNCERTAIN_START`, `PROVISIONAL_REVIEW`), tariff snapshot, start/stop Wh, final cost |
| `meter_values` | Time-series Wh/W/V/A samples linked to `charging_sessions` |
| `ocpp_commands` | Outbound command log (`command_id`, `action`, `status`, `sent_at`, `acked_at`) for timeout reconciliation |
| `audit_logs` | Immutable Operations/Finance actions (tariff edits, manual refunds, session overrides) |

---

## 5. Phased Execution Plan

1. **Phase 1 — Local Prototype Gate (Immediate Next)**
   - Initialize `sunvine-backend` (Fastify + TypeScript + Postgres/PostGIS + Redis via Docker Compose).
   - Implement `wallet`, `stations`, `auth` (mock OTP), `charging`, `billing`, and `ocpp/v16` modules.
   - Build the `simulator` CLI to run full virtual charging sessions (Case A normal stop + Case B auto-cutoff + timeout recovery).
   - Wire `sunvine-ev-app` to the local `api-service` (replacing `prototype_stations.dart` and local mocks).
2. **Phase 2 — AWS Staging & Hardware Pilot**
   - Provision AWS Mumbai (`RDS Postgres`, `ElastiCache Redis`, `ECS/EC2`, `ALB` with `wss://`).
   - Connect Sunvine's DLT SMS provider and Razorpay/Cashfree sandbox/live keys.
   - Commission 1 real charger and pass the 20-session Pilot Gate (including disconnect, failed start, and payment webhook tests).
3. **Phase 3 — Operations Portal & Production Hardening**
   - Build Operations Web UI on top of the already-ready `ops` APIs.
   - Complete monitoring, automated backups/restore drills, and runbooks.
