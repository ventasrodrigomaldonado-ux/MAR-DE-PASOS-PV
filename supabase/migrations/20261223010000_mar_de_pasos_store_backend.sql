-- Mar de Pasos: esquema inicial de tienda
-- Aplicado en Supabase project owzzlczhckxpitoxliud
create table public.mar_de_pasos_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'admin' check (role in ('owner','admin','staff')),
  created_at timestamptz not null default now()
);
alter table public.mar_de_pasos_admins enable row level security;
create policy "admins_read_own_record" on public.mar_de_pasos_admins
  for select to authenticated using (user_id = (select auth.uid()));
grant select on public.mar_de_pasos_admins to authenticated;

create table public.mar_de_pasos_products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  brand text,
  category text not null,
  department text not null check (department in ('hombres','mujeres','ninos')),
  product_type text not null check (product_type in ('calzado','ropa','accesorios')),
  stock integer not null default 0 check (stock >= 0),
  featured boolean not null default false,
  price numeric(12,2) not null default 0 check (price >= 0),
  description text,
  image_url text,
  image_path text,
  accessory_type text,
  material text,
  active boolean not null default true,
  sizes jsonb not null default '[]'::jsonb,
  colors jsonb not null default '[]'::jsonb,
  variants jsonb not null default '[]'::jsonb,
  images jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index mar_de_pasos_products_public_idx on public.mar_de_pasos_products (department, active, created_at desc);
alter table public.mar_de_pasos_products enable row level security;
create policy "read_products_public_or_admin" on public.mar_de_pasos_products for select to anon, authenticated
  using (active = true or exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
create policy "admins_insert_products" on public.mar_de_pasos_products for insert to authenticated
  with check (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
create policy "admins_update_products" on public.mar_de_pasos_products for update to authenticated
  using (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())))
  with check (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
create policy "admins_delete_products" on public.mar_de_pasos_products for delete to authenticated
  using (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
grant select on public.mar_de_pasos_products to anon, authenticated;
grant insert, update, delete on public.mar_de_pasos_products to authenticated;

create table public.mar_de_pasos_site_assets (
  asset_key text primary key,
  asset_url text not null,
  storage_path text,
  updated_at timestamptz not null default now()
);
alter table public.mar_de_pasos_site_assets enable row level security;
create policy "read_site_assets_public_or_admin" on public.mar_de_pasos_site_assets for select to anon, authenticated using (true);
create policy "admins_insert_site_assets" on public.mar_de_pasos_site_assets for insert to authenticated
  with check (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
create policy "admins_update_site_assets" on public.mar_de_pasos_site_assets for update to authenticated
  using (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())))
  with check (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
create policy "admins_delete_site_assets" on public.mar_de_pasos_site_assets for delete to authenticated
  using (exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
grant select on public.mar_de_pasos_site_assets to anon, authenticated;
grant insert, update, delete on public.mar_de_pasos_site_assets to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('mar-de-pasos-products','mar-de-pasos-products',true,10485760,array['image/jpeg','image/png','image/webp','image/avif'])
on conflict (id) do nothing;
create policy "public_read_mar_de_pasos_images" on storage.objects for select to anon, authenticated
  using (bucket_id = 'mar-de-pasos-products');
create policy "admins_upload_mar_de_pasos_images" on storage.objects for insert to authenticated
  with check (bucket_id = 'mar-de-pasos-products' and exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
create policy "admins_update_mar_de_pasos_images" on storage.objects for update to authenticated
  using (bucket_id = 'mar-de-pasos-products' and exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())))
  with check (bucket_id = 'mar-de-pasos-products' and exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));
create policy "admins_delete_mar_de_pasos_images" on storage.objects for delete to authenticated
  using (bucket_id = 'mar-de-pasos-products' and exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid())));

-- El alta inicial del administrador se hace después de crear su usuario en Auth:
-- insert into public.mar_de_pasos_admins(user_id, role) values ('UUID_AUTH', 'owner');
-- No se guarda contraseña ni clave privada en esta migración.
