-- Limits per account, so one account cannot fill the shared database or
-- spend the project's push quota (security audit, December 2026). The app
-- stays far below all of them.

-- Settings and scheduler state: the app writes about 1 KB of JSON and a
-- device id of 36 characters.
alter table public.sync_settings
  add constraint sync_settings_data_size check (pg_column_size(data) <= 16384),
  add constraint sync_settings_device_length check (length(device) <= 64);

alter table public.sync_scheduler_state
  add constraint sync_scheduler_state_data_size
    check (pg_column_size(data) <= 16384),
  add constraint sync_scheduler_state_device_length
    check (length(device) <= 64);

-- Push tokens: an FCM token is about 160 characters.
alter table public.push_tokens
  add constraint push_tokens_device_id_length check (length(device_id) <= 64),
  add constraint push_tokens_token_length check (length(token) <= 4096),
  add constraint push_tokens_platform check (platform in ('android'));

-- At most 10 devices with push per account. An upsert of a device that is
-- already there is not counted (BEFORE INSERT also runs for upserts).
create function public.limit_push_tokens() returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.push_tokens
    where user_id = new.user_id and device_id = new.device_id
  ) and (
    select count(*) from public.push_tokens where user_id = new.user_id
  ) >= 10 then
    raise exception 'Too many devices with push for this account'
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create trigger push_tokens_limit
  before insert on public.push_tokens
  for each row execute function public.limit_push_tokens();

-- Calls to the notify-devices function, counted per account and minute.
-- Only allow_notify() reads or writes it: no table privileges.
create table public.notify_calls (
  user_id uuid primary key references auth.users on delete cascade,
  window_start timestamptz not null,
  calls integer not null
);

alter table public.notify_calls enable row level security;

-- Counts one call of the signed-in user to notify-devices and returns
-- whether it is within 30 calls per minute. The function refuses the call
-- when it returns false.
create function public.allow_notify() returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  allowed boolean;
begin
  if uid is null then
    return false;
  end if;
  insert into public.notify_calls as n (user_id, window_start, calls)
  values (uid, now(), 1)
  on conflict (user_id) do update
    set window_start = case
          when n.window_start < now() - interval '1 minute' then now()
          else n.window_start
        end,
        calls = case
          when n.window_start < now() - interval '1 minute' then 1
          else n.calls + 1
        end
  returning calls <= 30 into allowed;
  return allowed;
end;
$$;

revoke execute on function public.allow_notify() from public, anon;
grant execute on function public.allow_notify() to authenticated;
