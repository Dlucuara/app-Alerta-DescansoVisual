-- History may record a break as "away": on Windows, time away from the
-- computer (no keyboard or mouse input) that lasted at least the break
-- counts as the break. Older apps skip outcomes they do not know.

alter table public.break_events
  drop constraint if exists break_events_outcome_check;

alter table public.break_events
  add constraint break_events_outcome_check
  check (outcome in ('completed', 'snoozed', 'skipped', 'interrupted', 'away'));
