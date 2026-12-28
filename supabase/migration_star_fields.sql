-- =============================================================================
--  MIGRASI — STAR fields untuk `projects` + caption galeri
--  Bennefit Christy Saragih — Fullstack Developer Portfolio
--
--  Jalankan SEKALI di database yang SUDAH ada (Dashboard → SQL Editor → New query).
--  Aman dijalankan ulang (idempotent). Untuk database BARU tidak perlu file ini —
--  `schema.sql` sudah memuat kolom-kolom di bawah.
--
--  Latar: `overview text[]` membuat semua kalimat punya bobot yang sama, sehingga
--  halaman detail tidak punya narasi. Kolom baru memecahnya mengikuti kerangka
--  STAR — Situation, Task, Action, Result — yang sudah dikenal recruiter dan
--  sekaligus bisa dipakai ulang untuk CV serta jawaban interview.
-- =============================================================================

alter table projects
  add column if not exists situation       text,      -- S: konteks & masalah (prosa)
  add column if not exists task            text,      -- T: mandat / tujuan (prosa)
  add column if not exists contributions   text[]  not null default '{}',  -- A: orang pertama
  add column if not exists results         text[]  not null default '{}',  -- R: naratif hasil
  add column if not exists metrics         jsonb   not null default '[]'::jsonb,
  add column if not exists challenges      jsonb   not null default '[]'::jsonb,
  add column if not exists lessons         text[]  not null default '{}',
  add column if not exists team_size       smallint,
  add column if not exists is_confidential boolean not null default false;

comment on column projects.situation       is 'STAR/S — konteks & masalah yang melatarbelakangi project.';
comment on column projects.task            is 'STAR/T — mandat atau tujuan yang diberikan kepada saya.';
comment on column projects.contributions   is 'STAR/A — kontribusi spesifik, ditulis orang pertama ("Membangun…", bukan "Kami…").';
comment on column projects.results         is 'STAR/R — hasil naratif. Hanya klaim yang bisa dipertanggungjawabkan.';
comment on column projects.metrics         is 'STAR/R — angka untuk strip metrik: [{"label":"…","value":"…"}]. Kosongkan bila tidak terukur.';
comment on column projects.challenges      is 'Lapis teknis (STAR mikro): [{"title":"…","problem":"…","approach":"…","outcome":"…"}]';
comment on column projects.lessons         is 'Pelajaran yang diambil — sinyal refleksi untuk technical interviewer.';
comment on column projects.is_confidential is 'Project internal/NDA: tampilkan badge & jelaskan kenapa tidak ada repo/demo publik.';

-- Jaga bentuk jsonb tetap array (drop-then-add supaya idempotent)
alter table projects drop constraint if exists projects_metrics_chk;
alter table projects add  constraint projects_metrics_chk
  check (jsonb_typeof(metrics) = 'array');

alter table projects drop constraint if exists projects_challenges_chk;
alter table projects add  constraint projects_challenges_chk
  check (jsonb_typeof(challenges) = 'array');

alter table projects drop constraint if exists projects_team_size_chk;
alter table projects add  constraint projects_team_size_chk
  check (team_size is null or team_size > 0);

-- `project_images.caption` sudah ada sejak schema awal tetapi belum pernah
-- diisi maupun dirender. Mulai sekarang dipakai sebagai keterangan galeri.
comment on column project_images.caption is 'Keterangan singkat 1 kalimat: apa yang ditunjukkan screenshot ini.';
