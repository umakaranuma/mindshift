-- MindShift backend schema (Supabase / Postgres).
-- Principle: store synced METADATA only. Raw per-app usage logs, app names,
-- scroll events and per-app minutes stay on the phone (BRD §7).
-- Every table has row level security; users can only touch their own rows.

create extension if not exists pgcrypto;

-- ------------------------------------------------------------------ profiles
create table public.profiles (
  id               uuid primary key references auth.users(id) on delete cascade,
  display_name     text,
  focus_areas      text[]  not null default '{}',   -- onboarding choices (incl. custom)
  main_drains      text[]  not null default '{}',
  language         text    not null default '',     -- '' = follow the phone; else a code such as en, es, hi
  theme_mode       text    not null default 'system' check (theme_mode in ('system','light','dark')),
  baseline_idx     smallint not null default 1,
  currency         text not null default 'USD',
  data_price_per_gb numeric(10,2) not null default 5,
  scroll_limit_min integer not null default 150,
  sleep_cutoff_min integer not null default 1350,   -- minutes after midnight (22:30)
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

-- -------------------------------------------------------------- resolutions
create table public.resolutions (
  id             uuid primary key default gen_random_uuid(),   -- generated on the phone
  user_id        uuid not null references auth.users(id) on delete cascade,
  title          text not null,
  emoji          text not null default '🎯',
  target         text not null default '',
  target_minutes integer not null default 60,
  cadence        text not null default 'daily' check (cadence in ('daily','weekdays','weekly')),
  target_days    integer not null default 30,
  distractors    text[] not null default '{}',   -- package ids chosen as distractors
  start_date     date not null,
  archived       boolean not null default false,
  updated_at     timestamptz not null default now(),
  deleted_at     timestamptz                      -- soft delete so other devices can sync it
);
create index on public.resolutions (user_id, updated_at);

create table public.check_ins (
  user_id       uuid not null references auth.users(id) on delete cascade,
  resolution_id uuid not null references public.resolutions(id) on delete cascade,
  day           date not null,
  updated_at    timestamptz not null default now(),
  primary key (resolution_id, day)
);

create table public.focus_sessions (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users(id) on delete cascade,
  resolution_id uuid references public.resolutions(id) on delete set null,
  day           date not null,
  minutes       integer not null check (minutes > 0),
  created_at    timestamptz not null default now()
);

-- Daily TOTALS only (no per-app breakdown). Powers history on a new phone and
-- circle progress. Written only when the user is signed in.
create table public.daily_summary (
  user_id        uuid not null references auth.users(id) on delete cascade,
  day            date not null,
  brain_score    smallint,
  total_min      integer,
  limited_min    integer,
  unlocks        integer,
  scrolls        integer,
  money_saved_est integer,
  habits_done    smallint,
  habits_due     smallint,
  updated_at     timestamptz not null default now(),
  primary key (user_id, day)
);

-- ------------------------------------------------------ plan / entitlements
-- Written ONLY by the RevenueCat webhook (Edge Function with service_role).
-- The app can read its own row but never change it.
create table public.subscriptions (
  user_id            uuid primary key references auth.users(id) on delete cascade,
  entitlement        text not null default 'free' check (entitlement in ('free','pro')),
  status             text not null default 'none'
                       check (status in ('none','trialing','active','grace','cancelled','expired')),
  product_id         text,
  store              text check (store in ('play_store','app_store','promotional')),
  trial_ends_at      timestamptz,
  current_period_end timestamptz,
  revenuecat_id      text,
  updated_at         timestamptz not null default now()
);

create or replace function public.is_pro(uid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce((
    select entitlement = 'pro'
       and status in ('trialing','active','grace','cancelled')
       and (current_period_end is null or current_period_end > now())
    from public.subscriptions where user_id = uid
  ), false);
$$;

-- Free plan: at most 3 active resolutions, enforced on the server too.
create or replace function public.enforce_free_limit() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.archived = false and new.deleted_at is null and not public.is_pro(new.user_id) then
    if (select count(*) from public.resolutions
         where user_id = new.user_id and archived = false and deleted_at is null
           and id <> new.id) >= 3 then
      raise exception 'free_plan_limit: upgrade to Pro for more than 3 active resolutions';
    end if;
  end if;
  return new;
end $$;

create trigger resolutions_free_limit
  before insert or update on public.resolutions
  for each row execute function public.enforce_free_limit();

-- ---------------------------------------------------- accountability circles
create table public.circles (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references auth.users(id) on delete cascade,
  name        text not null,
  invite_code text not null unique default encode(gen_random_bytes(4), 'hex'),
  created_at  timestamptz not null default now()
);

create table public.circle_members (
  circle_id uuid not null references public.circles(id) on delete cascade,
  user_id   uuid not null references auth.users(id) on delete cascade,
  nickname  text,
  joined_at timestamptz not null default now(),
  primary key (circle_id, user_id)
);

-- What a member chooses to share with their circle: percentages and streaks only.
create table public.circle_progress (
  circle_id      uuid not null references public.circles(id) on delete cascade,
  user_id        uuid not null references auth.users(id) on delete cascade,
  day            date not null,
  completion_pct smallint,
  streak_days    smallint,
  brain_state    text,
  primary key (circle_id, user_id, day)
);

create or replace function public.is_circle_member(cid uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.circle_members
                  where circle_id = cid and user_id = auth.uid());
$$;

-- --------------------------------------------------------------------- RLS
alter table public.profiles        enable row level security;
alter table public.resolutions     enable row level security;
alter table public.check_ins       enable row level security;
alter table public.focus_sessions  enable row level security;
alter table public.daily_summary   enable row level security;
alter table public.subscriptions   enable row level security;
alter table public.circles         enable row level security;
alter table public.circle_members  enable row level security;
alter table public.circle_progress enable row level security;

create policy own_profile      on public.profiles       for all using (id = auth.uid())      with check (id = auth.uid());
create policy own_resolutions  on public.resolutions    for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_check_ins    on public.check_ins      for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_focus        on public.focus_sessions for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy own_summary      on public.daily_summary  for all using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy read_own_sub     on public.subscriptions  for select using (user_id = auth.uid());
-- (no insert/update policy on subscriptions: only the service_role webhook writes it)

create policy circles_visible  on public.circles for select using (owner_id = auth.uid() or public.is_circle_member(id));
create policy circles_create   on public.circles for insert with check (owner_id = auth.uid());
create policy circles_manage   on public.circles for update using (owner_id = auth.uid());
create policy circles_remove   on public.circles for delete using (owner_id = auth.uid());

create policy members_visible  on public.circle_members for select using (public.is_circle_member(circle_id));
create policy members_join_self on public.circle_members for insert with check (user_id = auth.uid());
create policy members_leave    on public.circle_members for delete using (user_id = auth.uid());

create policy progress_visible on public.circle_progress for select using (public.is_circle_member(circle_id));
create policy progress_own     on public.circle_progress for insert with check (user_id = auth.uid() and public.is_circle_member(circle_id));
create policy progress_update  on public.circle_progress for update using (user_id = auth.uid());

-- Pro-only: circles of more than 2 people need an active Pro entitlement.
-- (enforced in the app + an Edge Function when inviting)

-- ------------------------------------------------------ new-user bootstrap
create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id) values (new.id) on conflict do nothing;
  insert into public.subscriptions (user_id) values (new.id) on conflict do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
