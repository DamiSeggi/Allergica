-- Lets a signed-in (including anonymous) user delete their own account.
-- Deleting the auth user cascades to `allergies` and `scan_history`.
-- Run once in the Supabase Dashboard: SQL Editor -> New query -> paste -> Run.

create or replace function public.delete_own_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null then
        raise exception 'Not authenticated';
    end if;

    delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_own_account() from public, anon;
grant execute on function public.delete_own_account() to authenticated;
