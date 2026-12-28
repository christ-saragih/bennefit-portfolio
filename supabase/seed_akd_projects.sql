-- =============================================================================
--  SEED — PT ABC KOGEN DAIRY (IT Data Engineer) + 2 PROJECT BARU
--    · AutomaKIN — web automation & config-driven data pipeline platform
--    · KINsight  — sales demand planning (distributor CMO digitisation)
--
--  Jalankan SETELAH `migration_star_fields.sql` DAN `migration_data_category.sql`
--  (atau `schema.sql` untuk DB baru)
--  dan SETELAH `seed.sql`. Aman dijalankan ulang (idempotent).
--
--  Menjalankan ulang file ini MEMPERBARUI teks yang sudah ada di database, jadi
--  suntingan teks yang dibuat langsung di Supabase akan tertimpa. Gambar, urutan,
--  dan status tayang project tidak disentuh oleh insert project.
-- =============================================================================


-- -------------------------------------------------------------------
-- 1. ORGANIZATION
-- -------------------------------------------------------------------
insert into organizations (name, slug, location) values
  ('PT ABC Kogen Dairy', 'abc-kogen-dairy', 'Jakarta')
on conflict (slug) do nothing;


-- -------------------------------------------------------------------
-- 2. TECHNOLOGIES BARU
--    is_featured = true → ikut tampil di section "Skills".
-- -------------------------------------------------------------------
insert into technologies (name, slug, category, is_featured, sort_order) values
  ('Python',         'python',         'data',     true,  28),
  ('Bun',            'bun',            'backend',  false, 29),
  ('Socket.IO',      'socket-io',      'backend',  false, 30),
  ('Keycloak',       'keycloak',       'backend',  false, 31),
  ('BigQuery',       'bigquery',       'data',     true,  45),
  ('Knex',           'knex',           'database', false, 46),
  ('Apache Airflow', 'apache-airflow', 'data',     true,  30),
  ('Metabase',       'metabase',       'data',     true,  46),
  ('Puppeteer',      'puppeteer',      'tools',    true,  66)
on conflict (name) do nothing;


-- -------------------------------------------------------------------
-- 3. EXPERIENCE — sort_order 0 supaya tampil paling atas (yang lain 1–3)
-- -------------------------------------------------------------------
insert into experiences (organization_id, company_name, role_title, employment_type, location, start_date, end_date, is_current, highlights, sort_order)
select o.id, 'PT ABC Kogen Dairy', 'IT Data Engineer', 'full_time', 'Jakarta', date '2026-02-01', null, true,
  '{}', 0
from organizations o
where o.slug = 'abc-kogen-dairy'
  and not exists (select 1 from experiences e where e.company_name = 'PT ABC Kogen Dairy');

-- Poinnya diisi lewat update supaya ikut berubah saat file dijalankan ulang.
update experiences set
  highlights = array[
    'Architected and shipped an end-to-end internal data platform (Angular, Node.js/TypeScript REST API, PostgreSQL, Apache Airflow) that consolidated web scraping and ETL into one config-driven system, now running 29 automated workflows across 4,200+ executions.',
    'Built KINsight, a sales demand planning application digitising the distributor CMO workflow end to end across 5 role-based personas, surfacing SAP-sourced overdue receivables and credit-limit exposure at the approval step; delivered through UAT with all user-reported findings resolved.',
    'Replaced SAP Analytics Cloud with an in-house web BI stack, standing up 30+ curated PostgreSQL views served through Metabase behind 10+ custom dashboards (44 cards) covering stock, warehouse occupancy, freight order, material cost, and sparepart safety stock.',
    'Engineered a config-driven ETL framework spanning three source families (SharePoint Excel, API, and cross-database replication) and three warehouse targets (PostgreSQL, BigQuery, MySQL/MariaDB), letting non-technical users onboard new sources through the UI with zero code changes — scaling to 78 sources, 146 tables/endpoints, and 4,700+ mapped columns.',
    'Built the web console for a Puppeteer automation platform and improved its engine, adding SharePoint and Excel helpers, bulk triggers, API-key access, and clearer run logs.'
  ]
where company_name = 'PT ABC Kogen Dairy';

insert into experience_technologies (experience_id, technology_id)
select e.id, t.id
from experiences e
cross join (values ('angular'::text),('typescript'),('node-js'),('express-js'),('bun'),
                   ('postgresql'),('bigquery'),('mysql'),('prisma-orm'),('knex'),
                   ('apache-airflow'),('python'),('puppeteer'),('socket-io'),('keycloak'),('metabase')) as v(slug)
join technologies t on t.slug = v.slug
where e.company_name = 'PT ABC Kogen Dairy'
on conflict do nothing;


-- =============================================================================
--  4. PROJECT — AUTOMAKIN
--  sort_order negatif supaya tampil sebelum project lama (yang memakai 1–7).
-- =============================================================================
insert into projects (
  slug, title, summary, overview, situation, task, contributions, results, metrics,
  challenges, lessons, is_confidential, category, role_title, organization_id,
  location, start_date, is_featured, sort_order
)
select
  'automakin',
  'AutomaKIN',
  'An internal platform that runs web automation and ETL from one console: robots collect data from partner portals, and data pipelines are configured in the UI instead of being coded one by one.',
  array[
    'One web console for automation workflows, robots, runs, credentials, and data pipelines.',
    'Config-driven pipelines from SharePoint Excel, APIs, and other databases into PostgreSQL and BigQuery.',
    'Three-step pipeline wizard: source, table settings, then column mapping and row filters.',
    'Append, upsert, and truncate load modes, with cron schedules and pre/post tasks per source.',
    'Live run and robot status over WebSockets, with a log for every pipeline run.',
    'Data lineage diagrams from source to dashboard, and scheduled snapshots of warehouse views.',
    'Bilingual interface (English / Indonesian) with SSO and permission-based access.'
  ],

  -- S
  'Two kinds of repetitive work were slowing the data team down. Reports had to be collected from partner portals, each with its own login and export flow. And every new table in the warehouse needed its own pipeline, until there were 26 separate Airflow DAGs split by source, target, and trigger.',

  -- T
  'Bring both into one platform: give the automation robots a proper web console, and turn ETL from something engineers write into something users configure.',

  -- A
  array[
    'Built the Angular console end to end: workflow editor, run history, robot monitoring, credentials, shared scripts, TOTP generator, and a live dashboard over Socket.IO.',
    'Designed and built the config-driven ETL framework in Python and Apache Airflow, covering SharePoint Excel, REST APIs, and database-to-database replication.',
    'Built the pipeline wizard and its backend, where users set the sheet, load mode, conflict keys, column mapping with type casting, and row filters without writing code.',
    'Added multi-target loading, so one source is extracted once and written to several PostgreSQL or BigQuery targets, with errors isolated per target.',
    'Built the shared pipeline features: managed database connections, cron schedules, pre/post tasks, date-range reloads, group triggers, and run logs.',
    'Built the data lineage module: a catalog and interactive diagram that trace each dataset from its source, through robots, folders, and pipelines, to the final tables and dashboards.',
    'Built the snapshot module, which saves hourly or daily copies of warehouse views from a UI configuration, with a dry run before publishing and checks that prevent duplicate or partial captures.',
    'Improved and extended the Puppeteer automation engine on a foundation laid by a teammate: SharePoint and Excel helpers, bulk triggers, clearer run logs, and API-key access for other systems.',
    'Integrated Keycloak single sign-on.'
  ],

  -- R
  array[
    'The platform now runs 29 automated workflows across more than 4,200 executions.',
    'The ETL framework scaled to 78 sources, 146 tables and endpoints, and over 4,700 mapped columns, all onboarded through the UI.',
    'Three generic DAGs replaced 26 separate ones, so a fix or a new feature is made once instead of being copied across pipelines.',
    'Adding a data source is now a form to fill in rather than a pipeline to write.'
  ],

  '[{"label":"Automated workflows","value":"29"},
    {"label":"Executions","value":"4,200+"},
    {"label":"Sources onboarded","value":"78"},
    {"label":"Mapped columns","value":"4,700+"}]'::jsonb,

  '[
    {
      "title": "26 pipelines doing almost the same thing",
      "problem": "Pipelines were split by source, by target, and by how they were triggered. The same logic lived in many copies, and every fix had to be repeated in each of them.",
      "approach": "Moved the pipeline definition into configuration and wrote three generic DAGs, one per source family. Only the extractor differs. Target resolution, type conversion, loaders, run logs, scheduling, and pre/post tasks are shared.",
      "outcome": "Three DAGs replaced 26, and a new source needs configuration instead of code."
    },
    {
      "title": "One source, several destinations",
      "problem": "The same data was needed in more than one database, and running a separate pipeline per destination meant extracting it again each time.",
      "approach": "Stored targets as their own configuration. Each source is extracted once, then loaded to every active target separately, with its own error handling and run log.",
      "outcome": "One configuration feeds several databases, and a failure in one target does not stop the others."
    },
    {
      "title": "The same timestamp meant different things",
      "problem": "PostgreSQL, BigQuery, and MySQL store date-times differently, so one generic datetime type could end up as different hours depending on the target.",
      "approach": "Added explicit timezone handling, replaced the ambiguous type with clearer ones, and marked the old type as deprecated for new pipelines.",
      "outcome": "New pipelines state what a timestamp means instead of leaving it to each database."
    },
    {
      "title": "Documentation that goes stale",
      "problem": "Analysts need to know where a number comes from, but a hand-drawn data flow is out of date as soon as someone changes a pipeline.",
      "approach": "Derived the lineage graph from the workflow and pipeline configuration plus the PostgreSQL and BigQuery catalogs. Only the business notes and steps outside the platform are written by hand.",
      "outcome": "When a workflow or source is swapped, the diagram follows without anyone redrawing it."
    }
  ]'::jsonb,

  array[
    'Turning a bottleneck into a form beats making the bottleneck faster. The win was removing the engineer from routine work, not writing pipelines more quickly.',
    'In a shared framework, only the part that truly differs deserves its own code. Here that was the extractor.'
  ],

  true,
  'professional'::project_category,
  'Full-Stack & Data Engineer',
  o.id,
  'Jakarta',
  date '2026-03-01',
  true,
  -2
from organizations o
where o.slug = 'abc-kogen-dairy'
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
  is_confidential = excluded.is_confidential,
  category        = excluded.category,
  role_title      = excluded.role_title,
  organization_id = excluded.organization_id,
  location        = excluded.location,
  start_date      = excluded.start_date;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord
from projects p
cross join (values ('angular'::text,1),('typescript',2),('express-js',3),('python',4),
                   ('apache-airflow',5),('postgresql',6),('bigquery',7),('mysql',8),
                   ('puppeteer',9),('knex',10),('prisma-orm',11),('socket-io',12),
                   ('keycloak',13),('bun',14)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'automakin'
on conflict do nothing;


-- =============================================================================
--  5. PROJECT — KINSIGHT
-- =============================================================================
insert into projects (
  slug, title, summary, overview, situation, task, contributions, results, metrics,
  challenges, lessons, is_confidential, category, role_title, organization_id,
  location, start_date, is_featured, sort_order
)
select
  'kinsight',
  'KINsight',
  'A sales demand planning platform that digitises the distributor CMO workflow end to end — replenishment forecast, confirmation, multi-level approval, and delivery tracking — with live SAP finance risk surfaced at the moment of approval.',
  array[
    'Replenishment plan with Avg L3M, stock target, DSI, in-transit stock and ETA, and a recommended order quantity per distributor and product.',
    'CMO generation from an approved plan, auto-numbered and exported to Excel and PDF from a template.',
    'One-phase or two-phase confirmation, configurable per sub-region, with batch confirmation.',
    'Three-level approval chain, frozen at submit time, with reject, re-submit and undo.',
    'Overdue receivables and credit-limit exposure shown on the approval screen, computed with the pending CMO included.',
    'Delivery tracking from factory ETD to actual arrival, fed by automated scraping of two logistics providers.',
    'Built-in Workspace for project tracking, with Gantt charts, task dependencies, and a risk register.'
  ],

  -- S
  'The distributor Confirmed Monthly Order process ran on spreadsheets and email across five different roles. Nobody could see where an order actually stood, approvals left no reliable trail, and the finance picture that should govern a release — how much a distributor already owes and how close they are to their credit limit — lived in SAP, far from the person clicking approve.',

  -- T
  'Build one system covering the whole CMO lifecycle, with role-based access, a proper approval chain, and the finance risk presented at the decision point rather than looked up afterwards.',

  -- A
  array[
    'Built the replenishment plan module — average last-three-month sales, stock target and standard, DSI, in-transit stock with ETA, and a recommended order quantity per distributor and product, versioned by month.',
    'Built CMO generation from an approved plan, with auto-numbering and Excel/PDF export from a template.',
    'Built CMO confirmation for both direct and distribution flows, including batch confirmation and a one-phase or two-phase scheme configurable per sub-region.',
    'Implemented the multi-level approval workflow across five role-based personas, with approvers configurable per customer.',
    'Surfaced SAP-sourced overdue receivables and credit-limit exposure directly on the approval screen, computed with the pending CMO included, so each release decision is made against live finance risk.',
    'Built delivery tracking covering factory ETD, vessel ETD/ETA, and dooring ETA versus actual arrival, fed automatically by scraping two third-party logistics providers.',
    'Implemented row-level data scoping so each user sees only their area, sub-region, distributor group, or assigned customers, including external distributor accounts with their own login.',
    'Built Workspace, a project management module inside the app, with Gantt charts, task dependencies, weekly updates, a risk register, and requests to people outside the team.',
    'Added in-app issue reporting and login activity analytics to support users after launch.',
    'Took the application through UAT and resolved every user-reported finding.'
  ],

  -- R
  array[
    'The CMO process moved off spreadsheets and email into one system covering all five roles.',
    'Every approval is recorded in an append-only trail, so who released what, when, and on what basis stays answerable afterwards.',
    'Overdue and credit-limit exposure are visible at the approval step, so a release that would push a distributor past their limit is caught before it happens rather than after.',
    'Delivered through UAT with all user-reported findings resolved.'
  ],

  '[{"label":"Role-based personas","value":"5"},
    {"label":"Approval levels","value":"3"}]'::jsonb,

  '[
    {
      "title": "Changing the approval setting must not break orders already in flight",
      "problem": "Approvers are configured per customer, and that configuration changes. If the flow read the live setting, adding an approver would retroactively alter orders already approved — and removing the approver a batch was waiting on would strand it, unable to ever complete.",
      "approach": "Froze the approver chain into the batch at submit time: levels one to three are copied from the setting at that moment, and every later decision — how many stages remain, who may act, what the next status is — reads that snapshot rather than the live setting. Gaps are compacted, so a setting with approver 1 and 3 but no 2 becomes levels 1 and 2.",
      "outcome": "Editing the approval setting no longer touches orders already submitted, and no batch can be stranded by a configuration change."
    },
    {
      "title": "The finance risk lived where the decision did not",
      "problem": "Overdue receivables and credit-limit exposure sit in SAP. The approver worked in a different system, so the check either did not happen at all or happened by asking someone over chat, after the release was already made.",
      "approach": "Pulled the SAP figures into the warehouse through the pipeline platform, computed exposure with the pending CMO amount added, and rendered it on the approval screen with a clear pass/issue state plus a field to record the coordination that resolved it.",
      "outcome": "The approver now sees, at the moment of deciding, that a release would push the distributor over their limit — and the resolution is recorded in the same place."
    },
    {
      "title": "Everyone shares the same screens but must not share the same data",
      "problem": "Five personas use the same modules, but an area sales user must not see another area orders, and an external distributor representative must see only their own group.",
      "approach": "Implemented scoping as data rather than as branches in the UI: a user scope table binds each user to areas, sub-regions, distributor groups, or specific customers, and every query filters against it server-side.",
      "outcome": "Adding a persona or changing someone coverage is a data change rather than a code change, and the restriction cannot be bypassed from the client."
    }
  ]'::jsonb,

  array[
    'Any workflow whose configuration can change has to decide, explicitly, whether in-flight items follow the new rules or the old ones. Leaving that implicit is exactly how items get stranded.',
    'A control only works where the decision is made. The same number shown one screen later is documentation, not a control.'
  ],

  true,
  'professional'::project_category,
  'Full-Stack Developer',
  o.id,
  'Jakarta',
  date '2026-04-01',
  true,
  -1
from organizations o
where o.slug = 'abc-kogen-dairy'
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
  is_confidential = excluded.is_confidential,
  category        = excluded.category,
  role_title      = excluded.role_title,
  organization_id = excluded.organization_id,
  location        = excluded.location,
  start_date      = excluded.start_date;

insert into project_technologies (project_id, technology_id, sort_order)
select p.id, t.id, v.ord
from projects p
cross join (values ('angular'::text,1),('typescript',2),('express-js',3),('bun',4),
                   ('postgresql',5),('prisma-orm',6),('knex',7),('keycloak',8)) as v(slug, ord)
join technologies t on t.slug = v.slug
where p.slug = 'kinsight'
on conflict do nothing;


-- =============================================================================
--  6. GALERI (opsional, belum aktif)
-- =============================================================================
--
--  Pakai hanya screenshot dengan data fiktif. Simpan sebagai:
--
--      public/assets/images/automakin/1.png … 5.png
--      public/assets/images/kinsight/1.png … 5.png
--
--  lalu jalankan `npm run upload-assets`, baru aktifkan blok di bawah.
--
-- -----------------------------------------------------------------------------
-- update projects set thumbnail_path = 'automakin/1.png' where slug = 'automakin';
-- update projects set thumbnail_path = 'kinsight/1.png' where slug = 'kinsight';
--
-- insert into project_images (project_id, storage_path, sort_order, alt_text, caption)
-- select p.id, v.path, v.ord, v.alt, v.caption
-- from projects p
-- cross join (values
--   ('automakin/2.png'::text, 1,
--    'AutomaKIN pipeline column mapping'::text,
--    'Pipeline wizard step 3: analysts map each source column to a target column, set its type, and mark the conflict keys used by upsert.'::text),
--   ('automakin/3.png', 2,
--    'AutomaKIN workflow list',
--    'Workflow management — each automation is a stored script with its own tasks, timeouts and retry policy.'),
--   ('automakin/4.png', 3,
--    'AutomaKIN robot management',
--    'Robot fleet: each node registers itself, heartbeats every 10 seconds, and claims queued runs.'),
--   ('automakin/5.png', 4,
--    'AutomaKIN run detail',
--    'Run detail with per-task execution logs, attempt count, and the result summary of a completed run.')
-- ) as v(path, ord, alt, caption)
-- where p.slug = 'automakin'
--   and not exists (select 1 from project_images pi where pi.project_id = p.id and pi.storage_path = v.path);
--
-- insert into project_images (project_id, storage_path, sort_order, alt_text, caption)
-- select p.id, v.path, v.ord, v.alt, v.caption
-- from projects p
-- cross join (values
--   ('kinsight/2.png'::text, 1,
--    'KINsight approval status'::text,
--    'Approval status for one CMO batch: distribution submit, then each approval level with who acted and when.'::text),
--   ('kinsight/3.png', 2,
--    'KINsight overdue and credit limit panel',
--    'Overdue and credit-limit exposure computed with the pending CMO included, shown at the approval step with a coordination note.'),
--   ('kinsight/4.png', 3,
--    'KINsight replenishment plan',
--    'Replenishment plan: Avg L3M, stock standard, DSI and the recommended order quantity per distributor and product.'),
--   ('kinsight/5.png', 4,
--    'KINsight delivery tracking',
--    'Delivery tracking from factory ETD through vessel ETD/ETA to actual arrival, flagging shipments past their lead time.')
-- ) as v(path, ord, alt, caption)
-- where p.slug = 'kinsight'
--   and not exists (select 1 from project_images pi where pi.project_id = p.id and pi.storage_path = v.path);
-- -----------------------------------------------------------------------------


-- =============================================================================
--  Verifikasi:
--    select slug, title, sort_order, is_featured,
--           situation is not null as has_situation,
--           array_length(contributions, 1) as contribs,
--           jsonb_array_length(challenges)  as challenges,
--           jsonb_array_length(metrics)     as metrics
--    from projects order by sort_order;
--
--    select company_name, role_title, start_date, is_current, sort_order
--    from experiences order by sort_order;
-- =============================================================================
