# Sunvine EV Customer App — Project Context

## 1. Product Summary

Sunvine EV is an Android-first Flutter customer application for Sunvine's company-controlled EV charging network in India.

- **Current Stage:** Internal testing and development (`APP_ENV=development`).
- **Target Launch Scale:** Pan-India multi-city rollout after pilot acceptance gates.
- **Core Principle:** Zero per-charger vendor lock-in; Sunvine owns code, accounts, credentials, customer data, and releases.

---

## 2. Target Users & Supported Vehicles

- **Vehicles:** Both **2-Wheeler** and **4-Wheeler** EV riders in India (with vehicle-type filter on discovery).
- **Primary Customer Journeys:**
  1. **First-Time Onboarding & OTP Login:** Shown once on initial launch; session persists via `flutter_secure_storage` (Android Keystore) so returning users open directly to the Map until explicit logout.
  2. **Map Discovery:** Find nearby chargers with `Available`, `Fast DC`, and `Sunvine Only` filters, plus list view and station details.
  3. **In-App Navigation:** Route polyline, distance/ETA, and next-turn instructions inside the app (no heavy voice-guided 3D Navigation SDK required).
  4. **QR Scan & Charging:** Scan Sunvine charger QR code, view tariff snapshot, start/monitor/stop charging session (one active session per account).
  5. **Prepaid Wallet & Sessions:** Top up wallet, track available vs. held funds, view charging history and receipts.
  6. **Profile & Support:** Vehicle preferences, account logout, and support contacts.

---

## 3. UI & Navigation Structure

- **Bottom Navigation (3 Tabs):**
  - `Map` — Live map discovery, filters, station cards, QR scanner shortcut, and in-app route guidance.
  - `Wallet` — Prepaid balance, holds, top-up flow, and ledger transactions.
  - `Sessions` — Past and active charging sessions and receipts.
- **Explicitly Excluded:** `Shop` and `Buzz` tabs/features are not part of the Sunvine app.
- **Brand Palette (`sunvine.in`):**
  - Primary Accent: `#B0CB1F` (Electric Lime)
  - Primary Dark / Text: `#000712` (Midnight)
  - Warm Surface / Highlight: `#F4F0DF` (Cream)
  - Canvas: `#FFFFFF`

---

## 4. Network & Competitor Rules

| Station Type | Discovery & Navigation | Charging & Payments | Visual Treatment |
| --- | --- | --- | --- |
| **Sunvine-Owned** | Yes (live status + tariff from Sunvine API) | Yes (QR scan, start/stop, wallet hold & billing) | Highlighted prominently (`#B0CB1F` / `#000712` brand pins & badges) |
| **Competitor / External** | Yes (discovery + in-app route/ETA) | **No** (no roaming or third-party control in MVP) | Secondary/muted pins clearly separated from Sunvine chargers |

---

## 5. Technical Decisions (Locked vs. Pending)

| Area | Status | Choice / Notes |
| --- | --- | --- |
| **Mobile Framework** | Locked | Flutter (Android-first; iOS outside MVP; dev ID `com.sunvine.ev.dev`, prod ID `com.sunvine.ev`) |
| **Session Persistence** | Locked | `flutter_secure_storage` (one-time login; skip onboarding/login on subsequent launches) |
| **Map & Routing Stack** | Locked | `google_maps_flutter` + Google Routes/Places API (single permanent stack from dev to launch) |
| **Live GPS** | Pending Approval | `geolocator` (MIT) |
| **Backend / CSMS / OTP / Gateway** | Unconfirmed | Separate systems; backend contracts to be aligned before live integration |

---

## 6. Locked Map Architecture (`google_maps_flutter`)

Selected permanent stack (dev through Pan-India launch, zero mid-project rewrite):

- **Map SDK:** `google_maps_flutter` (Basic Android Map SDK without Map ID = unlimited free map display; Android `com.google.android.geo.API_KEY` supplied via `GOOGLE_MAPS_API_KEY` in gitignored `.env.local` at repo root, `.env`, Gradle property, or environment variable).
- **In-App Navigation:** Google Routes API for polyline, distance/ETA, and next-turn instructions inside the app.
- **Area Search:** Google Places Autocomplete (10,000 free requests/month, then pay-as-you-go).
- **Station Pins:** Fetched from Sunvine backend; Sunvine-owned chargers highlighted prominently, competitor chargers shown with muted/secondary markers for discovery/navigation only.
