-- =============================================================================
--  PORTFOLIO — SUPABASE SCHEMA (full setup script)
--  Bennefit Christy Saragih — Fullstack Developer Portfolio
--
--  Jalankan SEKALI di project Supabase BARU (Dashboard → SQL Editor → New query).
--  Script ini membuat: enum, tabel, trigger, index, Row Level Security (RLS),
--  Storage buckets + policy, dan contoh seed di bagian paling bawah.
--
--  Prinsip desain (ringkas):
--   - Tanggal disimpan sebagai DATE (start_date/end_date + is_current), BUKAN
--     string "Jan 2025 – Jan 2026", supaya bisa diurut & diformat dinamis.
--   - "Skills" dan "tech stack" disatukan ke satu sumber kebenaran: tabel
--     `technologies`, lalu di-relasikan many-to-many ke projects & experiences.
--   - Galeri project = tabel anak `project_images` (punya alt, urutan, dimensi),
--     bukan array URL.
--   - File (foto, CV, logo, sertifikat) hanya disimpan PATH-nya; URL dibentuk
--     runtime via supabase.storage...getPublicUrl(path).
--   - Semua tabel: created_at/updated_at, sort_order, is_published (draft/publish).
-- =============================================================================

-- -------------------------------------------------------------------
-- 0. EXTENSIONS
-- -------------------------------------------------------------------
create extension if not exists pgcrypto;   -- gen_random_uuid()

-- -------------------------------------------------------------------
-- 1. ENUM TYPES
-- -------------------------------------------------------------------
create type employment_type as enum
  ('internship', 'full_time', 'part_time', 'freelance', 'contract');

create type project_category as enum
  ('internship', 'personal', 'professional', 'academic', 'freelance', 'open_source');

create type tech_category as enum
  ('frontend', 'backend', 'data', 'database', 'mobile', 'devops', 'design', 'tools', 'other');

create type social_platform as enum
  ('github', 'linkedin', 'email', 'twitter', 'instagram', 'youtube', 'website', 'dribbble', 'other');

create type contact_status as enum
  ('new', 'read', 'replied', 'archived', 'spam');

-- -------------------------------------------------------------------
-- 2. SHARED: updated_at trigger function
-- -------------------------------------------------------------------
create or replace function set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- -------------------------------------------------------------------
-- 3. PROFILE  (singleton — tepat 1 baris)
-- -------------------------------------------------------------------
create table profile (
  id                  boolean primary key default true,
  full_name           text not null,
  headline            text not null,          -- "Fullstack Developer"
  bio                 text,                    -- paragraf "about"
  email               text,
  phone               text,
  location            text,                    -- "Bogor, Indonesia"
  avatar_path         text,                    -- storage: bucket 'avatars'
  cv_path             text,                    -- storage: bucket 'documents'
  available_for_work  boolean not null default true,
  updated_at          timestamptz not null default now(),
  constraint profile_singleton check (id)      -- hanya boleh id = true
);

create trigger trg_profile_updated
  before update on profile
  for each row execute function set_updated_at();

-- -------------------------------------------------------------------
-- 4. SOCIAL LINKS
-- -------------------------------------------------------------------
create table social_links (
  id            uuid primary key default gen_random_uuid(),
  platform      social_platform not null,
  label         text,                          -- override teks (opsional)
  url           text not null,
  sort_order    int not null default 0,
  is_published  boolean not null default true,
  created_at    timestamptz not null default now()
);

create index social_links_sort_idx on social_links (sort_order);

-- -------------------------------------------------------------------
-- 5. ORGANIZATIONS (perusahaan/instansi) — dipakai experiences & projects
-- -------------------------------------------------------------------
create table organizations (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  slug        text unique,
  logo_path   text,                            -- storage: bucket 'logos'
  website     text,
  location    text,
  created_at  timestamptz not null default now()
);

-- -------------------------------------------------------------------
-- 6. TECHNOLOGIES (sumber kebenaran tunggal: Skills + Tech Stack)
-- -------------------------------------------------------------------
create table technologies (
  id           uuid primary key default gen_random_uuid(),
  name         text not null unique,           -- "React.js"
  slug         text not null unique,           -- "react-js"
  category     tech_category not null default 'other',
  icon_path    text,                           -- logo opsional (bucket 'logos')
  proficiency  smallint check (proficiency between 1 and 5),
  is_featured  boolean not null default true,  -- tampil di section "Skills"
  sort_order   int not null default 0,
  created_at   timestamptz not null default now()
);

create index technologies_category_idx on technologies (category, sort_order);

-- -------------------------------------------------------------------
-- 7. EXPERIENCES (+ junction ke technologies)
-- -------------------------------------------------------------------
create table experiences (
  id               uuid primary key default gen_random_uuid(),
  organization_id  uuid references organizations(id) on delete set null,
  company_name     text not null,              -- fallback bila tanpa organization
  role_title       text not null,              -- "Fullstack Developer"
  employment_type  employment_type not null default 'full_time',
  location         text,
  start_date       date not null,
  end_date         date,                        -- null = sedang berjalan
  is_current       boolean not null default false,
  highlights       text[] not null default '{}', -- daftar poin pencapaian
  sort_order       int not null default 0,
  is_published     boolean not null default true,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  constraint experiences_dates_chk check (end_date is null or end_date >= start_date)
);

create index experiences_sort_idx on experiences (sort_order, start_date desc);

create trigger trg_experiences_updated
  before update on experiences
  for each row execute function set_updated_at();

create table experience_technologies (
  experience_id  uuid not null references experiences(id) on delete cascade,
  technology_id  uuid not null references technologies(id) on delete cascade,
  primary key (experience_id, technology_id)
);

-- -------------------------------------------------------------------
-- 8. EDUCATION
-- -------------------------------------------------------------------
create table education (
  id               uuid primary key default gen_random_uuid(),
  institution      text not null,
  degree           text not null,
  field_of_study   text,
  location         text,
  start_date       date,
  end_date         date,
  is_current       boolean not null default false,
  gpa              numeric(4,2),
  gpa_scale        numeric(4,2) default 4.00,
  description      text,
  logo_path        text,
  sort_order       int not null default 0,
  is_published     boolean not null default true,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);

create trigger trg_education_updated
  before update on education
  for each row execute function set_updated_at();

-- -------------------------------------------------------------------
-- 9. CERTIFICATIONS
-- -------------------------------------------------------------------
create table certifications (
  id             uuid primary key default gen_random_uuid(),
  name           text not null,
  issuer         text not null,
  issue_date     date,
  expiry_date    date,                          -- null = tidak kedaluwarsa
  credential_id  text,
  credential_url text,
  file_path      text,                          -- PDF (bucket 'documents')
  image_path     text,                          -- gambar sertifikat (opsional)
  sort_order     int not null default 0,
  is_published   boolean not null default true,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

create trigger trg_certifications_updated
  before update on certifications
  for each row execute function set_updated_at();

-- -------------------------------------------------------------------
-- 10. PROJECTS (+ images child table + junction ke technologies)
-- -------------------------------------------------------------------
create table projects (
  id               uuid primary key default gen_random_uuid(),
  slug             text not null unique,        -- untuk URL: /projects/:slug
  title            text not null,
  summary          text,                        -- ringkasan satu kalimat (lead paragraph)
  overview         text[] not null default '{}',-- daftar poin fitur utama

  -- ---- Narasi STAR (Situation · Task · Action · Result) ----
  -- Dipakai halaman detail sebagai lapis 1 (untuk HR/recruiter). Label di UI
  -- sengaja dinaturalkan: Problem / Goal / What I Built / Impact.
  situation        text,                        -- S: konteks & masalah
  task             text,                        -- T: mandat / tujuan
  contributions    text[] not null default '{}',-- A: kontribusi, orang pertama
  results          text[] not null default '{}',-- R: hasil naratif
  metrics          jsonb  not null default '[]'::jsonb,  -- R: [{label, value}]

  -- ---- Lapis 2 (untuk technical reviewer) ----
  challenges       jsonb  not null default '[]'::jsonb,  -- [{title, problem, approach, outcome}]
  lessons          text[] not null default '{}',
  team_size        smallint,
  is_confidential  boolean not null default false,       -- internal/NDA: tanpa repo & demo publik

  category         project_category not null default 'personal',
  role_title       text,
  organization_id  uuid references organizations(id) on delete set null,
  location         text,
  start_date       date,
  end_date         date,
  thumbnail_path   text,                         -- storage: bucket 'projects'
  gallery_url      text,                         -- album Google Drive (lihat lebih banyak)
  demo_url         text,
  repo_url         text,
  is_featured      boolean not null default false, -- homepage "Selected Projects"
  is_published     boolean not null default true,
  sort_order       int not null default 0,
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now(),
  constraint projects_metrics_chk    check (jsonb_typeof(metrics) = 'array'),
  constraint projects_challenges_chk check (jsonb_typeof(challenges) = 'array'),
  constraint projects_team_size_chk  check (team_size is null or team_size > 0)
);

create index projects_sort_idx     on projects (sort_order, start_date desc);
create index projects_featured_idx on projects (is_featured) where is_featured;
create index projects_published_idx on projects (is_published) where is_published;

create trigger trg_projects_updated
  before update on projects
  for each row execute function set_updated_at();

create table project_images (
  id            uuid primary key default gen_random_uuid(),
  project_id    uuid not null references projects(id) on delete cascade,
  storage_path  text not null,                  -- bucket 'projects'
  alt_text      text,                            -- deskripsi untuk screen reader
  caption       text,                            -- keterangan 1 kalimat, dirender di bawah gambar
  width         int,
  height        int,
  sort_order    int not null default 0,
  created_at    timestamptz not null default now()
);

create index project_images_project_idx on project_images (project_id, sort_order);

create table project_technologies (
  project_id     uuid not null references projects(id) on delete cascade,
  technology_id  uuid not null references technologies(id) on delete cascade,
  sort_order     int not null default 0,
  primary key (project_id, technology_id)
);

-- -------------------------------------------------------------------
-- 11. CONTACT MESSAGES (dari contact form)
-- -------------------------------------------------------------------
create table contact_messages (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  email       text not null,
  subject     text,
  message     text not null,
  status      contact_status not null default 'new',
  ip_address  inet,
  user_agent  text,
  created_at  timestamptz not null default now(),
  read_at     timestamptz,
  constraint contact_email_chk  check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  constraint contact_name_chk   check (char_length(name) between 1 and 120),
  constraint contact_message_chk check (char_length(message) between 1 and 5000)
);

create index contact_messages_status_idx on contact_messages (status, created_at desc);

-- =============================================================================
--  ROW LEVEL SECURITY
--  Pola: PUBLIC boleh BACA konten yang published; hanya admin (authenticated)
--  yang boleh tulis. contact_messages: siapa pun boleh INSERT, hanya admin baca.
--
--  CATATAN single-admin: `to authenticated` berarti SIAPA PUN yang login bisa
--  menulis. Karena hanya Anda yang punya akun, ini aman untuk awal. Untuk
--  memperketat ke UID admin tertentu, ganti `using (true)` pada policy tulis
--  menjadi:  using ( (select auth.uid()) = 'UID-ADMIN-ANDA'::uuid )
-- =============================================================================
alter table profile                  enable row level security;
alter table social_links             enable row level security;
alter table organizations            enable row level security;
alter table technologies             enable row level security;
alter table experiences              enable row level security;
alter table experience_technologies  enable row level security;
alter table education                enable row level security;
alter table certifications           enable row level security;
alter table projects                 enable row level security;
alter table project_images           enable row level security;
alter table project_technologies     enable row level security;
alter table contact_messages         enable row level security;

-- ---- PUBLIC READ (anon + authenticated) ----
create policy "read_profile"        on profile               for select using (true);
create policy "read_social_links"   on social_links          for select using (is_published);
create policy "read_organizations"  on organizations         for select using (true);
create policy "read_technologies"   on technologies          for select using (true);
create policy "read_experiences"    on experiences           for select using (is_published);
create policy "read_exp_tech"       on experience_technologies for select using (true);
create policy "read_education"      on education             for select using (is_published);
create policy "read_certifications" on certifications        for select using (is_published);
create policy "read_projects"       on projects              for select using (is_published);
create policy "read_project_tech"   on project_technologies  for select using (true);
create policy "read_project_images" on project_images        for select using (
  exists (select 1 from projects p where p.id = project_id and p.is_published)
);

-- ---- ADMIN WRITE (authenticated): INSERT/UPDATE/DELETE penuh ----
create policy "admin_profile"     on profile                 for all to authenticated using (true) with check (true);
create policy "admin_socials"     on social_links            for all to authenticated using (true) with check (true);
create policy "admin_orgs"        on organizations           for all to authenticated using (true) with check (true);
create policy "admin_tech"        on technologies            for all to authenticated using (true) with check (true);
create policy "admin_exp"         on experiences             for all to authenticated using (true) with check (true);
create policy "admin_exp_tech"    on experience_technologies for all to authenticated using (true) with check (true);
create policy "admin_edu"         on education               for all to authenticated using (true) with check (true);
create policy "admin_cert"        on certifications          for all to authenticated using (true) with check (true);
create policy "admin_projects"    on projects                for all to authenticated using (true) with check (true);
create policy "admin_proj_images" on project_images          for all to authenticated using (true) with check (true);
create policy "admin_proj_tech"   on project_technologies    for all to authenticated using (true) with check (true);

-- ---- CONTACT MESSAGES: public submit, admin manage ----
create policy "contact_insert_public" on contact_messages
  for insert to anon, authenticated with check (true);
create policy "contact_select_admin" on contact_messages
  for select to authenticated using (true);
create policy "contact_update_admin" on contact_messages
  for update to authenticated using (true) with check (true);
create policy "contact_delete_admin" on contact_messages
  for delete to authenticated using (true);

-- =============================================================================
--  STORAGE BUCKETS + POLICIES
--  Semua bucket public-read (portofolio memang publik). Hanya admin yang
--  boleh upload/ubah/hapus file.
-- =============================================================================
insert into storage.buckets (id, name, public) values
  ('avatars',   'avatars',   true),
  ('projects',  'projects',  true),
  ('logos',     'logos',     true),
  ('documents', 'documents', true)
on conflict (id) do nothing;

create policy "storage_public_read" on storage.objects
  for select using (bucket_id in ('avatars', 'projects', 'logos', 'documents'));

create policy "storage_admin_insert" on storage.objects
  for insert to authenticated
  with check (bucket_id in ('avatars', 'projects', 'logos', 'documents'));

create policy "storage_admin_update" on storage.objects
  for update to authenticated
  using (bucket_id in ('avatars', 'projects', 'logos', 'documents'));

create policy "storage_admin_delete" on storage.objects
  for delete to authenticated
  using (bucket_id in ('avatars', 'projects', 'logos', 'documents'));

-- =============================================================================
--  SEED MINIMAL (opsional — boleh dihapus). Data file (avatar/cv) diisi belakangan
--  setelah upload ke Storage; di sini cukup data teks awal.
-- =============================================================================
insert into profile (id, full_name, headline, bio, email, location, available_for_work)
values (
  true,
  'Bennefit Christy Saragih',
  'Fullstack Developer',
  'Bachelor of Applied Science in Software Engineering Technology from IPB University with a GPA of 3.79. Experienced in developing scalable web applications using modern stacks like Next.js, React, Angular, Express with TypeScript, and Golang.',
  'bennefit.19@gmail.com',
  'Bogor, Indonesia',
  true
)
on conflict (id) do nothing;

insert into social_links (platform, url, sort_order) values
  ('email',    'mailto:bennefit.19@gmail.com', 1),
  ('linkedin', 'https://linkedin.com/in/bennefit-christy-saragih', 2),
  ('github',   'https://github.com/christ-saragih', 3)
on conflict do nothing;

-- Contoh beberapa technologies (lengkapi/seed sisanya lewat admin nanti)
insert into technologies (name, slug, category, sort_order) values
  ('React.js',     'react-js',     'frontend', 1),
  ('Next.js',      'next-js',      'frontend', 2),
  ('Angular',      'angular',      'frontend', 3),
  ('TypeScript',   'typescript',   'frontend', 4),
  ('Tailwind CSS', 'tailwind-css', 'frontend', 5),
  ('Node.js',      'node-js',      'backend',  6),
  ('Express.js',   'express-js',   'backend',  7),
  ('Golang',       'golang',       'backend',  8),
  ('Laravel',      'laravel',      'backend',  9),
  ('PostgreSQL',   'postgresql',   'database', 10),
  ('MySQL',        'mysql',        'database', 11),
  ('Prisma ORM',   'prisma-orm',   'database', 12),
  ('Git',          'git',          'tools',    13),
  ('Figma',        'figma',        'tools',    14)
on conflict (name) do nothing;

-- =============================================================================
--  SELESAI. Verifikasi cepat:
--    select tablename from pg_tables where schemaname = 'public' order by 1;
-- =============================================================================
