-- LAVORA upgrade: run in Supabase SQL Editor.
-- Safe additive migration: does not alter or delete lv_orders.
create table if not exists public.lv_menu_items (
  id text primary key,
  name text not null,
  description jsonb not null default '{}'::jsonb,
  category text not null default 'other',
  price numeric(10,2) not null default 0 check (price >= 0),
  image_url text not null default '',
  available boolean not null default true,
  featured boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.lv_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.lv_admins enable row level security;
drop policy if exists "Admins can read own admin record" on public.lv_admins;
create policy "Admins can read own admin record" on public.lv_admins
  for select to authenticated using (user_id = auth.uid());

create table if not exists public.lv_settings (
  key text primary key,
  value jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.lv_menu_items enable row level security;
alter table public.lv_settings enable row level security;

drop policy if exists "Public can view available menu" on public.lv_menu_items;
create policy "Public can view available menu" on public.lv_menu_items
  for select to anon, authenticated using (available = true or auth.role() = 'authenticated');
drop policy if exists "Authenticated admins manage menu" on public.lv_menu_items;
create policy "Authenticated admins manage menu" on public.lv_menu_items
  for all to authenticated using (exists (select 1 from public.lv_admins a where a.user_id = auth.uid()))
  with check (exists (select 1 from public.lv_admins a where a.user_id = auth.uid()));

drop policy if exists "Public can read restaurant settings" on public.lv_settings;
create policy "Public can read restaurant settings" on public.lv_settings
  for select to anon, authenticated using (key in ('restaurant_name','description','phone','address','opening_hours','delivery_fee','free_delivery_above','minimum_order','accepting_orders','currency','social_links'));
drop policy if exists "Authenticated admins manage settings" on public.lv_settings;
create policy "Authenticated admins manage settings" on public.lv_settings
  for all to authenticated using (exists (select 1 from public.lv_admins a where a.user_id = auth.uid()))
  with check (exists (select 1 from public.lv_admins a where a.user_id = auth.uid()));

insert into public.lv_menu_items (id,name,description,category,price,image_url,available,featured,sort_order)
values
('p1','Margherita Pizza','{"en":"Tomato sauce, mozzarella, fresh basil.","fr":"Sauce tomate, mozzarella, basilic frais.","ar":"صلصة الطماطم، موزاريلا، ريحان طازج."}','pizza',65,'https://images.unsplash.com/photo-1574071318508-1cdbab80d002?auto=format&fit=crop&w=800&q=70',true,false,1),
('p2','Pepperoni Pizza','{"en":"Mozzarella, pepperoni, tomato sauce.","fr":"Mozzarella, pepperoni, sauce tomate.","ar":"موزاريلا، بيبروني، صلصة الطماطم."}','pizza',85,'https://images.unsplash.com/photo-1628840042765-356cda07504e?auto=format&fit=crop&w=800&q=70',true,false,2),
('p3','Quattro Formaggi','{"en":"Four Italian cheeses, creamy sauce.","fr":"Quatre fromages italiens, sauce crémeuse.","ar":"أربعة أجبان إيطالية، صلصة كريمية."}','pizza',95,'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?auto=format&fit=crop&w=800&q=70',true,true,3),
('s1','Spaghetti Carbonara','{"en":"Creamy sauce, parmesan, beef bacon.","fr":"Sauce crémeuse, parmesan, bacon de bœuf.","ar":"صلصة كريمية، بارميزان، لحم بقري مقدد."}','pasta',80,'https://images.unsplash.com/photo-1612874742237-6526221588e3?auto=format&fit=crop&w=800&q=70',true,false,4),
('s2','Penne Alfredo','{"en":"Cream sauce, parmesan, herbs.","fr":"Sauce crème, parmesan, herbes.","ar":"صلصة الكريمة، بارميزان، أعشاب."}','pasta',75,'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?auto=format&fit=crop&w=800&q=70',true,false,5),
('b1','Lavora Burger','{"en":"Double beef, cheddar, special sauce.","fr":"Double bœuf, cheddar, sauce spéciale.","ar":"لحم بقري مضاعف، شيدر، صلصة خاصة."}','burgers',90,'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?auto=format&fit=crop&w=800&q=70',true,true,6),
('b2','Crispy Chicken Burger','{"en":"Crispy chicken, lettuce, special sauce.","fr":"Poulet croustillant, laitue, sauce spéciale.","ar":"دجاج مقرمش، خس، صلصة خاصة."}','burgers',75,'https://images.unsplash.com/photo-1606755962773-d324e0a13086?auto=format&fit=crop&w=800&q=70',true,false,7),
('k1','Fresh Orange Juice','{"en":"Freshly squeezed oranges.","fr":"Oranges fraîchement pressées.","ar":"برتقال طازج معصور."}','drinks',25,'https://images.unsplash.com/photo-1600271886742-f049cd451bba?auto=format&fit=crop&w=800&q=70',true,false,8),
('k2','Mojito','{"en":"Fresh mint, lime and sparkling soda.","fr":"Menthe fraîche, citron vert, eau gazeuse.","ar":"نعناع طازج، ليمون أخضر، صودا."}','drinks',35,'https://images.unsplash.com/photo-1551538827-9c037cb4f32a?auto=format&fit=crop&w=800&q=70',true,false,9),
('k3','Coca-Cola','{"en":"Served chilled.","fr":"Servi bien frais.","ar":"تُقدَّم باردة."}','drinks',15,'https://images.unsplash.com/photo-1622483767028-3f66f32aef97?auto=format&fit=crop&w=800&q=70',true,false,10),
('d1','Tiramisu','{"en":"Mascarpone cream, espresso, cocoa.","fr":"Crème mascarpone, espresso, cacao.","ar":"كريمة الماسكاربوني، إسبريسو، كاكاو."}','desserts',40,'https://images.unsplash.com/photo-1571877227200-a0d98ea607e9?auto=format&fit=crop&w=800&q=70',true,true,11),
('d2','Chocolate Fondant','{"en":"Warm chocolate cake with a molten heart.","fr":"Gâteau au chocolat tiède au cœur coulant.","ar":"كعكة شوكولاتة دافئة بقلب سائل."}','desserts',45,'https://images.unsplash.com/photo-1624353365286-3f8d62daad51?auto=format&fit=crop&w=800&q=70',true,false,12),
('d3','Cheesecake','{"en":"Creamy cheesecake on a buttery biscuit base.","fr":"Cheesecake onctueux sur base de biscuit beurré.","ar":"تشيز كيك كريمي على قاعدة بسكويت بالزبدة."}','desserts',40,'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?auto=format&fit=crop&w=800&q=70',true,false,13)
on conflict (id) do nothing;

insert into public.lv_settings(key,value) values
('restaurant_name','"LAVORA"'::jsonb),('currency','"MAD"'::jsonb),('delivery_fee','15'::jsonb),('free_delivery_above','250'::jsonb),('minimum_order','0'::jsonb),('accepting_orders','true'::jsonb)
on conflict (key) do nothing;

-- IMPORTANT: after running this script, add your own Auth user UUID as an admin.
-- Find it in Supabase Dashboard > Authentication > Users > select your user > copy User UID.
-- Then run this one statement, replacing the placeholder with your actual UUID:
-- insert into public.lv_admins(user_id) values ('YOUR-AUTH-USER-UUID');
