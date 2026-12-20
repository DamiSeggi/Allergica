-- Stores the product data used for a scan, so the history can be re-rated
-- against the current allergy selection without a network request.
-- Existing rows keep NULL values and are shown as "uncertain" until re-checked.
-- Run once in the Supabase Dashboard: SQL Editor -> New query -> paste -> Run.

alter table public.scan_history
    add column if not exists allergen_tags text[],
    add column if not exists trace_tags text[],
    add column if not exists ingredients_text text,
    add column if not exists ingredients_complete boolean;
