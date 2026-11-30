-- 002_rls_and_publish_rpc.sql
-- Row Level Security policies + Trusted Backend Publication & Inquiry RPCs.

-- ============================================================================
-- 1. Trusted Role Helpers (never rely on client-editable user_metadata)
-- ============================================================================
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.admin_users
    where user_id = auth.uid()
      and role = 'admin'
      and is_active = true
  );
$$;

create or replace function public.is_editor_or_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.admin_users
    where user_id = auth.uid()
      and role in ('admin', 'editor')
      and is_active = true
  );
$$;

-- ============================================================================
-- 2. Enable RLS on ALL exposed tables
-- ============================================================================
alter table public.admin_users enable row level security;
alter table public.media_assets enable row level security;
alter table public.doctor_profile enable row level security;
alter table public.doctor_credentials enable row level security;
alter table public.site_settings enable row level security;
alter table public.site_sections enable row level security;
alter table public.case_categories enable row level security;
alter table public.services enable row level security;
alter table public.case_drafts enable row level security;
alter table public.case_stage_drafts enable row level security;
alter table public.case_media_drafts enable row level security;
alter table public.published_cases enable row level security;
alter table public.published_case_stages enable row level security;
alter table public.published_case_media enable row level security;
alter table public.faqs enable row level security;
alter table public.testimonials enable row level security;
alter table public.inquiries enable row level security;
alter table public.activity_logs enable row level security;

-- ============================================================================
-- 3. Policies: admin_users (prevent editor privilege escalation!)
-- ============================================================================
create policy "admin_users_read_self_or_admin"
  on public.admin_users for select
  to authenticated
  using (user_id = (select auth.uid()) or public.is_admin());

create policy "admin_users_manage_admin_only"
  on public.admin_users for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- ============================================================================
-- 4. Policies: Public Read Surfaces (Published / Approved Content ONLY)
-- ============================================================================
create policy "public_read_doctor_profile"
  on public.doctor_profile for select
  to anon, authenticated
  using (true);

create policy "staff_manage_doctor_profile"
  on public.doctor_profile for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "public_read_credentials"
  on public.doctor_credentials for select
  to anon, authenticated
  using (is_published = true or public.is_editor_or_admin());

create policy "staff_manage_credentials"
  on public.doctor_credentials for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "public_read_site_settings"
  on public.site_settings for select
  to anon, authenticated
  using (true);

create policy "staff_manage_site_settings"
  on public.site_settings for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "public_read_site_sections"
  on public.site_sections for select
  to anon, authenticated
  using (is_visible = true or public.is_editor_or_admin());

create policy "staff_manage_site_sections"
  on public.site_sections for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "public_read_categories"
  on public.case_categories for select
  to anon, authenticated
  using ((is_published = true and is_archived = false) or public.is_editor_or_admin());

create policy "staff_manage_categories"
  on public.case_categories for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "public_read_services"
  on public.services for select
  to anon, authenticated
  using ((is_published = true and is_archived = false) or public.is_editor_or_admin());

create policy "staff_manage_services"
  on public.services for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "public_read_published_cases"
  on public.published_cases for select
  to anon, authenticated
  using (true);

create policy "public_read_published_stages"
  on public.published_case_stages for select
  to anon, authenticated
  using (true);

create policy "public_read_published_media"
  on public.published_case_media for select
  to anon, authenticated
  using (true);

create policy "public_read_faqs"
  on public.faqs for select
  to anon, authenticated
  using (is_published = true or public.is_editor_or_admin());

create policy "staff_manage_faqs"
  on public.faqs for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "public_read_verified_testimonials"
  on public.testimonials for select
  to anon, authenticated
  using ((is_published = true and is_verified = true) or public.is_editor_or_admin());

create policy "staff_manage_testimonials"
  on public.testimonials for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

-- ============================================================================
-- 5. Policies: Private Authoring Tables, Media, Inquiries & Audit Logs
--    Anonymous & non-staff authenticated users have ZERO read/write access.
-- ============================================================================
create policy "staff_only_case_drafts"
  on public.case_drafts for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "staff_only_case_stage_drafts"
  on public.case_stage_drafts for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "staff_only_case_media_drafts"
  on public.case_media_drafts for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "staff_only_media_assets"
  on public.media_assets for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "staff_only_inquiries"
  on public.inquiries for all
  to authenticated
  using (public.is_editor_or_admin())
  with check (public.is_editor_or_admin());

create policy "staff_read_activity_logs"
  on public.activity_logs for select
  to authenticated
  using (public.is_editor_or_admin());

create policy "staff_insert_activity_logs"
  on public.activity_logs for insert
  to authenticated
  with check (public.is_editor_or_admin());

-- ============================================================================
-- 6. Trusted Transactional Publish / Unpublish RPCs
-- ============================================================================
create or replace function public.publish_case(p_case_id uuid)
returns public.published_cases
language plpgsql
security definer
set search_path = public
as $$
declare
  v_draft public.case_drafts%rowtype;
  v_cover_path text;
  v_next_rev int;
  v_missing_consent int;
  v_result public.published_cases%rowtype;
begin
  if not public.is_editor_or_admin() then
    raise exception 'Unauthorized: editor or admin role required';
  end if;

  select * into v_draft from public.case_drafts where id = p_case_id for update;
  if not found then
    raise exception 'Case draft not found';
  end if;

  if not v_draft.permission_confirmed or not v_draft.pii_cleared then
    raise exception 'Backend guard: patient publication permission and PII clearance must be confirmed before publishing';
  end if;

  if char_length(trim(v_draft.title_en)) = 0 or char_length(trim(v_draft.title_ar)) = 0 then
    raise exception 'Backend guard: both English and Arabic titles are required to publish';
  end if;

  -- Verify every linked media asset has consent, PII clearance, and a promoted public path
  select count(*) into v_missing_consent
  from public.case_media_drafts cmd
  join public.media_assets ma on ma.id = cmd.media_id
  where cmd.case_id = p_case_id
    and (not ma.permission_confirmed or not ma.pii_cleared or ma.public_storage_path is null);

  if v_missing_consent > 0 then
    raise exception 'Backend guard: % linked media asset(s) lack consent, PII clearance, or promoted public storage path', v_missing_consent;
  end if;

  if v_draft.cover_media_id is not null then
    select public_storage_path into v_cover_path
    from public.media_assets
    where id = v_draft.cover_media_id
      and permission_confirmed = true
      and pii_cleared = true;
    if v_cover_path is null then
      raise exception 'Backend guard: cover media asset is not cleared/promoted for public release';
    end if;
  end if;

  v_next_rev := v_draft.published_revision + 1;

  update public.case_drafts
  set status = 'published',
      permission_confirmed_by = coalesce(permission_confirmed_by, auth.uid()),
      permission_confirmed_at = coalesce(permission_confirmed_at, now()),
      published_revision = v_next_rev,
      last_published_at = now(),
      updated_by = auth.uid(),
      updated_at = now()
  where id = p_case_id;

  insert into public.published_cases (
    id, slug, category_id, title_en, title_ar,
    patient_summary_en, patient_summary_ar,
    clinical_description_en, clinical_description_ar,
    presenting_complaint_en, presenting_complaint_ar,
    materials_en, materials_ar, follow_up_en, follow_up_ar,
    tags, cover_public_path, is_featured, display_order, revision, published_at
  )
  values (
    v_draft.id, v_draft.slug, v_draft.category_id, v_draft.title_en, v_draft.title_ar,
    v_draft.patient_summary_en, v_draft.patient_summary_ar,
    v_draft.clinical_description_en, v_draft.clinical_description_ar,
    v_draft.presenting_complaint_en, v_draft.presenting_complaint_ar,
    v_draft.materials_en, v_draft.materials_ar, v_draft.follow_up_en, v_draft.follow_up_ar,
    v_draft.tags, v_cover_path, v_draft.is_featured, v_draft.display_order, v_next_rev, now()
  )
  on conflict (id) do update set
    slug = excluded.slug,
    category_id = excluded.category_id,
    title_en = excluded.title_en,
    title_ar = excluded.title_ar,
    patient_summary_en = excluded.patient_summary_en,
    patient_summary_ar = excluded.patient_summary_ar,
    clinical_description_en = excluded.clinical_description_en,
    clinical_description_ar = excluded.clinical_description_ar,
    presenting_complaint_en = excluded.presenting_complaint_en,
    presenting_complaint_ar = excluded.presenting_complaint_ar,
    materials_en = excluded.materials_en,
    materials_ar = excluded.materials_ar,
    follow_up_en = excluded.follow_up_en,
    follow_up_ar = excluded.follow_up_ar,
    tags = excluded.tags,
    cover_public_path = excluded.cover_public_path,
    is_featured = excluded.is_featured,
    display_order = excluded.display_order,
    revision = excluded.revision,
    published_at = excluded.published_at
  returning * into v_result;

  delete from public.published_case_media where case_id = p_case_id;
  delete from public.published_case_stages where case_id = p_case_id;

  insert into public.published_case_stages (id, case_id, stage_order, title_en, title_ar, notes_en, notes_ar)
  select id, case_id, stage_order, title_en, coalesce(nullif(title_ar, ''), title_en), notes_en, notes_ar
  from public.case_stage_drafts
  where case_id = p_case_id;

  insert into public.published_case_media (
    id, case_id, stage_id, public_storage_path, media_type,
    stage_label_en, stage_label_ar, caption_en, caption_ar,
    alt_en, alt_ar, sort_order, compare_pair_public_path
  )
  select
    cmd.id, cmd.case_id, cmd.stage_id, ma.public_storage_path, cmd.media_type,
    cmd.stage_label_en, cmd.stage_label_ar, cmd.caption_en, cmd.caption_ar,
    ma.alt_en, ma.alt_ar, cmd.sort_order, pair_ma.public_storage_path
  from public.case_media_drafts cmd
  join public.media_assets ma on ma.id = cmd.media_id
  left join public.media_assets pair_ma on pair_ma.id = cmd.compare_pair_media_id
  where cmd.case_id = p_case_id;

  insert into public.activity_logs (actor_id, entity_type, entity_id, action, summary)
  values (auth.uid(), 'clinical_case', p_case_id::text, 'publish', 'Published revision ' || v_next_rev || ' of ' || v_draft.slug);

  return v_result;
end;
$$;

create or replace function public.unpublish_case(p_case_id uuid, p_target_status text default 'archived')
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not public.is_editor_or_admin() then
    raise exception 'Unauthorized: editor or admin role required';
  end if;

  if p_target_status not in ('draft', 'archived') then
    raise exception 'Invalid target status: must be draft or archived';
  end if;

  delete from public.published_cases where id = p_case_id;

  update public.case_drafts
  set status = p_target_status,
      updated_by = auth.uid(),
      updated_at = now()
  where id = p_case_id;

  insert into public.activity_logs (actor_id, entity_type, entity_id, action, summary)
  values (auth.uid(), 'clinical_case', p_case_id::text, 'unpublish', 'Moved case to ' || p_target_status);
end;
$$;

-- ============================================================================
-- 7. Public Inquiry Submission RPC (validated server-side)
-- ============================================================================
create or replace function public.submit_public_inquiry(
  p_sender_name text,
  p_contact_channel text,
  p_contact_value text,
  p_message text,
  p_related_case_slug text default null
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_enabled boolean;
  v_id uuid;
begin
  select enable_inquiries into v_enabled from public.site_settings where id = 1;
  if coalesce(v_enabled, false) = false then
    raise exception 'Inquiries are currently disabled';
  end if;

  insert into public.inquiries (sender_name, contact_channel, contact_value, message, related_case_slug)
  values (trim(p_sender_name), p_contact_channel, trim(p_contact_value), trim(p_message), nullif(trim(coalesce(p_related_case_slug, '')), ''))
  returning id into v_id;

  return v_id;
end;
$$;

-- Restrict SECURITY DEFINER RPC execution explicitly (Postgres grants EXECUTE to PUBLIC by default)
revoke execute on function public.is_admin() from public;
revoke execute on function public.is_editor_or_admin() from public;
revoke execute on function public.submit_public_inquiry(text, text, text, text, text) from public;
revoke execute on function public.publish_case(uuid) from public, anon;
revoke execute on function public.unpublish_case(uuid, text) from public, anon;

grant execute on function public.is_admin() to anon, authenticated;
grant execute on function public.is_editor_or_admin() to anon, authenticated;
grant execute on function public.submit_public_inquiry(text, text, text, text, text) to anon, authenticated;
grant execute on function public.publish_case(uuid) to authenticated;
grant execute on function public.unpublish_case(uuid, text) to authenticated;
