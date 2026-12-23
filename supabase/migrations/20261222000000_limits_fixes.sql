-- Follow-up to 20261221000000_limits.sql (second security audit, December
-- 2026). Run it after that one.

-- Size of the JSON as text: unlike pg_column_size, it never depends on how
-- PostgreSQL compresses the value.
alter table public.sync_settings
  drop constraint sync_settings_data_size,
  add constraint sync_settings_data_size
    check (octet_length(data::text) <= 16384);

alter table public.sync_scheduler_state
  drop constraint sync_scheduler_state_data_size,
  add constraint sync_scheduler_state_data_size
    check (octet_length(data::text) <= 16384);

-- At most 10 devices with push per account, as before. The lock makes
-- inserts of the same account wait for each other, so several at once
-- cannot all count fewer than 10.
create or replace function public.limit_push_tokens() returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  perform pg_advisory_xact_lock(
    hashtextextended('push_tokens:' || new.user_id::text, 0)
  );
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

-- At most 100,000 history entries per account. Counted once per statement,
-- after it, so a large upload is not counted row by row.
create function public.limit_break_events() returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
declare
  account uuid;
begin
  for account in select distinct user_id from added order by user_id loop
    perform pg_advisory_xact_lock(
      hashtextextended('break_events:' || account::text, 0)
    );
    if (
      select count(*) from public.break_events where user_id = account
    ) > 100000 then
      raise exception 'Too many history entries for this account'
        using errcode = 'check_violation';
    end if;
  end loop;
  return null;
end;
$$;

create trigger break_events_limit
  after insert on public.break_events
  referencing new table as added
  for each statement execute function public.limit_break_events();

-- The newest change wins, so a change dated far in the future would block
-- every later one. Refuse those; a day leaves room for wrong clocks.
update public.sync_settings
  set changed_at = now() where changed_at > now() + interval '1 day';
update public.sync_scheduler_state
  set changed_at = now() where changed_at > now() + interval '1 day';

create function public.refuse_future_change() returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.changed_at > now() + interval '1 day' then
    raise exception 'changed_at is in the future: check the device clock'
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

create trigger sync_settings_change_time
  before insert or update on public.sync_settings
  for each row execute function public.refuse_future_change();

create trigger sync_scheduler_state_change_time
  before insert or update on public.sync_scheduler_state
  for each row execute function public.refuse_future_change();
