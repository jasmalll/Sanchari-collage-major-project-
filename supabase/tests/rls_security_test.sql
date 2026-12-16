-- RLS security assertions for Sanchari.
--
-- Run against a NON-PRODUCTION database (local `supabase start`, or a branch):
--   psql "$DB_URL" -v ON_ERROR_STOP=1 -f supabase/tests/rls_security_test.sql
--
-- Everything runs in one transaction that is rolled back at the end, so no
-- test data persists. Any failed assertion raises an exception and aborts.
-- Table/column names follow supabase/SCHEMA_ASSUMPTIONS.md - adjust there first
-- if your deployed schema differs.

begin;

-- ---------------------------------------------------------------- fixtures --
-- Fixed UUIDs make failures easy to trace.
--   traveler1 = ...0001   traveler2 = ...0002   suspended traveler = ...0003
--   organizer A user = ...00a1   organizer B user = ...00b1
do $$
declare
  u record;
begin
  for u in
    select * from (values
      ('00000000-0000-4000-8000-000000000001'::uuid, 'rls-traveler1@test.invalid', 'traveler', 'active'),
      ('00000000-0000-4000-8000-000000000002'::uuid, 'rls-traveler2@test.invalid', 'traveler', 'active'),
      ('00000000-0000-4000-8000-000000000003'::uuid, 'rls-suspended@test.invalid', 'traveler', 'suspended'),
      ('00000000-0000-4000-8000-0000000000a1'::uuid, 'rls-orga@test.invalid',      'organizer', 'active'),
      ('00000000-0000-4000-8000-0000000000b1'::uuid, 'rls-orgb@test.invalid',      'organizer', 'active')
    ) as t(id, email, role, status)
  loop
    insert into auth.users (instance_id, id, aud, role, email, created_at, updated_at)
    values ('00000000-0000-0000-0000-000000000000', u.id, 'authenticated',
            'authenticated', u.email, now(), now())
    on conflict (id) do nothing;

    insert into public.user_profiles (id, email, role, status)
    values (u.id, u.email, u.role, u.status)
    on conflict (id) do update set role = excluded.role, status = excluded.status;
  end loop;

  insert into public.organizer_profiles (id, user_id, business_name, verification_status)
  values
    ('00000000-0000-4000-8000-00000000a0a0', '00000000-0000-4000-8000-0000000000a1', 'RLS Org A', 'approved'),
    ('00000000-0000-4000-8000-00000000b0b0', '00000000-0000-4000-8000-0000000000b1', 'RLS Org B', 'approved');

  insert into public.trips (id, organizer_id, title, destination, base_price, status)
  values
    ('00000000-0000-4000-8000-0000000a7001', '00000000-0000-4000-8000-00000000a0a0', 'RLS Trip A', 'Munnar', 10000, 'draft'),
    ('00000000-0000-4000-8000-0000000b7001', '00000000-0000-4000-8000-00000000b0b0', 'RLS Trip B', 'Hampi',   9000, 'draft');

  insert into public.trip_departures (id, trip_id, departure_date, total_seats, available_seats, status)
  values
    ('00000000-0000-4000-8000-0000000a0d01', '00000000-0000-4000-8000-0000000a7001', current_date + 30, 10, 10, 'open'),
    ('00000000-0000-4000-8000-0000000b0d01', '00000000-0000-4000-8000-0000000b7001', current_date + 30, 10, 10, 'open');

  insert into public.bookings (id, traveler_id, trip_id, departure_id, status, seats,
                               subtotal, discount_amount, tax_amount, total_amount)
  values
    ('00000000-0000-4000-8000-00000000b001', '00000000-0000-4000-8000-000000000001',
     '00000000-0000-4000-8000-0000000a7001', '00000000-0000-4000-8000-0000000a0d01', 'pending', 1, 10000, 0, 500, 10500),
    ('00000000-0000-4000-8000-00000000b002', '00000000-0000-4000-8000-000000000002',
     '00000000-0000-4000-8000-0000000b7001', '00000000-0000-4000-8000-0000000b0d01', 'pending', 1, 9000, 0, 450, 9450),
    ('00000000-0000-4000-8000-00000000b003', '00000000-0000-4000-8000-000000000003',
     '00000000-0000-4000-8000-0000000a7001', '00000000-0000-4000-8000-0000000a0d01', 'pending', 1, 10000, 0, 500, 10500);
end $$;

-- ------------------------------------------- 1. cross-user booking isolation --
do $$
declare n int;
begin
  perform set_config('request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
  execute 'set local role authenticated';

  select count(*) into n from public.bookings
   where id = '00000000-0000-4000-8000-00000000b002';
  if n <> 0 then
    raise exception 'FAIL: traveler1 can read traveler2''s booking';
  end if;

  select count(*) into n from public.bookings
   where id = '00000000-0000-4000-8000-00000000b001';
  if n <> 1 then
    raise exception 'FAIL: traveler1 cannot read their own booking';
  end if;

  update public.bookings set status = 'cancelled'
   where id = '00000000-0000-4000-8000-00000000b002';
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL: traveler1 updated traveler2''s booking';
  end if;

  execute 'reset role';
  raise notice 'PASS: cross-user booking isolation';
end $$;

-- ----------------------------------------- 2. cross-organizer trip isolation --
do $$
declare n int; blocked boolean := false;
begin
  perform set_config('request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-0000000000a1', true);
  execute 'set local role authenticated';

  -- B's trip is a draft, so organizer A must not see it.
  select count(*) into n from public.trips
   where id = '00000000-0000-4000-8000-0000000b7001';
  if n <> 0 then
    raise exception 'FAIL: organizer A can read organizer B''s draft trip';
  end if;

  update public.trips set title = 'hijacked'
   where id = '00000000-0000-4000-8000-0000000b7001';
  get diagnostics n = row_count;
  if n <> 0 then
    raise exception 'FAIL: organizer A updated organizer B''s trip';
  end if;

  begin
    insert into public.trips (organizer_id, title, destination, base_price, status)
    values ('00000000-0000-4000-8000-00000000b0b0', 'planted', 'Leh', 1, 'draft');
  exception when others then
    blocked := true;
  end;
  if not blocked then
    raise exception 'FAIL: organizer A inserted a trip under organizer B';
  end if;

  -- A must not see bookings for B's trips.
  select count(*) into n from public.bookings
   where trip_id = '00000000-0000-4000-8000-0000000b7001';
  if n <> 0 then
    raise exception 'FAIL: organizer A can read bookings of organizer B''s trip';
  end if;

  execute 'reset role';
  raise notice 'PASS: cross-organizer trip isolation';
end $$;

-- ------------------------------------------- 3. role escalation prevention --
do $$
declare r text; v text;
begin
  perform set_config('request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-000000000001","role":"authenticated"}', true);
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
  execute 'set local role authenticated';

  -- Either raises or silently affects nothing; both are acceptable.
  begin
    update public.user_profiles set role = 'admin'
     where id = '00000000-0000-4000-8000-000000000001';
  exception when others then null;
  end;

  begin
    update public.user_profiles set status = 'active', role = 'organizer'
     where id = '00000000-0000-4000-8000-000000000001';
  exception when others then null;
  end;
  execute 'reset role';

  select role into r from public.user_profiles
   where id = '00000000-0000-4000-8000-000000000001';
  if r <> 'traveler' then
    raise exception 'FAIL: traveler escalated own role to %', r;
  end if;

  -- An organizer must not be able to self-approve verification.
  perform set_config('request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-0000000000a1', true);
  execute 'set local role authenticated';
  begin
    update public.organizer_profiles set verification_status = 'approved', commission_rate = 0
     where user_id = '00000000-0000-4000-8000-0000000000a1';
  exception when others then null;
  end;
  begin
    update public.organizer_profiles set verification_status = 'pending'
     where id = '00000000-0000-4000-8000-00000000a0a0';
  exception when others then null;
  end;
  execute 'reset role';

  -- Organizer A was seeded 'approved'; a self-edit of the status must not stick.
  select verification_status into v from public.organizer_profiles
   where id = '00000000-0000-4000-8000-00000000a0a0';
  if v <> 'approved' then
    raise exception 'FAIL: organizer changed own verification_status to %', v;
  end if;

  raise notice 'PASS: role escalation prevention';
end $$;

-- ------------------------------------------------ 4. suspended account block --
do $$
declare n int; blocked boolean := false;
begin
  perform set_config('request.jwt.claims',
    '{"sub":"00000000-0000-4000-8000-000000000003","role":"authenticated"}', true);
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000003', true);
  execute 'set local role authenticated';

  select count(*) into n from public.bookings
   where traveler_id = '00000000-0000-4000-8000-000000000003';
  if n <> 0 then
    raise exception 'FAIL: suspended user can still read their bookings';
  end if;

  begin
    insert into public.bookings (traveler_id, trip_id, departure_id, status, seats,
                                 subtotal, discount_amount, tax_amount, total_amount)
    values ('00000000-0000-4000-8000-000000000003',
            '00000000-0000-4000-8000-0000000a7001',
            '00000000-0000-4000-8000-0000000a0d01', 'pending', 1, 10000, 0, 500, 10500);
  exception when others then
    blocked := true;
  end;
  if not blocked then
    raise exception 'FAIL: suspended user created a booking';
  end if;

  execute 'reset role';
  raise notice 'PASS: suspended account blocking';
end $$;

do $$ begin raise notice 'ALL RLS SECURITY TESTS PASSED'; end $$;

rollback;
