-- 003_storage_buckets_and_policies.sql
-- Strict separation: draft/original clinical media lives in portfolio-private.
-- Only approved, PII-cleared, published copies are promoted to portfolio-public.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('portfolio-private', 'portfolio-private', false, 26214400, array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']),
  ('portfolio-public',  'portfolio-public',  true,  15728640, array['image/jpeg', 'image/png', 'image/webp', 'application/pdf'])
on conflict (id) do nothing;

-- Private bucket: ONLY active admins/editors can read, upload, update, delete
create policy "staff_read_private_media"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'portfolio-private' and public.is_editor_or_admin());

create policy "staff_write_private_media"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'portfolio-private' and public.is_editor_or_admin());

create policy "staff_update_private_media"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'portfolio-private' and public.is_editor_or_admin())
  with check (bucket_id = 'portfolio-private' and public.is_editor_or_admin());

create policy "staff_delete_private_media"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'portfolio-private' and public.is_editor_or_admin());

-- Public bucket: anyone can read promoted published assets; only active staff can write/update/delete
create policy "public_read_published_media_bucket"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'portfolio-public');

create policy "staff_write_public_media_bucket"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'portfolio-public' and public.is_editor_or_admin());

create policy "staff_update_public_media_bucket"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'portfolio-public' and public.is_editor_or_admin())
  with check (bucket_id = 'portfolio-public' and public.is_editor_or_admin());

create policy "staff_delete_public_media_bucket"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'portfolio-public' and public.is_editor_or_admin());
