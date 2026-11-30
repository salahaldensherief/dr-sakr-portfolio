-- 001_initial_schema.sql
-- Dental Portfolio & Admin CMS for Dr. Muhammad Magdy Sakr
-- Strict separation between private authoring/draft tables and public published projections.

create extension if not exists "pgcrypto";

-- ============================================================================
-- 1. Trusted Administrative Roles
-- ============================================================================
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users (id) on delete cascade,
  role text not null check (role in ('admin', 'editor')),
  is_active boolean not null default true,
  display_name text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ============================================================================
-- 2. Media Library (Private originals/drafts vs Public promoted copies)
-- ============================================================================
create table if not exists public.media_assets (
  id uuid primary key default gen_random_uuid(),
  private_storage_path text not null,
  public_storage_path text,
  thumb_storage_path text,
  mime_type text not null,
  byte_size bigint not null check (byte_size > 0 and byte_size <= 26214400),
  width int,
  height int,
  media_kind text not null default 'clinical_photo'
    check (media_kind in ('portrait', 'clinical_photo', 'radiograph', 'cbct', 'negative_radiograph', 'extracted_tooth', 'document')),
  alt_en text not null default '',
  alt_ar text not null default '',
  pii_cleared boolean not null default false,
  permission_confirmed boolean not null default false,
  permission_confirmed_by uuid references auth.users (id),
  permission_confirmed_at timestamptz,
  visibility text not null default 'private' check (visibility in ('private', 'public')),
  uploaded_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint media_public_requires_consent check (
    visibility = 'private' or (pii_cleared = true and permission_confirmed = true and public_storage_path is not null)
  )
);

-- ============================================================================
-- 3. Doctor Profile, Credentials, Settings & Sections
-- ============================================================================
create table if not exists public.doctor_profile (
  id int primary key default 1 check (id = 1),
  full_name_en text not null,
  full_name_ar text not null,
  brand_short_en text not null,
  brand_short_ar text not null,
  headline_en text not null,
  headline_ar text not null,
  degree_en text not null,
  degree_ar text not null,
  graduation_year int,
  bio_en text not null,
  bio_ar text not null,
  portrait_media_id uuid references public.media_assets (id) on delete set null,
  graduation_media_id uuid references public.media_assets (id) on delete set null,
  updated_at timestamptz not null default now()
);

create table if not exists public.doctor_credentials (
  id uuid primary key default gen_random_uuid(),
  credential_type text not null check (credential_type in ('education', 'experience', 'skill', 'certification')),
  title_en text not null,
  title_ar text not null,
  subtitle_en text not null default '',
  subtitle_ar text not null default '',
  period_label_en text not null default '',
  period_label_ar text not null default '',
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.site_settings (
  id int primary key default 1 check (id = 1),
  default_locale text not null default 'en' check (default_locale in ('en', 'ar')),
  phone text not null default '',
  whatsapp text not null default '',
  email text not null default '',
  instagram_url text not null default '',
  linkedin_url text not null default '',
  clinic_location_en text not null default '',
  clinic_location_ar text not null default '',
  clinic_hours_en text not null default '',
  clinic_hours_ar text not null default '',
  seo_title_en text not null default '',
  seo_title_ar text not null default '',
  seo_description_en text not null default '',
  seo_description_ar text not null default '',
  og_image_media_id uuid references public.media_assets (id) on delete set null,
  enable_inquiries boolean not null default true,
  enable_pdf_download boolean not null default false,
  pdf_media_id uuid references public.media_assets (id) on delete set null,
  updated_at timestamptz not null default now()
);

create table if not exists public.site_sections (
  id uuid primary key default gen_random_uuid(),
  section_key text not null unique,
  title_en text not null,
  title_ar text not null,
  subtitle_en text not null default '',
  subtitle_ar text not null default '',
  body_en text not null default '',
  body_ar text not null default '',
  sort_order int not null default 0,
  is_visible boolean not null default true,
  updated_at timestamptz not null default now()
);

-- ============================================================================
-- 4. Categories & Clinical Services
-- ============================================================================
create table if not exists public.case_categories (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  name_en text not null,
  name_ar text not null,
  description_en text not null default '',
  description_ar text not null default '',
  sort_order int not null default 0,
  is_published boolean not null default true,
  is_archived boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.case_categories (id) on delete set null,
  title_en text not null,
  title_ar text not null,
  description_en text not null,
  description_ar text not null,
  icon_key text not null default 'medical_services',
  sort_order int not null default 0,
  is_published boolean not null default true,
  is_archived boolean not null default false,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 5. Authoring / Draft Case Tables (NEVER publicly readable via anon RLS)
-- ============================================================================
create table if not exists public.case_drafts (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  category_id uuid not null references public.case_categories (id) on delete restrict,
  status text not null default 'draft' check (status in ('draft', 'published', 'archived')),
  title_en text not null,
  title_ar text not null default '',
  patient_summary_en text not null default '',
  patient_summary_ar text not null default '',
  clinical_description_en text not null default '',
  clinical_description_ar text not null default '',
  presenting_complaint_en text not null default '',
  presenting_complaint_ar text not null default '',
  materials_en text not null default '',
  materials_ar text not null default '',
  follow_up_en text not null default '',
  follow_up_ar text not null default '',
  tags text[] not null default '{}',
  cover_media_id uuid references public.media_assets (id) on delete restrict,
  is_featured boolean not null default false,
  display_order int not null default 0,
  source_pdf_pages int[] not null default '{}',
  internal_notes text not null default '',
  pii_cleared boolean not null default false,
  permission_confirmed boolean not null default false,
  permission_confirmed_by uuid references auth.users (id),
  permission_confirmed_at timestamptz,
  published_revision int not null default 0,
  last_published_at timestamptz,
  updated_by uuid references auth.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint draft_published_requires_consent check (
    status <> 'published' or (
      permission_confirmed = true
      and pii_cleared = true
      and permission_confirmed_by is not null
      and permission_confirmed_at is not null
    )
  )
);

create table if not exists public.case_stage_drafts (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.case_drafts (id) on delete cascade,
  stage_order int not null default 0,
  title_en text not null,
  title_ar text not null default '',
  notes_en text not null default '',
  notes_ar text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.case_media_drafts (
  id uuid primary key default gen_random_uuid(),
  case_id uuid not null references public.case_drafts (id) on delete cascade,
  stage_id uuid references public.case_stage_drafts (id) on delete set null,
  media_id uuid not null references public.media_assets (id) on delete restrict,
  media_type text not null default 'clinical_photo'
    check (media_type in ('clinical_photo', 'radiograph', 'cbct', 'negative_radiograph', 'extracted_tooth')),
  stage_label_en text not null default '',
  stage_label_ar text not null default '',
  caption_en text not null default '',
  caption_ar text not null default '',
  sort_order int not null default 0,
  compare_pair_media_id uuid references public.media_assets (id) on delete set null,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 6. Public Published Projection Tables (Read-only for anonymous visitors)
--    Draft edits NEVER touch these rows until publish_case() runs cleanly.
-- ============================================================================
create table if not exists public.published_cases (
  id uuid primary key references public.case_drafts (id) on delete cascade,
  slug text not null unique,
  category_id uuid not null references public.case_categories (id) on delete restrict,
  title_en text not null,
  title_ar text not null,
  patient_summary_en text not null,
  patient_summary_ar text not null,
  clinical_description_en text not null,
  clinical_description_ar text not null,
  presenting_complaint_en text not null default '',
  presenting_complaint_ar text not null default '',
  materials_en text not null default '',
  materials_ar text not null default '',
  follow_up_en text not null default '',
  follow_up_ar text not null default '',
  tags text[] not null default '{}',
  cover_public_path text,
  is_featured boolean not null default false,
  display_order int not null default 0,
  revision int not null default 1,
  published_at timestamptz not null default now()
);

create table if not exists public.published_case_stages (
  id uuid primary key,
  case_id uuid not null references public.published_cases (id) on delete cascade,
  stage_order int not null default 0,
  title_en text not null,
  title_ar text not null,
  notes_en text not null default '',
  notes_ar text not null default ''
);

create table if not exists public.published_case_media (
  id uuid primary key,
  case_id uuid not null references public.published_cases (id) on delete cascade,
  stage_id uuid references public.published_case_stages (id) on delete set null,
  public_storage_path text not null,
  media_type text not null,
  stage_label_en text not null default '',
  stage_label_ar text not null default '',
  caption_en text not null default '',
  caption_ar text not null default '',
  alt_en text not null default '',
  alt_ar text not null default '',
  sort_order int not null default 0,
  compare_pair_public_path text
);

-- ============================================================================
-- 7. FAQs, Verified Testimonials, Inquiries & Activity Logs
-- ============================================================================
create table if not exists public.faqs (
  id uuid primary key default gen_random_uuid(),
  question_en text not null,
  question_ar text not null,
  answer_en text not null,
  answer_ar text not null,
  sort_order int not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.testimonials (
  id uuid primary key default gen_random_uuid(),
  author_name text not null,
  context_en text not null default '',
  context_ar text not null default '',
  quote_en text not null,
  quote_ar text not null default '',
  is_verified boolean not null default false,
  is_published boolean not null default false,
  sort_order int not null default 0,
  created_at timestamptz not null default now(),
  constraint testimonials_publish_requires_verification check (
    is_published = false or is_verified = true
  )
);

create table if not exists public.inquiries (
  id uuid primary key default gen_random_uuid(),
  sender_name text not null check (char_length(trim(sender_name)) between 2 and 120),
  contact_channel text not null check (contact_channel in ('phone', 'whatsapp', 'email')),
  contact_value text not null check (char_length(trim(contact_value)) between 5 and 160),
  message text not null check (char_length(trim(message)) between 5 and 2000),
  related_case_slug text,
  status text not null default 'new' check (status in ('new', 'contacted', 'closed')),
  internal_note text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.activity_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users (id) on delete set null,
  entity_type text not null,
  entity_id text not null,
  action text not null,
  summary text not null default '',
  created_at timestamptz not null default now()
);

-- Helpful Indexes
create index if not exists idx_published_cases_cat_order on public.published_cases (category_id, display_order);
create index if not exists idx_published_cases_featured on public.published_cases (is_featured, display_order);
create index if not exists idx_case_drafts_status on public.case_drafts (status, updated_at desc);
create index if not exists idx_case_stage_drafts_case on public.case_stage_drafts (case_id, stage_order);
create index if not exists idx_case_media_drafts_case on public.case_media_drafts (case_id, sort_order);
create index if not exists idx_inquiries_status_created on public.inquiries (status, created_at desc);
create index if not exists idx_activity_logs_created on public.activity_logs (created_at desc);
