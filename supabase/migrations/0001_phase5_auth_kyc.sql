-- Phase 5: authentication, profile self-service and organizer KYC.
-- Idempotent and defensive: the baseline schema was applied outside this repo
-- (see supabase/SCHEMA_ASSUMPTIONS.md), so every statement tolerates re-runs.

begin;

-- 1. Organizer KYC columns used by the app ----------------------------------
alter table public.organizer_profiles add column if not exists support_email text;
alter table public.organizer_profiles add column if not exists support_phone text;
alter table public.organizer_profiles add column if not exists verification_remarks text;

-- 2. Private bucket for KYC documents ---------------------------------------
insert into storage.buckets (id, name, public)
values ('organizer-documents', 'organizer-documents', false)
on conflict (id) do update set public = false;

-- Owner may upload/read/delete only inside their own `<user_id>/` folder.
drop policy if exists organizer_docs_owner_insert on storage.objects;
create policy organizer_docs_owner_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'organizer-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists organizer_docs_owner_select on storage.objects;
create policy organizer_docs_owner_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'organizer-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

drop policy if exists organizer_docs_owner_delete on storage.objects;
create policy organizer_docs_owner_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'organizer-documents'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- 3. Profiles: users may edit only name / phone / avatar --------------------
alter table public.profiles enable row level security;

drop policy if exists profiles_select_own on public.profiles;
create policy profiles_select_own on public.profiles
  for select to authenticated using (id = auth.uid());

drop policy if exists profiles_update_own on public.profiles;
create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = auth.uid())
  with check (id = auth.uid());

create or replace function public.guard_profile_privileged_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  -- Service role / SQL editor (no JWT subject) and admins may change anything.
  if auth.uid() is null or exists (
    select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'
  ) then
    return new;
  end if;
  if new.role is distinct from old.role
     or new.status is distinct from old.status
     or new.id is distinct from old.id then
    raise exception 'role, status and id cannot be changed by the account owner'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists guard_profile_privileged_columns on public.profiles;
create trigger guard_profile_privileged_columns
  before update on public.profiles
  for each row execute function public.guard_profile_privileged_columns();

-- 4. Organizer profiles: owner may apply and edit, never self-approve -------
alter table public.organizer_profiles enable row level security;

drop policy if exists organizer_profiles_select_own on public.organizer_profiles;
create policy organizer_profiles_select_own on public.organizer_profiles
  for select to authenticated using (user_id = auth.uid());

drop policy if exists organizer_profiles_insert_own on public.organizer_profiles;
create policy organizer_profiles_insert_own on public.organizer_profiles
  for insert to authenticated
  with check (user_id = auth.uid() and verification_status = 'pending');

drop policy if exists organizer_profiles_update_own on public.organizer_profiles;
create policy organizer_profiles_update_own on public.organizer_profiles
  for update to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create or replace function public.guard_organizer_privileged_columns()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null or exists (
    select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'
  ) then
    return new;
  end if;
  if new.commission_rate is distinct from old.commission_rate
     or new.verification_remarks is distinct from old.verification_remarks
     or new.user_id is distinct from old.user_id then
    raise exception 'commission and review fields are admin-only'
      using errcode = '42501';
  end if;
  -- Owners may only move rejected -> pending (resubmission).
  if new.verification_status is distinct from old.verification_status
     and not (old.verification_status = 'rejected' and new.verification_status = 'pending') then
    raise exception 'verification status can only be changed by an admin'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

drop trigger if exists guard_organizer_privileged_columns on public.organizer_profiles;
create trigger guard_organizer_privileged_columns
  before update on public.organizer_profiles
  for each row execute function public.guard_organizer_privileged_columns();

-- 5. Organizer documents: owner inserts/reads metadata for own organizer ----
alter table public.organizer_documents enable row level security;

drop policy if exists organizer_documents_select_own on public.organizer_documents;
create policy organizer_documents_select_own on public.organizer_documents
  for select to authenticated
  using (exists (
    select 1 from public.organizer_profiles o
    where o.id = organizer_documents.organizer_id and o.user_id = auth.uid()
  ));

drop policy if exists organizer_documents_insert_own on public.organizer_documents;
create policy organizer_documents_insert_own on public.organizer_documents
  for insert to authenticated
  with check (
    status = 'pending'
    and exists (
      select 1 from public.organizer_profiles o
      where o.id = organizer_documents.organizer_id and o.user_id = auth.uid()
    )
  );

-- 6. Realtime for live suspension / verification updates --------------------
do $$
begin
  begin
    alter publication supabase_realtime add table public.profiles;
  exception when duplicate_object then null;
  end;
  begin
    alter publication supabase_realtime add table public.organizer_profiles;
  exception when duplicate_object then null;
  end;
end $$;

commit;
