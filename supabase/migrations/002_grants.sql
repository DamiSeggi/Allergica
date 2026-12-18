-- Grants for the signed-in (including anonymous) role.
-- RLS policies from 001 still restrict every row to auth.uid().
-- Run once in the Supabase Dashboard: SQL Editor -> New query -> paste -> Run.

grant select, insert, delete on table public.allergies to authenticated;
grant select, insert, delete on table public.scan_history to authenticated;
