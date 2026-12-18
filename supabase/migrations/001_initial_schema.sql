-- Allergica initial schema.
-- Run once in the Supabase Dashboard: SQL Editor -> New query -> paste -> Run.
-- All rows belong to auth.uid(); deleting the auth user cascades to all data.

create table if not exists public.allergies (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
    allergen_key text not null,
    created_at timestamptz not null default now(),
    unique (user_id, allergen_key)
);

create table if not exists public.scan_history (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
    barcode text not null,
    product_name text,
    brand text,
    image_url text,
    status text not null check (status in ('ok', 'not_ok', 'uncertain')),
    triggered_allergens text[] not null default '{}',
    scanned_at timestamptz not null default now()
);

create index if not exists scan_history_user_scanned_idx
    on public.scan_history (user_id, scanned_at desc);

-- Row Level Security: users can only access their own rows.
alter table public.allergies enable row level security;
alter table public.scan_history enable row level security;

create policy "allergies_select_own" on public.allergies
    for select to authenticated using ((select auth.uid()) = user_id);
create policy "allergies_insert_own" on public.allergies
    for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "allergies_delete_own" on public.allergies
    for delete to authenticated using ((select auth.uid()) = user_id);

create policy "scan_history_select_own" on public.scan_history
    for select to authenticated using ((select auth.uid()) = user_id);
create policy "scan_history_insert_own" on public.scan_history
    for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "scan_history_delete_own" on public.scan_history
    for delete to authenticated using ((select auth.uid()) = user_id);
