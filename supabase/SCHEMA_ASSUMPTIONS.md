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
| TripImage | `trip_images` | id, trip_id, storage_path, is_cover, sort_order, created_at (verified against the live DB; there is **no** `image_url` or `alt_text` column; URLs are built from `storage_path` via the public `trip-images` bucket) |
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

- The profile table is `profiles` (earlier phases assumed `user_profiles`).
- `OrganizerProfile` uses `support_email`, `support_phone` and `verification_remarks`.
- Phase 5 adds no migration: it relies on the already-deployed
  `0001_initial_schema.sql`, `0002_functions_and_rpcs.sql` and
  `0003_rls_and_storage.sql` (the `organizer-documents` bucket, owner-folder
  storage policies, and role/status protection must exist there).
