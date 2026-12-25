-- Upgrade the existing MOOCHI products table without replacing its UUID primary keys
-- or deleting any existing product records.

alter table public.products
  add column if not exists product_key text,
  add column if not exists category text not null default 'cookies',
  add column if not exists kind text not null default '',
  add column if not exists description text not null default '',
  add column if not exists online_price numeric(10,2) not null default 0,
  add column if not exists offline_price numeric(10,2) not null default 0,
  add column if not exists image_url text,
  add column if not exists visual text not null default 'cookie',
  add column if not exists tone text not null default 'cream',
  add column if not exists availability text not null default 'available',
  add column if not exists is_box_flavour boolean not null default false,
  add column if not exists box_note text not null default '',
  add column if not exists box_color text not null default '#dca66c',
  add column if not exists sort_order integer not null default 0,
  add column if not exists updated_at timestamptz not null default now();

-- Preserve the old price and active fields as legacy columns, while copying
-- their values into the new online/offline pricing and availability fields.
update public.products
set
  online_price = coalesce(nullif(online_price, 0), price, 0),
  offline_price = coalesce(nullif(offline_price, 0), price, 0),
  availability = case
    when is_active = false then 'hidden'
    else coalesce(availability, 'available')
  end
where product_key is null
   or online_price = 0
   or offline_price = 0;

-- Match existing catalogue rows to the same stable keys used by the storefront.
-- Unknown legacy rows receive a unique fallback key and are preserved.
update public.products
set product_key = case
  when lower(trim(name)) = 'banana brûlée' then 'banana'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'classicchocolatechip' then 'classic'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'almondcroissant' then 'almond'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'brownbuttertoffeenuts' then 'toffee'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'darkdoublechocolate' then 'darkdouble'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'blueberrymuffin' then 'blueberry'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') in ('peanutbutterjam','peanutbutterandjam') then 'pbj'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'bananabrulee' then 'banana'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'biscoffbrowniebatter' then 'biscoffbrownie'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'classicfudgybrownie' then 'fudgybrownie'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') = 'classicblondie' then 'blondie'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') in ('4cookiecake','4inchcookiecake') then 'bentocake'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') in ('8cookiecake','8inchcookiecake') then 'bigcake'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') in ('buildyourown4cookiebox','buildyourownfourcookiebox') then 'buildyourown4'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') in ('buildyourown6cookiebox','buildyourownsixcookiebox') then 'buildyourown6'
  when regexp_replace(lower(trim(name)), '[^a-z0-9]+', '', 'g') in ('buildyourown9cookiebox','buildyourownninecookiebox') then 'buildyourown9'
  else coalesce(nullif(trim(both '-' from regexp_replace(lower(name), '[^a-z0-9]+', '-', 'g')), ''), 'product') || '-' || left(id::text, 8)
end
where product_key is null;

-- Correct the category for existing catalogue items without changing their IDs or prices.
update public.products
set category = case
  when product_key in ('biscoffbrownie','fudgybrownie','blondie') then 'brownies'
  when product_key in ('bentocake','bigcake') then 'cakes'
  when product_key in ('buildyourown4','buildyourown6','buildyourown9') then 'boxes'
  else 'cookies'
end
where product_key in ('classic','almond','toffee','darkdouble','blueberry','pbj','banana','biscoffbrownie','fudgybrownie','blondie','bentocake','bigcake','buildyourown4','buildyourown6','buildyourown9');

-- Preserve the existing cookie-box flavour choices after adding the new columns.
update public.products
set
  is_box_flavour = product_key in ('classic','almond','toffee'),
  box_note = case product_key
    when 'classic' then 'Golden, gooey & chocolatey'
    when 'almond' then 'Buttery almond goodness'
    when 'toffee' then 'Nutty, buttery & crunchy'
    else box_note
  end,
  box_color = case product_key
    when 'classic' then '#dca66c'
    when 'almond' then '#dfb478'
    when 'toffee' then '#bd8351'
    else box_color
  end,
  visual = case product_key
    when 'toffee' then 'toffee'
    when 'almond' then 'almond'
    when 'biscoffbrownie' then 'brownie'
    when 'fudgybrownie' then 'brownie'
    when 'blondie' then 'blondie'
    when 'bentocake' then 'cake'
    when 'bigcake' then 'cake'
    else visual
  end,
  tone = case product_key
    when 'almond' then 'pink'
    when 'toffee' then 'mint'
    when 'darkdouble' then 'pink'
    when 'blueberry' then 'mint'
    when 'pbj' then 'butter'
    when 'banana' then 'butter'
    when 'fudgybrownie' then 'cream'
    when 'blondie' then 'butter'
    when 'bentocake' then 'pink'
    when 'bigcake' then 'mint'
    else tone
  end
where product_key in ('classic','almond','toffee','darkdouble','blueberry','pbj','banana','biscoffbrownie','fudgybrownie','blondie','bentocake','bigcake');

alter table public.products alter column product_key set not null;
create unique index if not exists products_product_key_uidx on public.products(product_key);
create index if not exists products_sort_order_idx on public.products(sort_order);

alter table public.products enable row level security;
drop policy if exists "Public can view visible MOOCHI products" on public.products;
create policy "Public can view visible MOOCHI products"
on public.products for select to anon, authenticated using (true);
drop policy if exists "MOOCHI admin manages products" on public.products;
create policy "MOOCHI admin manages products"
on public.products for all to authenticated
using ((auth.jwt() ->> 'email') = 'hello@moochi.cz')
with check ((auth.jwt() ->> 'email') = 'hello@moochi.cz');

-- Existing catalogue rows are upgraded in place; no product rows are inserted.

-- Public storefront images; only the authenticated MOOCHI admin may upload/change files.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public = true, file_size_limit = 5242880, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Public can view MOOCHI product photos" on storage.objects;
create policy "Public can view MOOCHI product photos"
on storage.objects for select to anon, authenticated
using (bucket_id = 'product-images');

drop policy if exists "MOOCHI admin uploads product photos" on storage.objects;
create policy "MOOCHI admin uploads product photos"
on storage.objects for insert to authenticated
with check (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'hello@moochi.cz');

drop policy if exists "MOOCHI admin updates product photos" on storage.objects;
create policy "MOOCHI admin updates product photos"
on storage.objects for update to authenticated
using (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'hello@moochi.cz')
with check (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'hello@moochi.cz');

drop policy if exists "MOOCHI admin deletes product photos" on storage.objects;
create policy "MOOCHI admin deletes product photos"
on storage.objects for delete to authenticated
using (bucket_id = 'product-images' and (auth.jwt() ->> 'email') = 'hello@moochi.cz');
