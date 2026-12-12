-- Push tokens (Firebase Cloud Messaging) of the user's devices, so a change
-- made on one device can wake the others (ADR 0007). The notify-devices
-- function reads them.

create table public.push_tokens (
  user_id uuid not null default auth.uid()
    references auth.users on delete cascade,
  device_id text not null,
  token text not null,
  platform text not null default 'android',
  updated_at timestamptz not null default now(),
  primary key (user_id, device_id)
);

grant select, insert, update, delete on public.push_tokens to authenticated;

alter table public.push_tokens enable row level security;

create policy "own push tokens" on public.push_tokens
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
