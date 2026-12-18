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

Cover images come from `trip_images.storage_path` through the public `trip-images` bucket. Both booking queries already embed `trip_images(*)`, so no query change was needed. The live `public.trip_images` columns are verified (see Pass 3, item 1): there is no `image_url` column.

Tests added or updated:

- `packages/core/test/booking_cover_test.dart`
- `packages/ui_kit/test/media_banner_test.dart`
- `apps/mobile/test/booking_detail_polish_test.dart` (rail, icons, travelers, price, pay bar, expiry lockout, cover fallback)
- `apps/mobile/test/payment_screen_test.dart` (receipt, banner, retry, expired, dark mode)
- `apps/mobile/test/booking_history_screen_test.dart` (thumbnail fallback)
- `apps/mobile/test/theme_persistence_test.dart` (save, load, restart)

### Pass 3 (Animation helpers, skeletons, remaining Traveler screens, `trip_images` alignment)

Status: code and tests written. **Not yet verified:** the Flutter SDK was not available where this pass was authored, so `flutter analyze` and `flutter test` have not been run. Run both in `packages/core`, `packages/ui_kit` and `apps/mobile` (CI fails on any analyzer info) before merging, and fix anything they report.

| Item | Status | Where |
| --- | --- | --- |
| `trip_images` matches the live schema (`id`, `trip_id`, `storage_path`, `is_cover`, `sort_order`, `created_at`) | Done | `TripImage` (dropped `image_url` and `alt_text`), `resolveTripCoverUrl`, new `resolveStorageUrl`, `TripRepository.imageUrl`, `SCHEMA_ASSUMPTIONS.md` |
| Full `https://` values in `storage_path` pass through; blank or missing gives `null`; legacy `image_url` is read only when a row has no `storage_path` | Done | `packages/core/lib/traveler/trip_cover.dart` (now exported from `sanchari_core`) |
| Staggered fade + slide entrance, reduced-motion aware | Done | `SanchariFadeSlideIn` (+ `.stagger`) in `packages/ui_kit/lib/motion/motion.dart` |
| Tabular count-up number text, instant under reduced motion | Done | `SanchariCountUpText` (same file); available for totals and metrics, not yet wired into a screen |
| Shimmer + skeletons shaped like the real content, light/dark tones | Done | `SanchariShimmer`, `SanchariSkeletonBox`, `SanchariTripCardSkeleton`, `SanchariTileSkeleton`, `SanchariDetailSkeleton`, `SanchariProfileSkeleton`; `SanchariShimmerSkeleton` gained `.tripCards`, `.tiles`, `.detail`, `.profile` and no longer overflows |
| Home, Explore, Trip Detail, Wishlist, Notifications, Profile polish | Done | `apps/mobile/lib/screens`, `widgets/trip_card.dart`, `widgets/trip_detail_widgets.dart`, `widgets/async_states.dart` |
| Offline vs error panels with Retry on those screens | Done | `LoadFailure` |
| Light-mode secondary text contrast raised to 4.5:1 | Done | `AppColors.muted` |
| Tests | Done | see below |

Screen notes:

- Trip cards: shared `SanchariSurfaceCard` press state, `SanchariCoverImage` fallback, rating pill, tabular `₹` price, 2-line titles, 48dp heart with a selected state.
- Explore: active-filter badge on the filter button, removable filter chips, "Clear filters" on an empty result, pull to refresh, tabular result count, min/max price swap when reversed.
- Trip detail: skeleton, photo counter, rating and price summary, organizer line, tabular dates, seats and prices, sticky price + Book Now bar, hint when no seats are open.
- Notifications: card rows with type icon, unread tint, tabular timestamp, whole-row semantics with a "Mark as read" hint; marking read no longer flashes the skeleton.
- Wishlist: pull to refresh, tabular saved count. Profile: sectioned layout, dark-mode header, profile skeleton.
- Wide screens: list screens use a centered column (max 640dp; Profile 560dp).
- Not changed: auth entry screens (no clear inconsistency found), booking and payment flows, router guards, migrations, workflows, `AndroidManifest.xml`.

Tests added or updated:

- `packages/core/test/trip_cover_test.dart` (new: `storage_path` resolution, full URLs, blank paths, `TripImage` live columns, filter helpers)
- `packages/core/test/booking_cover_test.dart` (no longer expects `image_url` to win)
- `packages/ui_kit/test/motion_skeleton_test.dart` (new: entrance, count-up, reduced motion, skeleton shapes and tones, contrast tokens)
- `apps/mobile/test/traveler_polish_test.dart` (new: loading skeletons, error/offline retry, trip card, filters, detail, notifications, profile, reduced motion, dark mode, narrow and wide layouts)
- `apps/mobile/test/booking_detail_polish_test.dart` and `booking_history_screen_test.dart` (cover-fallback tests now use a `storage_path` URL)

### Next: Phase 5 and 6 audit

See `PHASE5_NOTES.md` for the known limits. Audit these first:

- Email verification and password reset (deep links and redirect URLs)
- Persisted "onboarding seen" flag
- Organizer registration and KYC document submission
- Reviews and organizer responses
- Notification preferences
- Wishlist, search, filter and pagination edge cases on a real device
- Organizer and admin dashboards (currently placeholders)
