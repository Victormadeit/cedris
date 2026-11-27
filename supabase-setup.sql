-- Cedris Supabase schema and Row Level Security policies.
-- Before using admin.html, create the owner in Supabase Auth and set the
-- owner's app_metadata to {"role":"admin"} in the Supabase Dashboard.
-- Never put a service_role key in this website.

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 160),
  category text not null check (length(trim(category)) between 1 and 80),
  price numeric not null check (price between 0 and 1000000000),
  image_url text not null check (length(image_url) <= 2048),
  back_image_url text check (back_image_url is null or length(back_image_url) <= 2048),
  created_at timestamptz not null default now()
);

create table if not exists public.orders (
  id uuid primary key default gen_random_uuid(),
  customer_name text not null check (length(trim(customer_name)) between 1 and 160),
  customer_contact text not null check (length(trim(customer_contact)) between 1 and 2000),
  product_name text not null check (length(trim(product_name)) between 1 and 200),
  size text not null default 'Standard' check (length(trim(size)) between 1 and 40),
  quantity int not null check (quantity between 1 and 50),
  custom_text text check (custom_text is null or length(custom_text) <= 1000),
  custom_image_url text check (
    custom_image_url is null
    or (
      length(custom_image_url) <= 1500000
      and (
        custom_image_url like 'https://%'
        or custom_image_url like 'data:image/png;base64,%'
        or custom_image_url like 'data:image/jpeg;base64,%'
        or custom_image_url like 'data:image/webp;base64,%'
      )
    )
  ),
  total_price numeric not null check (total_price between 0 and 50000000000),
  status text not null default 'Pending'
    check (status in ('Pending', 'Processing', 'Shipped', 'Delivered')),
  created_at timestamptz not null default now()
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 1 and 160),
  email text not null check (length(trim(email)) between 3 and 320),
  subject text not null check (length(trim(subject)) between 1 and 200),
  message text not null check (length(trim(message)) between 1 and 5000),
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  product_name text not null check (length(trim(product_name)) between 1 and 160),
  author_name text not null check (length(trim(author_name)) between 1 and 120),
  rating int not null check (rating between 1 and 5),
  comment_text text not null check (length(trim(comment_text)) between 1 and 2000),
  approved boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists products_created_at_idx on public.products (created_at desc);
create index if not exists orders_created_at_idx on public.orders (created_at desc);
create index if not exists messages_created_at_idx on public.messages (created_at desc);
create index if not exists comments_approval_created_at_idx on public.comments (approved, created_at desc);

alter table public.products enable row level security;
alter table public.orders enable row level security;
alter table public.messages enable row level security;
alter table public.comments enable row level security;

create or replace function public.is_cedris_admin()
returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(auth.jwt() -> 'app_metadata' ->> 'role' = 'admin', false);
$$;

revoke all on function public.is_cedris_admin() from public;
grant execute on function public.is_cedris_admin() to authenticated;

grant select on public.products to anon, authenticated;
grant insert, update, delete on public.products to authenticated;
grant insert on public.orders to anon, authenticated;
grant select, update, delete on public.orders to authenticated;
grant insert on public.messages to anon, authenticated;
grant select, update, delete on public.messages to authenticated;
grant select, insert on public.comments to anon, authenticated;
grant update, delete on public.comments to authenticated;

drop policy if exists "Public can read products" on public.products;
create policy "Public can read products"
  on public.products for select
  to anon, authenticated
  using (true);

drop policy if exists "Cedris admins manage products" on public.products;
create policy "Cedris admins manage products"
  on public.products for all
  to authenticated
  using (public.is_cedris_admin())
  with check (public.is_cedris_admin());

drop policy if exists "Public can submit pending orders" on public.orders;
create policy "Public can submit pending orders"
  on public.orders for insert
  to anon, authenticated
  with check (
    status = 'Pending'
    and quantity between 1 and 50
    and total_price between 0 and 50000000000
  );

drop policy if exists "Cedris admins manage orders" on public.orders;
create policy "Cedris admins manage orders"
  on public.orders for all
  to authenticated
  using (public.is_cedris_admin())
  with check (public.is_cedris_admin());

drop policy if exists "Public can submit messages" on public.messages;
create policy "Public can submit messages"
  on public.messages for insert
  to anon, authenticated
  with check (is_read = false);

drop policy if exists "Cedris admins manage messages" on public.messages;
create policy "Cedris admins manage messages"
  on public.messages for all
  to authenticated
  using (public.is_cedris_admin())
  with check (public.is_cedris_admin());

drop policy if exists "Public can read approved comments" on public.comments;
create policy "Public can read approved comments"
  on public.comments for select
  to anon, authenticated
  using (approved = true);

drop policy if exists "Public can submit unapproved comments" on public.comments;
create policy "Public can submit unapproved comments"
  on public.comments for insert
  to anon, authenticated
  with check (approved = false and rating between 1 and 5);

drop policy if exists "Cedris admins manage comments" on public.comments;
create policy "Cedris admins manage comments"
  on public.comments for all
  to authenticated
  using (public.is_cedris_admin())
  with check (public.is_cedris_admin());

insert into storage.buckets (id, name, public)
values ('product-images', 'product-images', true)
on conflict do nothing;

update storage.buckets
set allowed_mime_types = array['image/png'],
    file_size_limit = 10485760
where id = 'product-images';

drop policy if exists "Public can read product images" on storage.objects;
create policy "Public can read product images"
  on storage.objects for select
  to public
  using (bucket_id = 'product-images');

drop policy if exists "Cedris admins upload product images" on storage.objects;
create policy "Cedris admins upload product images"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'product-images' and public.is_cedris_admin());

drop policy if exists "Cedris admins update product images" on storage.objects;
create policy "Cedris admins update product images"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'product-images' and public.is_cedris_admin())
  with check (bucket_id = 'product-images' and public.is_cedris_admin());

drop policy if exists "Cedris admins delete product images" on storage.objects;
create policy "Cedris admins delete product images"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'product-images' and public.is_cedris_admin());
