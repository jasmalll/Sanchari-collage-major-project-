# Phase 5 - Auth, role routing, organizer KYC

## Run
```
flutter pub get            # workspace root
cd apps/mobile    && flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
cd apps/admin_web && flutter run -d chrome --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```
Without the defines both apps show a "Setup required" screen instead of crashing.

## Apply
Run `supabase/migrations/0001_phase5_auth_kyc.sql` (review first).

## Known limits / follow-ups
- "Onboarding seen" is held in memory only (no shared_preferences yet).
- Password-reset and email-verification links use the Supabase Site URL; configure
  a deep-link scheme/redirect URL before shipping to devices.
- Traveler tabs and the organizer/admin dashboards are placeholders for Phases 6-8.
- Admin MFA reads the `aal` claim from the session JWT for client routing only;
  enforce `aal2` in RLS / Edge Functions for admin data (Phase 8).
