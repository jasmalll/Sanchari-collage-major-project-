# Sanchari development progress

## Phase 4: UI polish

### Pass 2 (Booking details, payment receipt, cover thumbnails, theme persistence)

Status: code and tests written. Run `flutter analyze` and `flutter test` in each package before merging (the Flutter SDK was not available where this pass was authored, so nothing has been executed yet).

| Item | Status | Where |
| --- | --- | --- |
| Theme persistence (Light / Dark / System) | Done | `apps/mobile/lib/services/theme_store.dart`, `main.dart`; `ThemeModeNotifier.toggle` now goes through `set` |
| Cover thumbnails on My bookings cards | Done | `BookingSummaryItem.coverImageUrl`, `SanchariCoverImage`, `booking_history_screen.dart` |
| Hero cover on Booking details | Done | `BookingHeroCard` |
| Vertical status rail | Done | `BookingTimelineCard` (`timeline-rail-N` keys) |
| Travelers: one card, hairline rows | Done | `BookingTravelersCard` |
| Price breakdown, tabular figures | Done | `BookingPriceCard` |
| Sticky Pay Now bar with live countdown | Done | `BookingPayBar` |
| Sandbox / Test Mode banner | Done | `SanchariInfoBanner` |
| Payment receipt card | Done | `PaymentReceiptCard` |
| Processing, declined and expired states | Done | `payment_screen.dart` |
| Tests | Done | see below |

Cover images use the columns already in `TripImage` and `supabase/SCHEMA_ASSUMPTIONS.md`: `trip_id`, `storage_path`, `image_url`, `sort_order`, `is_cover`. Both booking queries already embed `trip_images(*)`, so no query change was needed. The provided CSV lists only table and bucket names, not columns, so confirm them once in the SQL editor:

```sql
select column_name, data_type, is_nullable
from information_schema.columns
where table_schema = 'public' and table_name = 'trip_images'
order by ordinal_position;
```

If `image_url` is absent, remove that line from `TripImage` and `resolveTripCoverUrl`; `storage_path` then drives the URL through the public `trip-images` bucket.

Tests added or updated:

- `packages/core/test/booking_cover_test.dart`
- `packages/ui_kit/test/media_banner_test.dart`
- `apps/mobile/test/booking_detail_polish_test.dart` (rail, icons, travelers, price, pay bar, expiry lockout, cover fallback)
- `apps/mobile/test/payment_screen_test.dart` (receipt, banner, retry, expired, dark mode)
- `apps/mobile/test/booking_history_screen_test.dart` (thumbnail fallback)
- `apps/mobile/test/theme_persistence_test.dart` (save, load, restart)

### Pass 3 (remaining)

- Animation helpers (shared entrance, press and list-stagger helpers that respect reduced motion)
- Shimmer skeletons shaped like the real cards, replacing the generic list skeleton
- Polish for Home, Explore, Trip Detail, Wishlist, Notifications and Profile
- Reuse `SanchariCoverImage` and `SanchariInfoBanner` on those screens
