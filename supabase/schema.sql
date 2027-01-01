-- Tripline schema, written from the queries in lib/ and the admin dashboard.
-- Run in Supabase > SQL Editor on a NEW project. If you already have live
-- tables, compare first (supabase db dump): "if not exists" will not alter them.

create table if not exists public.profiles (
  id uuid primary key references auth.users on delete cascade,
  full_name text,
  bio text,
  avatar_url text,
  home_country text,
  referral_code text unique default substr(md5(gen_random_uuid()::text), 1, 8),
  is_admin boolean not null default false,
  deletion_requested_at timestamptz,
  updated_at timestamptz default now()
);

create table if not exists public.destinations (
  id text primary key default gen_random_uuid()::text,
  name text not null,
  country text not null default '',
  city text not null default '',
  category text not null default 'City',
  image_url text,
  "isAsset" boolean not null default false,
  description text not null default '',
  rating numeric not null default 0,
  tags text[] not null default '{}',
  highlights text[] not null default '{}',
  best_time text not null default '',
  avg_budget text not null default '',
  latitude double precision,
  longitude double precision
);

create table if not exists public.favorites (
  user_id uuid not null references auth.users on delete cascade,
  dest_id text not null,
  dest_data jsonb not null,
  primary key (user_id, dest_id)
);

create table if not exists public.trips (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  title text not null,
  start_date timestamptz,
  end_date timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.trip_items (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips on delete cascade,
  dest_id text not null,
  dest_data jsonb not null,
  position int not null default 0
);

create table if not exists public.trip_expenses (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips on delete cascade,
  paid_by uuid not null references auth.users on delete cascade,
  category text not null,
  amount numeric not null check (amount >= 0),
  description text,
  created_at timestamptz not null default now()
);

create table if not exists public.trip_journal_entries (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips on delete cascade,
  dest_id text,
  note text,
  photo_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.reviews (
  id uuid primary key default gen_random_uuid(),
  dest_id text not null,
  user_id uuid not null references auth.users on delete cascade,
  user_name text,
  rating numeric not null check (rating between 0 and 5),
  comment text,
  created_at timestamptz not null default now()
);

create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users on delete cascade,
  reported_review_id uuid references public.reviews on delete cascade,
  reason text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.hidden_gems (
  id uuid primary key default gen_random_uuid(),
  submitted_by uuid not null references auth.users on delete cascade,
  near_dest_id text not null,
  name text not null,
  description text,
  latitude double precision,
  longitude double precision,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  upvotes int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.destination_questions (
  id uuid primary key default gen_random_uuid(),
  dest_id text not null,
  asked_by uuid not null references auth.users on delete cascade,
  question text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.destination_answers (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.destination_questions on delete cascade,
  answered_by uuid not null references auth.users on delete cascade,
  answer text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.trip_buddy_listings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users on delete cascade,
  dest_id text not null,
  travel_start date not null,
  travel_end date not null,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists public.referrals (
  id uuid primary key default gen_random_uuid(),
  referrer_id uuid not null references auth.users on delete cascade,
  referred_user_id uuid not null unique references auth.users on delete cascade,
  created_at timestamptz not null default now(),
  check (referrer_id <> referred_user_id)
);

create table if not exists public.user_points (
  user_id uuid primary key references auth.users on delete cascade,
  points int not null default 0
);

create table if not exists public.admin_audit_log (
  id uuid primary key default gen_random_uuid(),
  admin_id uuid references auth.users on delete set null,
  action text not null,
  target_table text,
  target_id text,
  created_at timestamptz not null default now()
);

-- Helpers
create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as
$$ select coalesce((select is_admin from profiles where id = auth.uid()), false) $$;

create or replace function public.owns_trip(t uuid) returns boolean
language sql stable security definer set search_path = public as
$$ select exists (select 1 from trips where id = t and user_id = auth.uid()) $$;

-- Users can never grant themselves admin.
create or replace function public.lock_is_admin() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.is_admin() then
    new.is_admin := case when tg_op = 'UPDATE' then old.is_admin else false end;
  end if;
  return new;
end $$;
drop trigger if exists lock_is_admin on public.profiles;
create trigger lock_is_admin before insert or update on public.profiles
  for each row execute function public.lock_is_admin();

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into profiles (id, full_name) values (new.id, new.raw_user_meta_data->>'full_name')
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- Points are awarded only here, once per review, trip or referral.
create table if not exists public.point_events (
  user_id uuid not null references auth.users on delete cascade,
  reason text not null,
  ref text not null,
  primary key (user_id, reason, ref)
);
alter table public.point_events enable row level security;

create or replace function public.grant_points(p_user uuid, p_reason text, p_ref text, p_amount int) returns boolean
language plpgsql security definer set search_path = public as $$
begin
  insert into point_events values (p_user, p_reason, p_ref) on conflict do nothing;
  if not found then return false; end if;
  insert into user_points (user_id, points) values (p_user, p_amount)
  on conflict (user_id) do update set points = user_points.points + excluded.points;
  return true;
end $$;
revoke execute on function public.grant_points(uuid, text, text, int) from public, anon, authenticated;

create or replace function public.points_for_review() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform grant_points(new.user_id, 'review', new.dest_id, 20);
  return new;
end $$;
drop trigger if exists points_for_review on public.reviews;
create trigger points_for_review after insert on public.reviews
  for each row execute function public.points_for_review();

create or replace function public.points_for_referral() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform grant_points(new.referrer_id, 'referral', new.referred_user_id::text, 100);
  return new;
end $$;
drop trigger if exists points_for_referral on public.referrals;
create trigger points_for_referral after insert on public.referrals
  for each row execute function public.points_for_referral();

-- A trip counts once, only for its owner, and only after it has ended.
create or replace function public.complete_trip(p_trip uuid) returns boolean
language plpgsql security definer set search_path = public as $$
begin
  if not exists (select 1 from trips where id = p_trip and user_id = auth.uid() and end_date <= now()) then
    return false;
  end if;
  return grant_points(auth.uid(), 'trip', p_trip::text, 50);
end $$;

-- Row Level Security
do $$
declare t text;
begin
  foreach t in array array['profiles','destinations','favorites','trips','trip_items','trip_expenses',
    'trip_journal_entries','reviews','reports','hidden_gems','destination_questions',
    'destination_answers','trip_buddy_listings','referrals','user_points','admin_audit_log']
  loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- profiles: readable by signed-in users (referral code lookup), writable by owner
create policy p_read on public.profiles for select to authenticated using (true);
create policy p_insert on public.profiles for insert to authenticated with check (id = auth.uid());
create policy p_update on public.profiles for update to authenticated using (id = auth.uid() or public.is_admin());

create policy d_read on public.destinations for select using (true);
create policy d_admin on public.destinations for all to authenticated using (public.is_admin()) with check (public.is_admin());

create policy f_own on public.favorites for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy t_own on public.trips for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy t_admin on public.trips for select to authenticated using (public.is_admin());
create policy ti_own on public.trip_items for all to authenticated using (public.owns_trip(trip_id)) with check (public.owns_trip(trip_id));
create policy te_own on public.trip_expenses for all to authenticated using (public.owns_trip(trip_id)) with check (public.owns_trip(trip_id) and paid_by = auth.uid());
create policy tj_own on public.trip_journal_entries for all to authenticated using (public.owns_trip(trip_id)) with check (public.owns_trip(trip_id));

create policy r_read on public.reviews for select using (true);
create policy r_insert on public.reviews for insert to authenticated with check (user_id = auth.uid());
create policy r_delete on public.reviews for delete to authenticated using (user_id = auth.uid() or public.is_admin());

create policy rp_insert on public.reports for insert to authenticated with check (reporter_id = auth.uid());
create policy rp_admin_read on public.reports for select to authenticated using (public.is_admin());
create policy rp_admin_delete on public.reports for delete to authenticated using (public.is_admin());

create policy g_read on public.hidden_gems for select using (status = 'approved' or submitted_by = auth.uid() or public.is_admin());
create policy g_insert on public.hidden_gems for insert to authenticated with check (submitted_by = auth.uid() and status = 'pending' and upvotes = 0);
create policy g_admin on public.hidden_gems for update to authenticated using (public.is_admin());

create policy q_read on public.destination_questions for select using (true);
create policy q_insert on public.destination_questions for insert to authenticated with check (asked_by = auth.uid());
create policy a_read on public.destination_answers for select using (true);
create policy a_insert on public.destination_answers for insert to authenticated with check (answered_by = auth.uid());

create policy b_read on public.trip_buddy_listings for select to authenticated using (true);
create policy b_insert on public.trip_buddy_listings for insert to authenticated with check (user_id = auth.uid());
create policy b_delete on public.trip_buddy_listings for delete to authenticated using (user_id = auth.uid() or public.is_admin());

create policy rf_insert on public.referrals for insert to authenticated with check (referred_user_id = auth.uid());
create policy rf_read on public.referrals for select to authenticated using (referrer_id = auth.uid() or referred_user_id = auth.uid());
create policy up_read on public.user_points for select to authenticated using (user_id = auth.uid());

create policy al_insert on public.admin_audit_log for insert to authenticated with check (public.is_admin() and admin_id = auth.uid());
create policy al_read on public.admin_audit_log for select to authenticated using (public.is_admin());

-- Make yourself admin (run once, in the SQL editor):
-- update public.profiles set is_admin = true where id = (select id from auth.users where email = 'you@example.com');
