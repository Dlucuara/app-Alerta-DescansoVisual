-- Realtime stops sending deletes (third security audit, December 2026).
-- Row level security does not cover them, so when an account was deleted any
-- signed-in user could receive the ids of its rows. The app only needs
-- inserts and updates.
--
-- This applies to every table in the publication.
alter publication supabase_realtime set (publish = 'insert, update');
