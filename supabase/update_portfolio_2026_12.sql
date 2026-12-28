-- =============================================================================
--  UPDATE KONTEN — DESEMBER 2026
--  Reposisi: Full-Stack Developer & Data Engineer, terbuka untuk side project.
--  Sumber isi: CV terbaru (cv_bennefit-christy-saragih.pdf).
--
--  URUTAN (satu file per Run di SQL Editor):
--    1. migration_data_category.sql
--    2. seed_akd_projects.sql
--    3. file ini
--  Aman dijalankan ulang. Semua perubahan di file ini dibungkus satu transaksi.
--
--  Menjalankan ulang file ini MEMPERBARUI teks yang sudah ada di database, jadi
--  suntingan teks yang dibuat langsung di Supabase akan tertimpa. Gambar, urutan,
--  dan status tayang project tidak disentuh oleh insert project.
--
--  Gambar Wedding Invitation dan Boocinz TIDAK diatur di sini. Setelah file ini, jalankan:
--      npm run sync-images              (pratinjau)
--      npm run sync-images -- --apply   (upload + isi thumbnail & galeri)
-- =============================================================================
begin;

-- -------------------------------------------------------------------
-- 1. PROFILE
-- -------------------------------------------------------------------
update profile set
  headline = 'Full-Stack Developer & Data Engineer',
  bio      = 'I build web apps and the data systems behind them, from internal platforms and approval workflows to ETL pipelines and dashboards. Currently IT Data Engineer at PT ABC Kogen Dairy, and open to freelance projects and collaborations.',
  location = 'Jakarta, Indonesia',
  available_for_work = true
where id = true;


-- -------------------------------------------------------------------
-- 2. EXPERIENCES — samakan dengan CV terbaru
--    (PT ABC Kogen Dairy diisi oleh seed_akd_projects.sql)
-- -------------------------------------------------------------------
update experiences set
  role_title = 'Full-Stack Developer',
  highlights = array[
    'Engineered a centralized meal management system for 1,500+ employees, integrating RFID-based validation for accurate shift tracking and automated meal data reconciliation.',
    'Launched Sisuka AI, a public-facing chatbot on OpenAI + Dify answering company FAQs, with speech-to-text, suggested replies, auto follow-up, and satisfaction feedback.',
    'Developed DPIA App, a centralized system for compliance with Indonesia''s PDP Law, covering data protection assessments and audit trails.',
    'Delivered AI Management, an internal platform for curating AI knowledge bases, documents, and role-based user access.',
    'Integrated data pipelines with Metabase to embed automated reporting in operational applications, eliminating manual data extraction.'
  ]
where company_name = 'PT Amerta Indah Otsuka';

update experiences set
  role_title = 'Full-Stack Developer',
  highlights = array[
    'Developed a fully functional MVP for a quail business investment platform.',
    'Integrated the Midtrans Snap payment gateway to handle investment transactions and automated status updates.',
    'Architected the end-to-end solution with React, Express JS, and Sequelize, translating business logic into secure RESTful APIs for investment data management.'
  ]
where company_name = 'PT Sukaharja Quail Indonesia';

update experiences set
  role_title = 'Full-Stack Developer',
  highlights = array[
    'Engineered a functional proof of concept for the SNI Award platform, digitalizing complex company assessment and scoring workflows into one centralized system.',
    'Architected the MySQL database schema and built the core Laravel backend to securely manage applicant data, evaluation matrices, and scoring metrics.'
  ]
where company_name = 'Badan Standardisasi Nasional';


-- -------------------------------------------------------------------
-- 3. TECHNOLOGIES → section Technical Skills
-- -------------------------------------------------------------------
insert into technologies (name, slug, category, is_featured, sort_order) values
  ('Astro',            'astro',            'frontend', true, 4),
  ('Fiber',            'fiber',            'backend',  true, 8),
  ('Django',           'django',           'backend',  true, 10),
  ('Python',           'python',           'data',     true, 28),
  ('Apache Airflow',   'apache-airflow',   'data',     true, 30),
  ('ETL/ELT Pipelines','etl-elt-pipelines','data',     true, 31),
  ('BigQuery',         'bigquery',         'data',     true, 45),
  ('Metabase',         'metabase',         'data',     true, 46),
  ('Power BI',         'power-bi',         'data',     true, 47),
  ('Supabase',         'supabase',         'database', true, 44),
  ('Redis',            'redis',            'database', true, 45)
on conflict (slug) do update set
  category    = excluded.category,
  is_featured = excluded.is_featured,
  sort_order  = excluded.sort_order;

-- Tidak dihapus: masih dipakai sebagai tech stack di experience/project.
update technologies set is_featured = false
where slug in ('html5', 'css3', 'vs-code', 'notion', 'jasmine', 'karma');

insert into experience_technologies (experience_id, technology_id)
select e.id, t.id
from experiences e
join technologies t on t.slug = 'metabase'
where e.company_name = 'PT Amerta Indah Otsuka'
on conflict do nothing;

insert into experience_technologies (experience_id, technology_id)
select e.id, t.id
from experiences e
join technologies t on t.slug = 'midtrans'
where e.company_name = 'PT Sukaharja Quail Indonesia'
on conflict do nothing;


-- -------------------------------------------------------------------
-- 4. PROJECT BARU
-- -------------------------------------------------------------------
insert into projects (slug, title, summary, overview, metrics, category, role_title, location, start_date, demo_url, is_featured, sort_order)
values (
  'wedding-invitation',
  'Wedding Invitation Web App',
  'A digital wedding invitation with its own admin panel, built and shipped for an actual wedding.',
  array[
    'Personalized invitation link for every guest, across two selectable templates.',
    'Event schedule, Leaflet venue map, photo gallery, digital gift options, and RSVP with guest wishes.',
    'Admin panel behind authentication for guest management, with Excel bulk import and WhatsApp message generation.',
    'RSVP and wishes moderation, plus master data for events, gallery, gift items, and site configuration.'
  ],
  '[{"label":"Invitation templates","value":"2"},
    {"label":"PostgreSQL tables","value":"11"}]'::jsonb,
  'personal', 'Full-Stack Developer', 'Jakarta', date '2026-07-01',
  'https://web-wedding-abang.vercel.app/',
  true, 2
)
on conflict (slug) do update set
  title           = excluded.title,
  summary         = excluded.summary,
  overview        = excluded.overview,
  metrics         = excluded.metrics,
  category        = excluded.category,
  role_title      = excluded.role_title,
  location        = excluded.location,
  start_date      = excluded.start_date,
  demo_url        = excluded.demo_url;

insert into projects (slug, title, summary, overview, category, role_title, location, start_date, is_featured, sort_order)
values (
  'project-management-system',
  'Project Management System',
  'A project management application with a Golang and Fiber backend and a React interface.',
  array[
    'Golang and Fiber backend for fast request handling, exposed through a clean RESTful API.',
    'Task management, real-time project status tracking, and team collaboration.',
    'Responsive React interface backed by PostgreSQL for complex data relations.'
  ],
  'personal', 'Full-Stack Developer', 'Jakarta', date '2026-01-01',
  false, 4
)
on conflict (slug) do update set
  title           = excluded.title,
  summary         = excluded.summary,
  overview        = excluded.overview,
  category        = excluded.category,
  role_title      = excluded.role_title,
  location        = excluded.location,
  start_date      = excluded.start_date;

insert into technologies (name, slug, category, is_featured, sort_order) values
  ('Better Auth',   'better-auth',   'backend', false, 32),
  ('Cloudflare R2', 'cloudflare-r2', 'tools',   false, 67),
  ('Vitest',        'vitest',        'tools',   false, 68)
on conflict do nothing;

-- Boocinz: fakta diambil dari repo boocinz-app dan demo live (28 Des 2026).
-- Repo-nya private, jadi repo_url sengaja kosong.
insert into projects (
  slug, title, summary, overview, situation, task, contributions, results, metrics,
  challenges, lessons, category, role_title, location, start_date, demo_url, is_featured, sort_order
)
values (
  'boocinz',
  'Boocinz',
  'A mobile-first web app for making playful, shareable pages: ask someone a big question, wrap a digital gift, or run a group Christmas gift game, all through one link and without signing up.',
  array[
    'Yes/No pages where the "No" button runs away, shrinks, and changes its text until it gives up.',
    'Digital gifts called Kadoin, with photos, voice notes, background music, and scheduled opening.',
    'Group modes: a Christmas tree where friends guess who left each gift, and a New Year sky of wishes.',
    'Result pages that show when the recipient answered, how often they tried "No", and how long they thought.',
    'Admin panel for templates, content reports, analytics, users, roles, and audit logs.'
  ],

  'Joke pages with a runaway "No" button go viral every year, but most are code repositories that have to be forked and deployed. They all look alike, and the sender never finds out what happened after sharing the link.',

  'Turn that idea into a product anyone can use from a phone in a few minutes: no account, a look that fits the moment, and a result to talk about afterwards.',

  array[
    'Designed and built the whole product alone, from product requirements and design system to database, admin panel, and deployment.',
    'Built the creator flow in Next.js and React: template gallery, editor with live preview and autosave, publishing, and sharing with generated link previews.',
    'Built the recipient pages, including tearing through gift wrap layers, chasing a runaway gift, and guessing the sender in the group game.',
    'Created a template engine that stores HTML, CSS, and JavaScript in the database, so new designs are previewed and published from the admin panel.',
    'Modelled the data in PostgreSQL with hand-written migrations and row-level security on all 27 application tables.',
    'Built the admin panel with role-based access, content moderation, first-party funnel analytics, and an audit log.'
  ],

  array[
    'Live and free to use, with 6 Yes/No templates and 5 Kadoin formats.',
    'New seasonal designs, such as the Valentine gift, can be published from the admin panel without a deployment.',
    'Pages that were already sent keep their original design when a template is edited.',
    '640 automated tests, including access rules tested against a real PostgreSQL engine, run in CI on every pull request.'
  ],

  '[{"label":"Yes/No templates","value":"6"},
    {"label":"Kadoin formats","value":"5"},
    {"label":"Automated tests","value":"640"},
    {"label":"Tables with RLS","value":"27"}]'::jsonb,

  '[
    {
      "title": "New designs without a deployment",
      "problem": "In the first version every template was a React component. Seasonal moments such as Christmas or Valentine have tight dates, and each new design meant writing code and deploying again.",
      "approach": "Turned templates into versioned data that the admin panel can edit, preview, and publish. The platform keeps the game rules, tracking, and safety features, and each sent page stays pinned to the version it was made with.",
      "outcome": "A new look is published from the admin panel, and pages people have already sent do not change."
    },
    {
      "title": "Running template code safely",
      "problem": "Templates may contain their own JavaScript, and they run on pages opened by strangers.",
      "approach": "Sanitized the markup, isolated templates in Shadow DOM, limited who may publish scripts, and applied a per-request content security policy that blocks connections to other origins.",
      "outcome": "Templates can be animated and playful without being able to send visitor data elsewhere."
    },
    {
      "title": "Ownership without accounts",
      "problem": "Asking people to register for something they may use once would lose them, but creators still need private access to their own pages and results.",
      "approach": "Gave each creator a signed anonymous identity in a secure cookie and passed it to PostgreSQL, where row-level security decides which rows it can read or change.",
      "outcome": "Creators manage their pages without signing up, and the database enforces access even if application code misses a check."
    }
  ]'::jsonb,

  array[
    'Separating what the platform controls from what a template may change made both safer and faster to extend.',
    'Putting access rules in the database makes them testable in one place instead of being repeated in every query.'
  ],

  'personal', 'Full-Stack Developer', 'Jakarta', date '2026-11-01',
  'https://boocinz-app.vercel.app/',
  true, 2
)
on conflict (slug) do update set
  title           = excluded.title,
  summary         = excluded.summary,
  overview        = excluded.overview,
  situation       = excluded.situation,
  task            = excluded.task,
  contributions   = excluded.contributions,
  results         = excluded.results,
  metrics         = excluded.metrics,
  challenges      = excluded.challenges,
  lessons         = excluded.lessons,
  category        = excluded.category,
  role_title      = excluded.role_title,
  location        = excluded.location,
  start_date      = excluded.start_date,
  demo_url        = excluded.demo_url;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord
from (values
  ('wedding-invitation'::text, 'astro'::text, 1),
  ('wedding-invitation', 'react-js', 2),
  ('wedding-invitation', 'typescript', 3),
  ('wedding-invitation', 'supabase', 4),
  ('wedding-invitation', 'tailwind-css', 5),
  ('boocinz', 'next-js', 1),
  ('boocinz', 'react-js', 2),
  ('boocinz', 'typescript', 3),
  ('boocinz', 'tailwind-css', 4),
  ('boocinz', 'postgresql', 5),
  ('boocinz', 'prisma-orm', 6),
  ('boocinz', 'better-auth', 7),
  ('boocinz', 'cloudflare-r2', 8),
  ('boocinz', 'vitest', 9),
  ('project-management-system', 'golang', 1),
  ('project-management-system', 'fiber', 2),
  ('project-management-system', 'react-js', 3),
  ('project-management-system', 'postgresql', 4)
) as v(project_slug, tech_slug, ord)
join projects p     on p.slug = v.project_slug
join technologies t on t.slug = v.tech_slug
on conflict do nothing;


-- -------------------------------------------------------------------
-- 5. PROJECT LAMA — urutan, link rusak, visibilitas
--    Homepage menampilkan 3 project featured pertama menurut sort_order.
-- -------------------------------------------------------------------
update projects p set sort_order = v.ord, is_featured = v.featured
from (values
  ('kinsight'::text,              1, true),
  ('boocinz',                     2, true),
  ('automakin',                   3, true),
  ('wedding-invitation',          4, true),
  ('project-management-system',   5, false),
  ('sisuka-ai',                   6, false),
  ('ai-management',               7, false),
  ('canteen-app',                 8, false),
  ('dpia-app',                    9, false),
  ('streamy',                    10, false),
  ('talasgo',                    11, false),
  ('kosanku',                    12, false)
) as v(slug, ord, featured)
where p.slug = v.slug;

update projects set role_title = 'Full-Stack Developer'
where role_title = 'Fullstack Developer';

-- Demo Streamy 404 (dicek 2026-12-28); repo-nya masih bisa dibuka.
update projects set demo_url = null
where slug = 'streamy' and demo_url = 'https://streamy-demo.vercel.app';

update projects set gallery_url = null
where gallery_url like '%REPLACE_WITH_FOLDER_ID%';

-- Disembunyikan, bukan dihapus. Kembalikan dengan is_published = true.
update projects set is_published = false
where slug in ('talasgo', 'kosanku');

update projects set
  metrics = '[{"label":"Employees","value":"1,500+"},
              {"label":"Shifts covered","value":"3"}]'::jsonb
where slug = 'canteen-app';


-- -------------------------------------------------------------------
-- 6. CERTIFICATIONS
-- -------------------------------------------------------------------
insert into certifications (name, issuer, issue_date, expiry_date, sort_order)
select v.name, v.issuer, v.issue_date, v.expiry_date, v.ord
from (values
  ('Learn Back-End for Beginners with Python'::text, 'Dicoding'::text, date '2026-04-01', date '2029-04-30', 1),
  ('Basic Data Engineering (+ Docker, SQL, Airflow, Projects)', 'Udemy', date '2026-03-01', date '2029-03-31', 2)
) as v(name, issuer, issue_date, expiry_date, ord)
where not exists (select 1 from certifications c where c.name = v.name);

update certifications c set sort_order = v.ord
from (values
  ('Junior Web Developer'::text,                  3),
  ('Vocational School Graduate Academy',          4),
  ('Learn to Build Web Apps with React',          5),
  ('Learn to Build Front-End Web for Beginners',  6)
) as v(name, ord)
where c.name = v.name;

-- Kedaluwarsa 29 Mei 2026 dan sudah tidak ada di CV.
update certifications set is_published = false
where name = 'Learn to Back-End Beginner with JavaScript';

commit;

-- =============================================================================
--  Verifikasi:
--    select headline, location from profile;
--    select slug, sort_order, is_featured, is_published, demo_url
--    from projects order by sort_order;
--    select category, string_agg(name, ', ' order by sort_order)
--    from technologies where is_featured group by category;
-- =============================================================================
