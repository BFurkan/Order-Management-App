-- Order Management App: full database setup for a new Supabase project
--
-- Builds everything the app needs in one go:
--   tables, the four dashboard functions, row level security (signed-in users only)
--   and the product-images storage bucket.
--
-- Run it once in a NEW project: Supabase dashboard > SQL Editor > New query > paste > Run.
-- Then run demo_seed.sql for the made-up sample data.
-- WARNING: it drops and recreates the app's tables, so never run it on a database with real data.

-- ---------------------------------------------------------------------------
-- Tables
-- ---------------------------------------------------------------------------
drop table if exists public.deployed_items cascade;
drop table if exists public.inventory_items cascade;
drop table if exists public.confirmed_items cascade;
drop table if exists public.orders cascade;
drop table if exists public.products cascade;

create table public.products (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  category    text,
  price       numeric(10,2),
  image       text,                       -- file name in the product-images bucket
  created_at  timestamptz not null default now(),
  updated_at  timestamptz
);

-- One row per product line in an order.
-- quantity = items still waiting to be received; it goes down by one as each item is confirmed.
create table public.orders (
  id                 uuid primary key default gen_random_uuid(),
  order_group_id     uuid,                -- groups the lines of one order
  order_id           text,                -- order number shown in the app, e.g. PO-2041
  customer_order_id  text,                -- the requester's reference, e.g. REQ-118
  product_id         uuid references public.products(id),
  quantity           integer not null default 0 check (quantity >= 0),
  order_date         date,
  ordered_by         text,
  comment            text,
  item_comment       text,
  created_at         timestamptz not null default now()
);

-- One row per received item, with its serial number.
create table public.confirmed_items (
  id             uuid primary key default gen_random_uuid(),
  order_id       uuid references public.orders(id) on delete cascade,
  serial_number  text,
  item_comment   text,
  confirmed_at   timestamptz default now(),
  created_at     timestamptz not null default now()
);

-- One row per item handed out. An item can only be deployed once.
create table public.deployed_items (
  id                   uuid primary key default gen_random_uuid(),
  confirmed_item_id    uuid unique references public.confirmed_items(id) on delete cascade,
  deployed_by          text,
  deployment_location  text,
  deployed_at          timestamptz not null default now(),
  created_at           timestamptz not null default now()
);

create index on public.orders (product_id);
create index on public.orders (order_group_id);
create index on public.confirmed_items (order_id);
create index on public.confirmed_items (serial_number);

-- ---------------------------------------------------------------------------
-- Dashboard functions (run with the caller's rights, so row level security applies)
-- ---------------------------------------------------------------------------
drop function if exists public.get_dashboard_stats();
drop function if exists public.get_popular_products();
drop function if exists public.get_inventory_summary();
drop function if exists public.get_comprehensive_orders();

create function public.get_dashboard_stats()
returns table (total_orders bigint, total_confirmed bigint, total_deployed bigint)
language sql stable as $$
  select (select count(*) from public.orders),
         (select count(*) from public.confirmed_items),
         (select count(*) from public.deployed_items);
$$;

-- Top 5 products by total units ordered (still waiting + received).
create function public.get_popular_products()
returns table (name text, "orderCount" bigint)
language sql stable as $$
  select p.name,
         (coalesce(sum(o.quantity), 0)
          + (select count(*) from public.confirmed_items ci
               join public.orders o2 on o2.id = ci.order_id
              where o2.product_id = p.id))::bigint
  from public.products p
  left join public.orders o on o.product_id = p.id
  group by p.id, p.name
  order by 2 desc
  limit 5;
$$;

-- Per product: ordered, received, deployed and in stock (received but not deployed).
create function public.get_inventory_summary()
returns table (id uuid, name text, category text, image text,
               total_ordered bigint, total_confirmed bigint, total_deployed bigint, in_stock bigint)
language sql stable as $$
  with c as (
    select o.product_id,
           count(ci.id)  as confirmed,
           count(di.id)  as deployed
    from public.confirmed_items ci
    join public.orders o on o.id = ci.order_id
    left join public.deployed_items di on di.confirmed_item_id = ci.id
    group by o.product_id
  ), w as (
    select product_id, sum(quantity) as waiting from public.orders group by product_id
  )
  select p.id, p.name, p.category, p.image,
         (coalesce(w.waiting, 0) + coalesce(c.confirmed, 0))::bigint,
         coalesce(c.confirmed, 0)::bigint,
         coalesce(c.deployed, 0)::bigint,
         (coalesce(c.confirmed, 0) - coalesce(c.deployed, 0))::bigint
  from public.products p
  left join c on c.product_id = p.id
  left join w on w.product_id = p.id
  order by p.name;
$$;

-- Every order line, plus one row per deployed item, for the All Orders page.
create function public.get_comprehensive_orders()
returns table (record_type text, order_id text, product_id uuid, product_name text, category text, image text,
               quantity integer, confirmed_quantity bigint, deployed_quantity bigint, serial_numbers text,
               order_date date, confirm_date timestamptz, deploy_date timestamptz, ordered_by text,
               location text, site text, managed_by text, comment text, item_comment text)
language sql stable as $$
  select 'order', coalesce(o.order_id, o.customer_order_id, o.order_group_id::text, o.id::text),
         p.id, p.name, p.category, p.image,
         (o.quantity + (select count(*) from public.confirmed_items ci where ci.order_id = o.id))::integer,
         (select count(*) from public.confirmed_items ci where ci.order_id = o.id),
         (select count(*) from public.deployed_items di
            join public.confirmed_items ci on ci.id = di.confirmed_item_id where ci.order_id = o.id),
         (select string_agg(ci.serial_number, ', ' order by ci.confirmed_at)
            from public.confirmed_items ci where ci.order_id = o.id),
         o.order_date, null::timestamptz, null::timestamptz, o.ordered_by,
         null::text, null::text, null::text, o.comment, o.item_comment
  from public.orders o
  join public.products p on p.id = o.product_id
  union all
  select 'deployed', coalesce(o.order_id, o.customer_order_id, o.order_group_id::text, o.id::text),
         p.id, p.name, p.category, p.image,
         1, null::bigint, null::bigint, ci.serial_number,
         o.order_date, ci.confirmed_at, di.deployed_at, o.ordered_by,
         di.deployment_location, null::text, di.deployed_by, o.comment, ci.item_comment
  from public.deployed_items di
  join public.confirmed_items ci on ci.id = di.confirmed_item_id
  join public.orders o on o.id = ci.order_id
  join public.products p on p.id = o.product_id;
$$;

-- ---------------------------------------------------------------------------
-- Row level security: only signed-in users can read or change anything
-- ---------------------------------------------------------------------------
do $$
declare t text;
begin
  foreach t in array array['products', 'orders', 'confirmed_items', 'deployed_items'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "Signed-in users can read"   on public.%I for select to authenticated using (true)', t);
    execute format('create policy "Signed-in users can add"    on public.%I for insert to authenticated with check (true)', t);
    execute format('create policy "Signed-in users can edit"   on public.%I for update to authenticated using (true) with check (true)', t);
    execute format('create policy "Signed-in users can delete" on public.%I for delete to authenticated using (true)', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
  end loop;
end $$;

revoke execute on function public.get_dashboard_stats(), public.get_popular_products(),
  public.get_inventory_summary(), public.get_comprehensive_orders() from public, anon;
grant execute on function public.get_dashboard_stats(), public.get_popular_products(),
  public.get_inventory_summary(), public.get_comprehensive_orders() to authenticated;

-- ---------------------------------------------------------------------------
-- Product pictures: a public bucket (pictures only, no order data);
-- signed-in users can upload and replace them.
-- ---------------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict (id) do update set public = true;

drop policy if exists "Signed-in users can upload product images" on storage.objects;
create policy "Signed-in users can upload product images" on storage.objects
  for insert to authenticated with check (bucket_id = 'product-images');
drop policy if exists "Signed-in users can replace product images" on storage.objects;
create policy "Signed-in users can replace product images" on storage.objects
  for update to authenticated using (bucket_id = 'product-images');

-- Check: every table should show rls_on = true and 4 policies.
select c.relname as table_name, c.relrowsecurity as rls_on, count(p.policyname) as policies
from pg_class c
join pg_namespace n on n.oid = c.relnamespace and n.nspname = 'public'
left join pg_policies p on p.schemaname = 'public' and p.tablename = c.relname
where c.relname in ('products', 'orders', 'confirmed_items', 'deployed_items')
group by c.relname, c.relrowsecurity
order by c.relname;
