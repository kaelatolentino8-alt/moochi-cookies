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

-- Seed the current catalogue. UUID IDs remain the table primary keys;
-- product_key is the stable text identifier used by the website/admin.
insert into public.products
(id, product_key, name, price, is_active, category, kind, description, online_price, offline_price, visual, tone, availability, is_box_flavour, box_note, box_color, sort_order)
values
(gen_random_uuid(),'classic','Classic Chocolate Chip',75,true,'cookies','Signature cookie','Golden edges, a soft centre and generous chocolate chips.',75,75,'cookie','cream','available',true,'Golden, gooey & chocolatey','#dca66c',1),
(gen_random_uuid(),'almond','Almond Croissant',85,true,'cookies','Signature cookie','Buttery almond flavour with a croissant-inspired finish.',85,85,'almond','pink','available',true,'Buttery almond goodness','#dfb478',2),
(gen_random_uuid(),'toffee','Brown Butter Toffee Nuts',90,true,'cookies','Signature cookie','Nutty brown-butter notes with sweet toffee crunch.',90,90,'toffee','mint','available',true,'Nutty, buttery & crunchy','#bd8351',3),
(gen_random_uuid(),'darkdouble','Dark Double Chocolate',85,false,'cookies','Signature cookie','A deeply chocolatey cookie for serious cocoa cravings.',85,85,'cookie','pink','hidden',false,'','#dca66c',4),
(gen_random_uuid(),'blueberry','Blueberry Muffin',85,false,'cookies','Signature cookie','A soft, bakery-inspired cookie with blueberry sweetness.',85,85,'cookie','mint','hidden',false,'','#dca66c',5),
(gen_random_uuid(),'pbj','Peanut Butter & Jam',85,false,'cookies','Signature cookie','A sweet-and-salty favourite with a fruity centre.',85,85,'cookie','butter','hidden',false,'','#dca66c',6),
(gen_random_uuid(),'banana','Banana Brûlée',85,false,'cookies','Signature cookie','Banana sweetness with a brûléed, caramelised finish.',85,85,'cookie','butter','hidden',false,'','#dca66c',7),
(gen_random_uuid(),'biscoffbrownie','Biscoff Brownie Batter',85,true,'brownies','Brownie','Rich chocolate brownie with a Biscoff-inspired swirl.',85,85,'brownie','pink','available',false,'','#dca66c',8),
(gen_random_uuid(),'fudgybrownie','Classic Fudgy Brownie',80,true,'brownies','Brownie','Deep chocolate flavour with a dense, fudgy middle.',80,80,'brownie','cream','available',false,'','#dca66c',9),
(gen_random_uuid(),'blondie','Classic Blondie',80,true,'brownies','Blondie','A buttery, golden bake with a soft chewy centre.',80,80,'blondie','butter','available',false,'','#dca66c',10),
(gen_random_uuid(),'bentocake','4″ Cookie Cake',390,true,'cakes','Cookie cake','A mini celebration cake. Personalisation and add-ons available below.',390,390,'cake','pink','available',false,'','#dca66c',11),
(gen_random_uuid(),'bigcake','8″ Cookie Cake',890,true,'cakes','Cookie cake','A bigger cookie cake for sharing and celebrating.',890,890,'cake','mint','available',false,'','#dca66c',12),
(gen_random_uuid(),'buildyourown4','Build Your Own 4-Cookie Box',260,true,'boxes','Cookie box','Build your own box with four cookies.',260,260,'box','cream','available',false,'','#dca66c',13),
(gen_random_uuid(),'buildyourown6','Build Your Own 6-Cookie Box',380,true,'boxes','Cookie box','Build your own box with six cookies.',380,380,'box','cream','available',false,'','#dca66c',14),
(gen_random_uuid(),'buildyourown9','Build Your Own 9-Cookie Box',540,true,'boxes','Cookie box','Build your own box with nine cookies.',540,540,'box','cream','available',false,'','#dca66c',15)
on conflict (product_key) do nothing;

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
