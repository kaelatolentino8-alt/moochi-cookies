create table if not exists public.products (
  id text primary key,
  name text not null,
  category text not null check (category in ('cookies','brownies','cakes')),
  kind text not null default '',
  description text not null default '',
  online_price numeric(10,2) not null default 0 check (online_price >= 0),
  offline_price numeric(10,2) not null default 0 check (offline_price >= 0),
  image_url text,
  visual text not null default 'cookie',
  tone text not null default 'cream',
  availability text not null default 'available' check (availability in ('available','sold_out','hidden')),
  is_box_flavour boolean not null default false,
  box_note text not null default '',
  box_color text not null default '#dca66c',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.products enable row level security;
drop policy if exists "Public can view visible MOOCHI products" on public.products;
create policy "Public can view visible MOOCHI products"
on public.products for select to anon, authenticated using (true);
drop policy if exists "MOOCHI admin manages products" on public.products;
create policy "MOOCHI admin manages products"
on public.products for all to authenticated
using ((auth.jwt() ->> 'email') = 'hello@moochi.cz')
with check ((auth.jwt() ->> 'email') = 'hello@moochi.cz');

insert into public.products
(id,name,category,kind,description,online_price,offline_price,visual,tone,availability,is_box_flavour,box_note,box_color,sort_order)
values
('classic','Classic Chocolate Chip','cookies','Signature cookie','Golden edges, a soft centre and generous chocolate chips.',75,75,'cookie','cream','available',true,'Golden, gooey & chocolatey','#dca66c',1),
('darkdouble','Dark Double Chocolate','cookies','Signature cookie','A deeply chocolatey cookie for serious cocoa cravings.',85,85,'cookie','pink','hidden',false,'','#dca66c',2),
('blueberry','Blueberry Muffin','cookies','Signature cookie','A soft, bakery-inspired cookie with blueberry sweetness.',85,85,'cookie','mint','hidden',false,'','#dca66c',3),
('pbj','Peanut Butter & Jam','cookies','Signature cookie','A sweet-and-salty favourite with a fruity centre.',85,85,'cookie','butter','hidden',false,'','#dca66c',4),
('toffee','Brown Butter Toffee Nuts','cookies','Signature cookie','Nutty brown-butter notes with sweet toffee crunch.',90,90,'toffee','mint','available',true,'Nutty, buttery & crunchy','#bd8351',5),
('almond','Almond Croissant','cookies','Signature cookie','Buttery almond flavour with a croissant-inspired finish.',85,85,'almond','pink','available',true,'Buttery almond goodness','#dfb478',6),
('banana','Banana Brûlée','cookies','Signature cookie','Banana sweetness with a brûléed, caramelised finish.',85,85,'cookie','butter','hidden',false,'','#dca66c',7),
('biscoffbrownie','Biscoff Brownie Batter','brownies','Brownie','Rich chocolate brownie with a Biscoff-inspired swirl.',85,85,'brownie','pink','available',false,'','#dca66c',8),
('fudgybrownie','Classic Fudgy Brownie','brownies','Brownie','Deep chocolate flavour with a dense, fudgy middle.',80,80,'brownie','cream','available',false,'','#dca66c',9),
('blondie','Classic Blondie','brownies','Blondie','A buttery, golden bake with a soft chewy centre.',80,80,'blondie','butter','available',false,'','#dca66c',10),
('bentocake','4″ Cookie Cake','cakes','Cookie cake','A mini celebration cake. Personalisation and add-ons available below.',390,390,'cake','pink','available',false,'','#dca66c',11),
('bigcake','8″ Cookie Cake','cakes','Cookie cake','A bigger cookie cake for sharing and celebrating.',890,890,'cake','mint','available',false,'','#dca66c',12)
on conflict (id) do nothing;

create index if not exists products_sort_order_idx on public.products(sort_order);

-- Public storefront images; only the authenticated MOOCHI admin may upload or change files.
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
