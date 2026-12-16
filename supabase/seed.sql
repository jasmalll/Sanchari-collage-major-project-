-- Sanchari seed data (idempotent: safe to run repeatedly).
-- All rows use fixed UUIDs + ON CONFLICT DO NOTHING. For DEVELOPMENT / STAGING only.
-- Creates one organizer account (no password; it cannot sign in) that owns the
-- sample trips. Table/column names follow supabase/SCHEMA_ASSUMPTIONS.md.

begin;

insert into auth.users (instance_id, id, aud, role, email, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '5eed0000-0000-4000-8000-000000000001', 'authenticated', 'authenticated',
        'seed-organizer@sanchari.invalid', now(), now())
on conflict do nothing;

insert into public.profiles (id, full_name, email, role, status)
values ('5eed0000-0000-4000-8000-000000000001', 'Sanchari Demo Tours', 'seed-organizer@sanchari.invalid', 'organizer', 'active')
on conflict (id) do nothing;

insert into public.organizer_profiles (id, user_id, business_name, description, city, state, verification_status, commission_rate)
values ('5eed0000-0000-4000-8000-000000000002', '5eed0000-0000-4000-8000-000000000001', 'Sanchari Demo Tours',
        'Seed organizer for development and QA.', 'Kochi', 'Kerala', 'approved', 10)
on conflict do nothing;

insert into public.trips (id, organizer_id, title, slug, description, destination, category, duration_days, duration_nights, base_price, currency, status)
values
  ('5eed0000-0000-4000-8000-000000000101', '5eed0000-0000-4000-8000-000000000002', 'Munnar Tea Trails & Misty Hills', 'munnar-tea-trails', 'Wake up among rolling tea estates, walk misty ridgelines and spot Nilgiri tahr at Eravikulam.', 'Munnar', 'Hill Station', 3, 2, 12500, 'INR', 'approved'),
  ('5eed0000-0000-4000-8000-000000000102', '5eed0000-0000-4000-8000-000000000002', 'Wayanad Wildlife & Waterfalls', 'wayanad-wildlife-waterfalls', 'Forest safaris, Edakkal caves and the cool spray of Soochipara falls in the Western Ghats.', 'Wayanad', 'Nature', 3, 2, 9800, 'INR', 'approved'),
  ('5eed0000-0000-4000-8000-000000000103', '5eed0000-0000-4000-8000-000000000002', 'Leh-Ladakh High Passes Expedition', 'leh-ladakh-high-passes', 'Cross Khardung La, camp beside Pangong Tso and explore Nubra Valley monasteries.', 'Leh', 'Adventure', 7, 6, 32500, 'INR', 'approved'),
  ('5eed0000-0000-4000-8000-000000000104', '5eed0000-0000-4000-8000-000000000002', 'Hampi Heritage Weekender', 'hampi-heritage-weekender', 'Cycle through boulder-strewn ruins of the Vijayanagara empire and watch sunset from Matanga Hill.', 'Hampi', 'Heritage', 2, 1, 8900, 'INR', 'approved')
on conflict do nothing;

insert into public.trip_itinerary_items (id, trip_id, day_number, title, description, location, sort_order)
values
  ('5eed0000-0000-4000-8000-000000001001', '5eed0000-0000-4000-8000-000000000101', 1, 'Arrival & Tea Estates', 'Reach Munnar, check in and walk a working tea estate with a tasting.', 'Munnar', 1),
  ('5eed0000-0000-4000-8000-000000001002', '5eed0000-0000-4000-8000-000000000101', 2, 'Eravikulam & Mattupetty', 'Morning at Eravikulam, afternoon boating at Mattupetty Dam.', 'Eravikulam', 2),
  ('5eed0000-0000-4000-8000-000000001003', '5eed0000-0000-4000-8000-000000000101', 3, 'Viewpoints & Departure', 'Top Station sunrise, breakfast and drop to Kochi.', 'Top Station', 3),
  ('5eed0000-0000-4000-8000-000000001004', '5eed0000-0000-4000-8000-000000000102', 1, 'Edakkal Caves', 'Arrive Kalpetta and trek to the Edakkal caves.', 'Ambalavayal', 1),
  ('5eed0000-0000-4000-8000-000000001005', '5eed0000-0000-4000-8000-000000000102', 2, 'Falls & Dam', 'Soochipara falls in the morning, Banasura Sagar by evening.', 'Meppadi', 2),
  ('5eed0000-0000-4000-8000-000000001006', '5eed0000-0000-4000-8000-000000000102', 3, 'Safari & Departure', 'Early forest jeep safari and return.', 'Muthanga', 3),
  ('5eed0000-0000-4000-8000-000000001007', '5eed0000-0000-4000-8000-000000000103', 1, 'Arrive Leh', 'Acclimatise, light local walk and briefing.', 'Leh', 1),
  ('5eed0000-0000-4000-8000-000000001008', '5eed0000-0000-4000-8000-000000000103', 2, 'Leh Monasteries', 'Thiksey, Hemis and Shey palace.', 'Leh', 2),
  ('5eed0000-0000-4000-8000-000000001009', '5eed0000-0000-4000-8000-000000000103', 3, 'Nubra via Khardung La', 'Cross Khardung La into Nubra Valley.', 'Nubra', 3),
  ('5eed0000-0000-4000-8000-000000001010', '5eed0000-0000-4000-8000-000000000103', 4, 'Nubra Valley', 'Sand dunes at Hunder and Diskit monastery.', 'Hunder', 4),
  ('5eed0000-0000-4000-8000-000000001011', '5eed0000-0000-4000-8000-000000000103', 5, 'To Pangong', 'Drive via Shyok to Pangong Tso.', 'Pangong Tso', 5),
  ('5eed0000-0000-4000-8000-000000001012', '5eed0000-0000-4000-8000-000000000103', 6, 'Pangong to Leh', 'Sunrise at the lake, return via Chang La.', 'Leh', 6),
  ('5eed0000-0000-4000-8000-000000001013', '5eed0000-0000-4000-8000-000000000103', 7, 'Departure', 'Transfer to Leh airport.', 'Leh', 7),
  ('5eed0000-0000-4000-8000-000000001014', '5eed0000-0000-4000-8000-000000000104', 1, 'Sacred Centre', 'Virupaksha Temple, Hampi Bazaar and Vittala Temple by cycle.', 'Hampi', 1),
  ('5eed0000-0000-4000-8000-000000001015', '5eed0000-0000-4000-8000-000000000104', 2, 'Sunrise & Departure', 'Matanga Hill sunrise and coracle ride before departure.', 'Matanga Hill', 2)
on conflict do nothing;

insert into public.trip_facilities (id, trip_id, name, icon, is_included)
values
  ('5eed0000-0000-4000-8000-000000002001', '5eed0000-0000-4000-8000-000000000101', 'Homestay accommodation', 'bed', true),
  ('5eed0000-0000-4000-8000-000000002002', '5eed0000-0000-4000-8000-000000000101', 'Breakfast & dinner', 'restaurant', true),
  ('5eed0000-0000-4000-8000-000000002003', '5eed0000-0000-4000-8000-000000000101', 'Local guide', 'person', true),
  ('5eed0000-0000-4000-8000-000000002004', '5eed0000-0000-4000-8000-000000000101', 'Airport transfers', 'airport_shuttle', false),
  ('5eed0000-0000-4000-8000-000000002005', '5eed0000-0000-4000-8000-000000000102', 'Resort stay', 'hotel', true),
  ('5eed0000-0000-4000-8000-000000002006', '5eed0000-0000-4000-8000-000000000102', 'Breakfast', 'free_breakfast', true),
  ('5eed0000-0000-4000-8000-000000002007', '5eed0000-0000-4000-8000-000000000102', 'Jeep safari', 'directions_car', true),
  ('5eed0000-0000-4000-8000-000000002008', '5eed0000-0000-4000-8000-000000000102', 'Lunch', 'restaurant', false),
  ('5eed0000-0000-4000-8000-000000002009', '5eed0000-0000-4000-8000-000000000103', 'Hotels & camps', 'cabin', true),
  ('5eed0000-0000-4000-8000-000000002010', '5eed0000-0000-4000-8000-000000000103', 'All meals', 'restaurant', true),
  ('5eed0000-0000-4000-8000-000000002011', '5eed0000-0000-4000-8000-000000000103', 'Inner Line permits', 'badge', true),
  ('5eed0000-0000-4000-8000-000000002012', '5eed0000-0000-4000-8000-000000000103', 'Oxygen backup', 'medical_services', true),
  ('5eed0000-0000-4000-8000-000000002013', '5eed0000-0000-4000-8000-000000000104', 'Heritage stay', 'hotel', true),
  ('5eed0000-0000-4000-8000-000000002014', '5eed0000-0000-4000-8000-000000000104', 'Breakfast', 'free_breakfast', true),
  ('5eed0000-0000-4000-8000-000000002015', '5eed0000-0000-4000-8000-000000000104', 'Guide & cycle hire', 'pedal_bike', true),
  ('5eed0000-0000-4000-8000-000000002016', '5eed0000-0000-4000-8000-000000000104', 'Dinner', 'restaurant', false)
on conflict do nothing;

-- Departure dates are relative to the first time the seed runs.
insert into public.trip_departures (id, trip_id, start_date, end_date, total_seats, booked_seats, price_per_seat, status)
values
  ('5eed0000-0000-4000-8000-000000003001', '5eed0000-0000-4000-8000-000000000101', current_date + 30, current_date + 32, 20, 0, 12500, 'open'),
  ('5eed0000-0000-4000-8000-000000003002', '5eed0000-0000-4000-8000-000000000101', current_date + 60, current_date + 62, 20, 0, 12500, 'open'),
  ('5eed0000-0000-4000-8000-000000003003', '5eed0000-0000-4000-8000-000000000102', current_date + 30, current_date + 32, 20, 0, 9800, 'open'),
  ('5eed0000-0000-4000-8000-000000003004', '5eed0000-0000-4000-8000-000000000102', current_date + 60, current_date + 62, 20, 0, 9800, 'open'),
  ('5eed0000-0000-4000-8000-000000003005', '5eed0000-0000-4000-8000-000000000103', current_date + 30, current_date + 36, 20, 0, 32500, 'open'),
  ('5eed0000-0000-4000-8000-000000003006', '5eed0000-0000-4000-8000-000000000103', current_date + 60, current_date + 66, 20, 0, 32500, 'open'),
  ('5eed0000-0000-4000-8000-000000003007', '5eed0000-0000-4000-8000-000000000104', current_date + 30, current_date + 31, 20, 0, 8900, 'open'),
  ('5eed0000-0000-4000-8000-000000003008', '5eed0000-0000-4000-8000-000000000104', current_date + 60, current_date + 61, 20, 0, 8900, 'open')
on conflict do nothing;

insert into public.coupons (id, code, description, discount_type, discount_value, max_discount, min_order_amount, valid_from, valid_until, usage_limit, used_count, is_active)
values ('5eed0000-0000-4000-8000-000000004001', 'SANCHARI10', '10% off your first Sanchari trip (max ₹1,500)', 'percent', 10, 1500, 5000,
        now(), now() + interval '1 year', 1000, 0, true)
on conflict do nothing;

commit;
