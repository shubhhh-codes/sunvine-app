# Charging sessions

Planned: readiness, tracked start request, pending/uncertain/active/completed states, live session display, stop, and recovery. Backend and charger confirmations are authoritative. A timeout is not a confirmed failure.

Add `presentation/`, `data/`, and justified `domain/` modules as needed. Preserve request/session identities and server timestamps. Do not connect directly to OCPP or invent successful meter/session events.
