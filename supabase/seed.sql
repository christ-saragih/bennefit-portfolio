-- =============================================================================
--  PORTFOLIO — SEED DATA (migrasi dari constants.ts ke skema ternormalisasi)
--  Jalankan SETELAH `schema.sql`. Aman dijalankan ulang (idempotent).
--
--  PRASYARAT FILE STORAGE — upload file ke bucket dengan path persis berikut
--  (lihat juga scripts/upload-assets.mjs untuk otomatisasi):
--    bucket  avatars   : profile.jpeg
--    bucket  documents : CV_BennefitChristySaragih.pdf
--    bucket  logos     : companies/otsuka.svg, companies/sukaquail.svg, companies/bsn.svg
--    bucket  projects  : <slug>/<file>  → sisuka-ai/1.png, ai-management/2.png, dst.
-- =============================================================================

-- -------------------------------------------------------------------
-- PROFILE — lengkapi path file (baris profil sudah dibuat oleh schema.sql)
-- -------------------------------------------------------------------
update profile set
  avatar_path = 'profile.jpeg',
  cv_path     = 'CV_BennefitChristySaragih.pdf'
where id = true;

-- -------------------------------------------------------------------
-- ORGANIZATIONS
-- -------------------------------------------------------------------
insert into organizations (name, slug, logo_path, location) values
  ('PT Amerta Indah Otsuka',       'otsuka',    'companies/otsuka.svg',    'Sukabumi'),
  ('PT Sukaharja Quail Indonesia', 'sukaquail', 'companies/sukaquail.svg', 'Bogor'),
  ('Badan Standardisasi Nasional', 'bsn',       'companies/bsn.svg',       'Jakarta')
on conflict (slug) do nothing;

-- -------------------------------------------------------------------
-- TECHNOLOGIES (sumber tunggal: Skills + tech stack). is_featured=true → muncul
-- di section Skills. Yang khusus project (OpenAI, Dify, RFID, …) → is_featured=false.
-- -------------------------------------------------------------------
insert into technologies (name, slug, category, is_featured, sort_order) values
  ('React.js',      'react-js',      'frontend', true,  1),
  ('Next.js',       'next-js',       'frontend', true,  2),
  ('Angular',       'angular',       'frontend', true,  3),
  ('TypeScript',    'typescript',    'frontend', true,  4),
  ('Flutter',       'flutter',       'frontend', true,  5),
  ('Tailwind CSS',  'tailwind-css',  'frontend', true,  6),
  ('Bootstrap',     'bootstrap',     'frontend', true,  7),
  ('HTML5',         'html5',         'frontend', true,  8),
  ('CSS3',          'css3',          'frontend', true,  9),
  ('JavaScript',    'javascript',    'frontend', false, 10),
  ('Inertia.js',    'inertia-js',    'frontend', false, 11),
  ('Node.js',       'node-js',       'backend',  true,  20),
  ('Express.js',    'express-js',    'backend',  true,  21),
  ('Golang',        'golang',        'backend',  true,  22),
  ('Laravel',       'laravel',       'backend',  true,  23),
  ('Laravel Breeze','laravel-breeze','backend',  false, 24),
  ('PHP',           'php',           'backend',  false, 25),
  ('OpenAI',        'openai',        'backend',  false, 26),
  ('Dify',          'dify',          'backend',  false, 27),
  ('PostgreSQL',    'postgresql',    'database', true,  40),
  ('MySQL',         'mysql',         'database', true,  41),
  ('MongoDB',       'mongodb',       'database', true,  42),
  ('Sequelize ORM', 'sequelize-orm', 'database', true,  43),
  ('Prisma ORM',    'prisma-orm',    'database', true,  44),
  ('Git',           'git',           'tools',    true,  60),
  ('GitHub',        'github',        'tools',    true,  61),
  ('GitLab',        'gitlab',        'tools',    true,  62),
  ('VS Code',       'vs-code',       'tools',    true,  63),
  ('Figma',         'figma',         'tools',    true,  64),
  ('Notion',        'notion',        'tools',    true,  65),
  ('Postman',       'postman',       'tools',    true,  66),
  ('Jasmine',       'jasmine',       'tools',    true,  67),
  ('Karma',         'karma',         'tools',    true,  68),
  ('AI Agents',     'ai-agents',     'tools',    true,  69),
  ('Midtrans',      'midtrans',      'tools',    false, 70),
  ('RFID',          'rfid',          'tools',    false, 71)
on conflict (slug) do nothing;

-- -------------------------------------------------------------------
-- EXPERIENCES
-- -------------------------------------------------------------------
insert into experiences (organization_id, company_name, role_title, employment_type, location, start_date, end_date, is_current, highlights, sort_order)
select o.id, 'PT Amerta Indah Otsuka', 'Fullstack Developer', 'internship', 'Sukabumi', date '2025-01-01', date '2026-01-31', false,
  array[
    'Developed and maintained AI Management app for managing AI knowledge and user access roles.',
    'Developed Sisuka AI, an interactive public chatbot powered by OpenAI + Dify with speech-to-text and auto follow-up features.',
    'Developed Canteen App for employee meal planning with RFID-based validation.',
    'Developed DPIA App for UU 27/2022 compliance, streamlining assessments and risk mitigation.'
  ], 1
from organizations o
where o.slug = 'otsuka'
  and not exists (select 1 from experiences e where e.company_name = 'PT Amerta Indah Otsuka');

insert into experiences (organization_id, company_name, role_title, employment_type, location, start_date, end_date, is_current, highlights, sort_order)
select o.id, 'PT Sukaharja Quail Indonesia', 'Fullstack Developer', 'internship', 'Bogor', date '2024-07-01', date '2024-12-31', false,
  array[
    'Developed user interfaces using React.js and Tailwind CSS with reusable components.',
    'Implemented interactive features like modals, tabs, and dropdowns.',
    'Created RESTful APIs using Express JS and Sequelize ORM.',
    'Optimized components for responsive design across devices.'
  ], 2
from organizations o
where o.slug = 'sukaquail'
  and not exists (select 1 from experiences e where e.company_name = 'PT Sukaharja Quail Indonesia');

insert into experiences (organization_id, company_name, role_title, employment_type, location, start_date, end_date, is_current, highlights, sort_order)
select o.id, 'Badan Standardisasi Nasional', 'Fullstack Developer', 'internship', 'Jakarta', date '2024-02-01', date '2024-06-30', false,
  array[
    'Implemented responsive web interfaces using HTML, CSS, JavaScript, and Bootstrap.',
    'Integrated APIs into Laravel frontend templates.',
    'Built CRUD modules with Laravel + MySQL.',
    'Collaborated with UI/UX designers for accessible layouts.'
  ], 3
from organizations o
where o.slug = 'bsn'
  and not exists (select 1 from experiences e where e.company_name = 'Badan Standardisasi Nasional');

-- Experience ↔ Technologies
insert into experience_technologies (experience_id, technology_id)
select e.id, t.id
from experiences e
cross join (values ('angular'::text),('next-js'),('express-js'),('prisma-orm'),('bootstrap'),('tailwind-css'),('openai')) as v(slug)
join technologies t on t.slug = v.slug
where e.company_name = 'PT Amerta Indah Otsuka'
on conflict do nothing;

insert into experience_technologies (experience_id, technology_id)
select e.id, t.id
from experiences e
cross join (values ('react-js'::text),('tailwind-css'),('express-js'),('sequelize-orm'),('git')) as v(slug)
join technologies t on t.slug = v.slug
where e.company_name = 'PT Sukaharja Quail Indonesia'
on conflict do nothing;

insert into experience_technologies (experience_id, technology_id)
select e.id, t.id
from experiences e
cross join (values ('laravel'::text),('mysql'),('bootstrap'),('html5'),('css3')) as v(slug)
join technologies t on t.slug = v.slug
where e.company_name = 'Badan Standardisasi Nasional'
on conflict do nothing;

-- -------------------------------------------------------------------
-- EDUCATION
-- -------------------------------------------------------------------
insert into education (institution, degree, field_of_study, location, start_date, end_date, is_current, gpa, gpa_scale, sort_order)
select 'IPB University', 'Bachelor of Applied Science', 'Software Engineering Technology', 'Bogor',
       date '2021-08-01', date '2025-08-31', false, 3.79, 4.00, 1
where not exists (select 1 from education where institution = 'IPB University');

-- -------------------------------------------------------------------
-- CERTIFICATIONS
-- -------------------------------------------------------------------
insert into certifications (name, issuer, issue_date, expiry_date, sort_order)
select c.name, c.issuer, c.issue_date, c.expiry_date, c.sort_order
from (values
  ('Junior Web Developer', 'Indonesian Professional Certification Authority (BNSP)', date '2024-10-01', date '2027-10-31', 1),
  ('Vocational School Graduate Academy', 'Digital Talent Scholarship', date '2024-07-01', null::date, 2),
  ('Learn to Build Web Apps with React', 'Dicoding', date '2024-07-01', date '2027-07-31', 3),
  ('Learn to Build Front-End Web for Beginners', 'Dicoding', date '2024-03-01', date '2027-03-31', 4),
  ('Learn to Back-End Beginner with JavaScript', 'Dicoding', date '2023-05-01', date '2026-05-31', 5)
) as c(name, issuer, issue_date, expiry_date, sort_order)
where not exists (select 1 from certifications);

-- -------------------------------------------------------------------
-- PROJECTS  (internship → organization Otsuka; personal → tanpa organization)
-- -------------------------------------------------------------------
insert into projects (slug, title, overview, category, role_title, organization_id, location, start_date, thumbnail_path, gallery_url, is_featured, sort_order)
select 'sisuka-ai', 'Sisuka AI',
  array[
    'Interactive public chatbot powered by OpenAI and Dify to answer company-related FAQs.',
    'Integrated speech-to-text functionality for better accessibility.',
    'Implemented suggested replies and auto follow-up features to enhance conversation flow.',
    'Built user satisfaction feedback mechanisms to monitor and improve bot performance.'
  ], 'internship'::project_category, 'Fullstack Developer', o.id, 'Sukabumi', date '2025-01-01', 'sisuka-ai/1.png', null, true, 1
from organizations o where o.slug = 'otsuka'
on conflict (slug) do nothing;

insert into projects (slug, title, overview, category, role_title, organization_id, location, start_date, thumbnail_path, is_featured, sort_order)
select 'ai-management', 'AI Management',
  array[
    'Internal application for managing AI knowledge bases and documents.',
    'Implemented comprehensive user access role management.',
    'Streamlined the workflow for updating and maintaining corporate AI resources.'
  ], 'internship'::project_category, 'Fullstack Developer', o.id, 'Sukabumi', date '2025-01-01', 'ai-management/1.png', true, 2
from organizations o where o.slug = 'otsuka'
on conflict (slug) do nothing;

insert into projects (slug, title, overview, category, role_title, organization_id, location, start_date, thumbnail_path, is_featured, sort_order)
select 'canteen-app', 'Canteen App',
  array[
    'Integrated application for managing employee meal planning.',
    'Implemented actual meal data tracking with RFID-based validation.',
    'Created checklist interfaces for canteen staff to verify meal distribution.',
    'Improved accuracy of meal provisioning and reduced food waste.'
  ], 'internship'::project_category, 'Fullstack Developer', o.id, 'Sukabumi', date '2025-01-01', 'canteen-app/1.png', true, 3
from organizations o where o.slug = 'otsuka'
on conflict (slug) do nothing;

insert into projects (slug, title, overview, category, role_title, organization_id, location, start_date, thumbnail_path, gallery_url, is_featured, sort_order)
select 'dpia-app', 'DPIA App',
  array[
    'Centralized system for UU 27/2022 (Personal Data Protection) compliance.',
    'Streamlines data protection impact assessments replacing manual workflows.',
    'Mitigates personal-data risks through structured audit trails.',
    'Generates regulatory reports automatically.'
  ], 'internship'::project_category, 'Fullstack Developer', o.id, 'Sukabumi', date '2025-01-01', 'dpia-app/1.png',
  'https://drive.google.com/drive/folders/REPLACE_WITH_FOLDER_ID', false, 4
from organizations o where o.slug = 'otsuka'
on conflict (slug) do nothing;

insert into projects (slug, title, overview, category, role_title, location, start_date, demo_url, repo_url, is_featured, sort_order)
select 'streamy', 'Streamy',
  array[
    'Integrated project with Midtrans Snap payment gateway for secure transactions.',
    'Implemented a robust authentication system using Laravel Breeze for user registration and login.',
    'Developed CRUD and restore features using Laravel Inertia React.js for movie data management.'
  ], 'personal'::project_category, 'Fullstack Developer', 'Bogor', date '2024-09-01',
  'https://streamy-demo.vercel.app', 'https://github.com/christ-saragih/streamy', false, 5
on conflict (slug) do nothing;

insert into projects (slug, title, overview, category, role_title, location, start_date, repo_url, is_featured, sort_order)
select 'talasgo', 'TalasGo',
  array[
    'Designed software systems including Use Case, ERD, and Class Diagrams.',
    'Developed CRUD features using Native PHP and MySQL to manage product and article data.',
    'Implemented search, pagination, and detailed view features for product and article data.',
    'Collaborated on responsive UI design using Bootstrap.'
  ], 'personal'::project_category, 'Fullstack Developer', 'Bogor', date '2023-11-01',
  'https://github.com/christ-saragih/talasgo', false, 6
on conflict (slug) do nothing;

insert into projects (slug, title, overview, category, role_title, location, start_date, is_featured, sort_order)
select 'kosanku', 'Kosanku',
  array[
    'Collaborated in the development of responsive user interfaces.',
    'Developed a room booking form feature that automatically redirects users to WhatsApp with pre-filled messages.',
    'Optimized layout for mobile and desktop viewing.'
  ], 'personal'::project_category, 'Front-End Developer', 'Bogor', date '2023-06-01', false, 7
on conflict (slug) do nothing;

-- Project galleries (hanya project yang punya file gambar nyata)
insert into project_images (project_id, storage_path, sort_order, alt_text)
select p.id, v.path, v.ord, p.title || ' screenshot ' || v.ord
from projects p
cross join (values ('sisuka-ai/2.png'::text, 1)) as v(path, ord)
where p.slug = 'sisuka-ai'
  and not exists (select 1 from project_images pi where pi.project_id = p.id and pi.storage_path = v.path);

insert into project_images (project_id, storage_path, sort_order, alt_text)
select p.id, v.path, v.ord, p.title || ' screenshot ' || v.ord
from projects p
cross join (values ('ai-management/2.png'::text,1),('ai-management/3.png',2),('ai-management/4.png',3)) as v(path, ord)
where p.slug = 'ai-management'
  and not exists (select 1 from project_images pi where pi.project_id = p.id and pi.storage_path = v.path);

insert into project_images (project_id, storage_path, sort_order, alt_text)
select p.id, v.path, v.ord, p.title || ' screenshot ' || v.ord
from projects p
cross join (values ('canteen-app/2.png'::text,1),('canteen-app/3.png',2),('canteen-app/4.png',3)) as v(path, ord)
where p.slug = 'canteen-app'
  and not exists (select 1 from project_images pi where pi.project_id = p.id and pi.storage_path = v.path);

insert into project_images (project_id, storage_path, sort_order, alt_text)
select p.id, v.path, v.ord, p.title || ' screenshot ' || v.ord
from projects p
cross join (values ('dpia-app/2.png'::text,1),('dpia-app/3.png',2),('dpia-app/4.png',3),('dpia-app/5.png',4),('dpia-app/6.png',5)) as v(path, ord)
where p.slug = 'dpia-app'
  and not exists (select 1 from project_images pi where pi.project_id = p.id and pi.storage_path = v.path);

-- Project ↔ Technologies
insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord from projects p
cross join (values ('next-js'::text,1),('tailwind-css',2),('express-js',3),('prisma-orm',4),('openai',5),('dify',6)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'sisuka-ai' on conflict do nothing;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord from projects p
cross join (values ('angular'::text,1),('bootstrap',2),('express-js',3),('prisma-orm',4)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'ai-management' on conflict do nothing;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord from projects p
cross join (values ('angular'::text,1),('bootstrap',2),('express-js',3),('prisma-orm',4),('rfid',5)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'canteen-app' on conflict do nothing;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord from projects p
cross join (values ('angular'::text,1),('bootstrap',2),('express-js',3),('prisma-orm',4)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'dpia-app' on conflict do nothing;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord from projects p
cross join (values ('react-js'::text,1),('tailwind-css',2),('laravel-breeze',3),('inertia-js',4),('midtrans',5)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'streamy' on conflict do nothing;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord from projects p
cross join (values ('php'::text,1),('mysql',2),('html5',3),('css3',4),('bootstrap',5),('javascript',6)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'talasgo' on conflict do nothing;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord from projects p
cross join (values ('html5'::text,1),('css3',2),('bootstrap',3),('javascript',4)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'kosanku' on conflict do nothing;

-- =============================================================================
--  Verifikasi cepat:
--    select 'projects' t, count(*) from projects
--    union all select 'experiences', count(*) from experiences
--    union all select 'technologies', count(*) from technologies
--    union all select 'project_images', count(*) from project_images;
-- =============================================================================
