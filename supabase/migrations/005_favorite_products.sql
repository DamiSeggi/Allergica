-- Products the user marked as favorites. Independent of `scan_history`, so favorites survive when
-- the history is cleaned up. Each row keeps the product data, so it can be re-rated against the
-- current allergy selection without a network request.
-- Rows belong to auth.uid(); deleting the auth user cascades to them.
-- Run once in the Supabase Dashboard: SQL Editor -> New query -> paste -> Run.

create table if not exists public.favorite_products (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
    barcode text not null,
    product_name text,
    brand text,
    image_url text,
    allergen_tags text[],
    trace_tags text[] not null default '{}',
    ingredients_text text,
    ingredients_complete boolean not null,
    created_at timestamptz not null default now(),
    unique (user_id, barcode)
);

create index if not exists favorite_products_user_created_idx
    on public.favorite_products (user_id, created_at desc);

alter table public.favorite_products enable row level security;

create policy "favorite_products_select_own" on public.favorite_products
    for select to authenticated using ((select auth.uid()) = user_id);
create policy "favorite_products_insert_own" on public.favorite_products
    for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "favorite_products_delete_own" on public.favorite_products
    for delete to authenticated using ((select auth.uid()) = user_id);

grant select, insert, delete on table public.favorite_products to authenticated;
