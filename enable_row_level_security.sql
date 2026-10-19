-- Row level security for the Order Management App
--
-- The app talks to Supabase straight from the browser with the anon (public) key. That key is
-- built into the front end, so anyone can find it. What keeps the data safe is row level
-- security (RLS): with it on, the database only answers people who are signed in.
--
-- This script:
--   1. turns RLS on for every table the app uses,
--   2. removes any older policies on those tables (including "USING (true)" ones that let
--      anyone in),
--   3. lets signed-in users read and change the data, and nobody else,
--   4. stops signed-out visitors from calling the dashboard functions.
--
-- A demo database with only sample data can stay open so people can try the app. Run this before
-- the app holds real data.
--
-- Run it once in the Supabase dashboard: SQL Editor > New query > paste > Run.
-- It is safe to run again. The query at the end shows the result.
--
-- Also do this in the dashboard, or anyone could create an account and count as "signed in":
--   Authentication > Sign In / Providers > turn off "Allow new users to sign up".
--   Add staff accounts yourself under Authentication > Users > Add user.

do $$
declare
  t text;
  p record;
begin
  foreach t in array array['products', 'orders', 'confirmed_items', 'deployed_items', 'inventory_items'] loop
    if to_regclass('public.' || t) is null then
      raise notice 'Skipping %, the table does not exist', t;
      continue;
    end if;

    execute format('alter table public.%I enable row level security', t);

    for p in select policyname from pg_policies where schemaname = 'public' and tablename = t loop
      execute format('drop policy %I on public.%I', p.policyname, t);
    end loop;

    execute format(
      'create policy "Signed-in users can read" on public.%I for select to authenticated using (true)', t);
    execute format(
      'create policy "Signed-in users can add" on public.%I for insert to authenticated with check (true)', t);
    execute format(
      'create policy "Signed-in users can edit" on public.%I for update to authenticated using (true) with check (true)', t);
    execute format(
      'create policy "Signed-in users can delete" on public.%I for delete to authenticated using (true)', t);

    -- Signed-out visitors get no access at all, even before policies are checked.
    execute format('revoke all on public.%I from anon', t);
  end loop;
end $$;

-- The dashboard functions run with the caller's rights, so RLS already applies inside them.
-- This also stops signed-out visitors from calling them at all.
do $$
declare
  f record;
begin
  for f in
    select p.oid::regprocedure as signature
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in ('get_comprehensive_orders', 'get_inventory_summary', 'get_dashboard_stats', 'get_popular_products')
  loop
    execute format('revoke execute on function %s from public, anon', f.signature);
    execute format('grant execute on function %s to authenticated', f.signature);
  end loop;
end $$;

-- Check: every table should show rls_on = true and four policies for "authenticated".
select c.relname as table_name,
       c.relrowsecurity as rls_on,
       count(p.policyname) as policies,
       string_agg(distinct array_to_string(p.roles, ','), ', ') as for_roles
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
left join pg_policies p on p.schemaname = n.nspname and p.tablename = c.relname
where n.nspname = 'public'
  and c.relname in ('products', 'orders', 'confirmed_items', 'deployed_items', 'inventory_items')
group by c.relname, c.relrowsecurity
order by c.relname;
