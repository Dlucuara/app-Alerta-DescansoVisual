-- Shared countdown between the user's devices (ADR 0007).
--
-- Each user has one row of settings and one row of scheduler state, stored
-- as JSON written by the app, plus the break history. The newest change
-- wins: changed_at is when the change was made on the device, so a change
-- made offline does not overwrite a newer one when it is uploaded later.

create table public.sync_settings (
  user_id uuid primary key default auth.uid()
    references auth.users on delete cascade,
  data jsonb not null,
  changed_at timestamptz not null,
  device text not null
);

create table public.sync_scheduler_state (
  user_id uuid primary key default auth.uid()
    references auth.users on delete cascade,
  data jsonb not null,
  changed_at timestamptz not null,
  device text not null
);

-- Break history. The id is generated on the device, so uploading the same
-- event twice does nothing.
create table public.break_events (
  id text primary key check (length(id) between 16 and 64),
  user_id uuid not null default auth.uid()
    references auth.users on delete cascade,
  kind text not null check (kind in ('active', 'micro')),
  outcome text not null
    check (outcome in ('completed', 'snoozed', 'skipped', 'interrupted')),
  at timestamptz not null,
  -- When the server received it; devices download what is new since then.
  created_at timestamptz not null default now()
);

create index break_events_user_created_idx
  on public.break_events (user_id, created_at);

-- Table privileges for signed-in users (newer projects grant none by
-- default). Signed-out clients (anon) get nothing.
grant select, insert, update
  on public.sync_settings, public.sync_scheduler_state to authenticated;
grant select, insert on public.break_events to authenticated;

-- Row level security: each user sees and writes only their own rows.

alter table public.sync_settings enable row level security;
alter table public.sync_scheduler_state enable row level security;
alter table public.break_events enable row level security;

create policy "own settings" on public.sync_settings
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "own scheduler state" on public.sync_scheduler_state
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "read own events" on public.break_events
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy "add own events" on public.break_events
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

-- Uploads a change unless the server already has a newer one. Returns true
-- when it was stored; false means the device should download the newer one.

create function public.push_settings(
  p_data jsonb,
  p_changed_at timestamptz,
  p_device text
) returns boolean
language sql
security invoker
set search_path = ''
as $$
  with stored as (
    insert into public.sync_settings as s (user_id, data, changed_at, device)
    values (auth.uid(), p_data, p_changed_at, p_device)
    on conflict (user_id) do update
      set data = excluded.data,
          changed_at = excluded.changed_at,
          device = excluded.device
      where s.changed_at <= excluded.changed_at
    returning 1
  )
  select exists (select 1 from stored);
$$;

create function public.push_scheduler_state(
  p_data jsonb,
  p_changed_at timestamptz,
  p_device text
) returns boolean
language sql
security invoker
set search_path = ''
as $$
  with stored as (
    insert into public.sync_scheduler_state as s
      (user_id, data, changed_at, device)
    values (auth.uid(), p_data, p_changed_at, p_device)
    on conflict (user_id) do update
      set data = excluded.data,
          changed_at = excluded.changed_at,
          device = excluded.device
      where s.changed_at <= excluded.changed_at
    returning 1
  )
  select exists (select 1 from stored);
$$;

revoke execute on function public.push_settings(jsonb, timestamptz, text)
  from public, anon;
revoke execute on function public.push_scheduler_state(jsonb, timestamptz, text)
  from public, anon;
grant execute on function public.push_settings(jsonb, timestamptz, text)
  to authenticated;
grant execute on function public.push_scheduler_state(jsonb, timestamptz, text)
  to authenticated;

-- Realtime: open apps hear about changes made on another device.
alter publication supabase_realtime
  add table public.sync_settings, public.sync_scheduler_state,
    public.break_events;
