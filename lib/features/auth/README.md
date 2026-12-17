# Authentication

Planned: phone entry, OTP request/verification, resend states, authenticated session lifecycle, and explicit error handling. Provider and backend contract are unconfirmed. SMS/DLT delivery secrets belong on the backend, never in Flutter.

When implementation starts, use `presentation/` for screens/view models and `data/` for repositories/service adapters. Add `domain/` only for business rules that justify it. Never log OTPs or tokens.
