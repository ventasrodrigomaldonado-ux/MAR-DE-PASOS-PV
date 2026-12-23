-- Endurecimiento de permisos del backend de Mar de Pasos.
drop policy if exists "admins_manage_products" on public.mar_de_pasos_products;
drop policy if exists "public_read_active_products" on public.mar_de_pasos_products;
create policy "read_products_public_or_admin" on public.mar_de_pasos_products
for select to anon, authenticated using (
  active = true or exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
);
create policy "admins_insert_products" on public.mar_de_pasos_products
for insert to authenticated with check (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
);
create policy "admins_update_products" on public.mar_de_pasos_products
for update to authenticated using (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
) with check (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
);
create policy "admins_delete_products" on public.mar_de_pasos_products
for delete to authenticated using (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
);
drop policy if exists "admins_manage_site_assets" on public.mar_de_pasos_site_assets;
drop policy if exists "public_read_site_assets" on public.mar_de_pasos_site_assets;
create policy "read_site_assets_public_or_admin" on public.mar_de_pasos_site_assets
for select to anon, authenticated using (true);
create policy "admins_insert_site_assets" on public.mar_de_pasos_site_assets
for insert to authenticated with check (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
);
create policy "admins_update_site_assets" on public.mar_de_pasos_site_assets
for update to authenticated using (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
) with check (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
);
create policy "admins_delete_site_assets" on public.mar_de_pasos_site_assets
for delete to authenticated using (
  exists (select 1 from public.mar_de_pasos_admins a where a.user_id = (select auth.uid()))
);
revoke execute on function public.rls_auto_enable() from public, anon, authenticated;
