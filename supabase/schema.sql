-- MANSOURI SHOP shared database schema
create extension if not exists pgcrypto;

create table if not exists public.admin_users (user_id uuid primary key references auth.users(id) on delete cascade, created_at timestamptz not null default now());
create table if not exists public.products (id uuid primary key default gen_random_uuid(), name text not null, category text not null default 'سایر', price bigint not null check (price >= 0), old_price bigint, stock integer not null default 0 check (stock >= 0), image_url text, description text, tag text not null default 'جدید', is_active boolean not null default true, created_at timestamptz not null default now(), updated_at timestamptz not null default now());
create table if not exists public.orders (id uuid primary key default gen_random_uuid(), customer_name text not null, phone text not null, address text, total bigint not null default 0 check (total >= 0), status text not null default 'pending' check (status in ('pending','processing','shipped','completed','cancelled')), created_at timestamptz not null default now());
create table if not exists public.order_items (id uuid primary key default gen_random_uuid(), order_id uuid not null references public.orders(id) on delete cascade, product_id uuid references public.products(id) on delete set null, product_name text not null, unit_price bigint not null check (unit_price >= 0), quantity integer not null check (quantity > 0));

create or replace function public.is_shop_admin() returns boolean language sql stable security definer set search_path = public as $$ select exists (select 1 from public.admin_users where user_id = auth.uid()); $$;

alter table public.admin_users enable row level security;
alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;

drop policy if exists "Admins can read admin list" on public.admin_users;
create policy "Admins can read admin list" on public.admin_users for select to authenticated using (public.is_shop_admin());
drop policy if exists "Public can read active products" on public.products;
create policy "Public can read active products" on public.products for select to anon, authenticated using (is_active = true or public.is_shop_admin());
drop policy if exists "Admins manage products" on public.products;
create policy "Admins manage products" on public.products for all to authenticated using (public.is_shop_admin()) with check (public.is_shop_admin());
drop policy if exists "Admins manage orders" on public.orders;
create policy "Admins manage orders" on public.orders for all to authenticated using (public.is_shop_admin()) with check (public.is_shop_admin());
drop policy if exists "Admins manage order items" on public.order_items;
create policy "Admins manage order items" on public.order_items for all to authenticated using (public.is_shop_admin()) with check (public.is_shop_admin());

-- Create a manager in Authentication > Users, then insert that user's UUID:
-- insert into public.admin_users (user_id) values ('PASTE_ADMIN_USER_UUID_HERE');
