-- MOOCHI offline sales foundation.
-- Keep daily production figures for existing workflows, and add transaction-level
-- offline sales so each sale keeps its own historical product name and price.

create table if not exists public.offline_daily_sales (
  id uuid primary key default gen_random_uuid(),
  sales_date date not null,
  product_id text not null,
  product_name text not null,
  quantity_produced integer not null default 0 check (quantity_produced >= 0),
  quantity_sold integer not null default 0 check (quantity_sold >= 0),
  unit_price numeric(10,2) not null default 0 check (unit_price >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint offline_daily_sales_date_product_key unique (sales_date, product_id),
  constraint offline_daily_sales_sold_not_over_made check (quantity_sold <= quantity_produced)
);

alter table public.offline_daily_sales enable row level security;
drop policy if exists "MOOCHI admin manages offline daily sales" on public.offline_daily_sales;
create policy "MOOCHI admin manages offline daily sales"
on public.offline_daily_sales for all to authenticated
using ((auth.jwt() ->> 'email') = 'hello@moochi.cz')
with check ((auth.jwt() ->> 'email') = 'hello@moochi.cz');

create table if not exists public.offline_sales (
  id uuid primary key default gen_random_uuid(),
  sold_at timestamptz not null default now(),
  sales_date date not null default current_date,
  payment_method text not null check (payment_method in ('cash','card','bank_transfer')),
  total_amount numeric(10,2) not null default 0 check (total_amount >= 0),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.offline_sale_items (
  id uuid primary key default gen_random_uuid(),
  sale_id uuid not null references public.offline_sales(id) on delete cascade,
  product_key text,
  product_name text not null,
  quantity integer not null check (quantity > 0),
  unit_price numeric(10,2) not null check (unit_price >= 0),
  subtotal numeric(10,2) not null check (subtotal >= 0),
  created_at timestamptz not null default now()
);

create index if not exists offline_sales_sales_date_idx on public.offline_sales(sales_date);
create index if not exists offline_sale_items_sale_id_idx on public.offline_sale_items(sale_id);
create index if not exists offline_sale_items_product_key_idx on public.offline_sale_items(product_key);

alter table public.offline_sales enable row level security;
alter table public.offline_sale_items enable row level security;

drop policy if exists "MOOCHI admin manages offline sales" on public.offline_sales;
create policy "MOOCHI admin manages offline sales"
on public.offline_sales for all to authenticated
using ((auth.jwt() ->> 'email') = 'hello@moochi.cz')
with check ((auth.jwt() ->> 'email') = 'hello@moochi.cz');

drop policy if exists "MOOCHI admin manages offline sale items" on public.offline_sale_items;
create policy "MOOCHI admin manages offline sale items"
on public.offline_sale_items for all to authenticated
using ((auth.jwt() ->> 'email') = 'hello@moochi.cz')
with check ((auth.jwt() ->> 'email') = 'hello@moochi.cz');
