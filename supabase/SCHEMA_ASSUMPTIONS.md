# Schema assumptions (Phase 1-3)

The deployed Supabase schema (24 tables, RLS, buckets) was not included in the
project archive, so the Dart models, `seed.sql`, `rls_security_test.sql` and the
`get-signed-doc-url` function were written against the conventional snake_case
schema below. **Diff this against your real schema before relying on any of it.**
If a column differs, edit the matching model in
`packages/core/lib/models/` by hand: constructor, `fromJson`, the field,
`toJson`, `copyWith`, `==` and `hashCode`. There is no code generation step.

| Dart model | Table | Notable columns assumed |
|---|---|---|
| UserProfile | `profiles` | id (= auth.users.id), full_name, email, phone, avatar_url, **role** (traveler/organizer/admin), **status** (active/suspended) |
| OrganizerProfile | `organizer_profiles` | id, **user_id**, business_name, gst_number, pan_number, support_email, support_phone, verification_status, **verification_remarks**, commission_rate |
| OrganizerDocument | `organizer_documents` | id, organizer_id, doc_type, **storage_path**, status |
| Trip | `trips` | id, organizer_id (-> organizer_profiles.id), title, destination, base_price, status (draft/published/...) |
| TripImage | `trip_images` | trip_id, storage_path, sort_order, is_cover |
| TripItineraryItem | `trip_itinerary_items` | trip_id, day_number, title, sort_order |
| TripFacility | `trip_facilities` | trip_id, name, icon, is_included |
| TripDeparture | `trip_departures` | trip_id, departure_date, total_seats, available_seats, status |
| Coupon | `coupons` | code, discount_type (percent/flat), discount_value, max_discount, is_active |
| Booking | `bookings` | traveler_id, trip_id, departure_id, seats, subtotal/discount_amount/tax_amount/total_amount |
| BookingTraveler | `booking_travelers` | booking_id, full_name, id_proof_path |
| BookingStatusHistory | `booking_status_history` | booking_id, from_status, to_status |
| Payment / Refund | `payments` / `refunds` | razorpay_* ids, amount, status |
| OrganizerPayout | `organizer_payouts` | organizer_id, amount, status |
| Review / ReviewResponse | `reviews` / `review_responses` | rating, review_id, organizer_id |
| AppNotification | `notifications` | user_id, is_read, data (jsonb) |
| Complaint / SupportMessage | `complaints` / `support_messages` | complaint_id, sender_id |

Other assumptions
- Status/role columns are modelled as `String`, not enums, so an unexpected
  server value never crashes deserialisation.
- `booking-documents` objects are stored under `<booking_id>/<file>`.
- `organizer-documents` objects are matched via `organizer_documents.storage_path`.
- `auth.users` accepts the minimal insert used in the tests/seed (instance_id,
  id, aud, role, email, created_at, updated_at) and `profiles` is either
  trigger-populated or insertable by the DB owner.
- Because the schema was applied outside this repo, `supabase/migrations/` is
  empty. Rule 4 (numbered migrations) still needs the deployed DDL exported,
  e.g. `supabase db dump --schema public > supabase/migrations/0001_baseline.sql`.

## Phase 5 changes

- The profile table is now `profiles` (it was assumed to be `user_profiles` in
  Phases 1-3). Seed, RLS test and the `get-signed-doc-url` function were
  updated to match. If your deployed table has another name, change
  `ProfileRepository.profilesTable` and those three files.
- `OrganizerProfile` now uses `support_email`, `support_phone` and
  `verification_remarks` (previously `contact_email`, `contact_phone`,
  `rejection_reason`). `supabase/migrations/0001_phase5_auth_kyc.sql` adds the
  columns if they are missing.
- `0001_phase5_auth_kyc.sql` also creates the private `organizer-documents`
  bucket with owner-folder policies, locks `role`/`status` on `profiles` and
  `verification_status`/`commission_rate` on `organizer_profiles` behind
  triggers, and enables the RLS policies Phase 5 relies on. Review it against
  your deployed policies before applying.
- The migration assumes an `on_auth_user_created` trigger already inserts the
  `profiles` row (copying `full_name` / `phone` from sign-up metadata).
