-- =============================================================================
--  SEED — NARASI STAR + CAPTION GALERI (4 project Otsuka)
--  Jalankan SETELAH `migration_star_fields.sql` (atau `schema.sql` untuk DB baru)
--  dan SETELAH `seed.sql`. Aman dijalankan ulang.
--
--  ⚠️  INI DRAFT — WAJIB DIKOREKSI SEBELUM DIPUBLIKASIKAN
--  Isi di bawah disusun dari dua sumber saja: deskripsi lama di `seed.sql` dan
--  screenshot di `public/assets/images/<slug>/`. Artinya:
--
--   1. Bagian SITUATION sebagian adalah rekonstruksi masuk akal, bukan fakta
--      yang saya tahu. Hanya Anda yang tahu apa masalah sebenarnya. Baca ulang
--      dan perbaiki bila meleset.
--   2. Bagian CONTRIBUTIONS ditulis dari fitur yang TERLIHAT di screenshot.
--      Bila ada fitur yang sebenarnya dikerjakan orang lain, HAPUS barisnya —
--      mengklaim kerja orang lain adalah risiko terbesar di dokumen ini.
--   3. `metrics` hanya diisi angka yang bisa dihitung langsung dari screenshot
--      (jumlah tipe pertanyaan, jumlah status workflow, jumlah shift). Tidak ada
--      angka dampak yang dikarang. Tambahkan sendiri bila punya datanya.
--   4. Bagian RESULTS sengaja tanpa angka. Ganti dengan angka nyata bila ada.
-- =============================================================================


-- -------------------------------------------------------------------
-- 1. SISUKA AI
-- -------------------------------------------------------------------
update projects set
  summary = 'A public-facing AI assistant for PT Amerta Indah Otsuka that answers product and company questions on its own, so the support team only handles what genuinely needs a person.',

  situation = 'Otsuka''s support team was answering the same product and company questions over and over across different channels. Every repeated question consumed time that should have gone to cases that genuinely needed a person, and response times stretched as the manual queue grew.',

  task = 'Build a public-facing virtual assistant that could answer first-line questions unaided, around the clock, without adding work to the support team''s existing workflow.',

  contributions = array[
    'Designed the conversation flow and knowledge base on Dify, with OpenAI as the answering model.',
    'Built the chat interface in Next.js and TypeScript, including a persona-led opening state that tells visitors up front what the assistant can help with.',
    'Added speech-to-text input so visitors can ask by voice instead of typing — which matters most on mobile.',
    'Implemented suggested replies and automatic follow-up prompts so conversations continue instead of dead-ending after a single answer.',
    'Built a per-answer satisfaction feedback loop, giving the team real data on which answers fail rather than anecdotes.',
    'Surfaced a visible generative-AI disclaimer, since putting an LLM in front of the public means being explicit that answers can be wrong.'
  ],

  results = array[
    'Shipped as the company''s public-facing assistant, handling repeated first-line questions without involving support staff.',
    'Per-answer feedback turned answer quality into a measurable, fixable list instead of guesswork.',
    'Voice input and suggested replies lowered the effort of asking a question, particularly for mobile visitors.'
  ],

  -- Tidak ada angka yang bisa saya verifikasi untuk project ini.
  -- Contoh bila Anda punya datanya:
  --   '[{"label":"Conversations handled","value":"1,200+"},
  --     {"label":"Avg. response","value":"< 5s"}]'::jsonb
  metrics = '[]'::jsonb,

  challenges = '[
    {
      "title": "Keeping a public LLM answer trustworthy",
      "problem": "An LLM in front of the public answers confidently even when it is wrong, and every wrong answer carries the company name.",
      "approach": "Grounded answers in a curated Dify knowledge base rather than the open knowledge of the model, showed a visible generative-AI disclaimer, and collected satisfaction feedback on every answer so weak responses surface quickly.",
      "outcome": "Answer quality became something the team could monitor and correct from real usage, instead of a black box."
    },
    {
      "title": "Conversations that ended after one question",
      "problem": "Visitors asked one thing, got an answer, and left without discovering what else the assistant covered.",
      "approach": "Added suggested replies and automatic follow-up prompts derived from the current topic.",
      "outcome": "The assistant now points visitors toward related topics, and the suggestions double as a hint of its scope."
    }
  ]'::jsonb,

  lessons = array[
    'A public-facing LLM needs a feedback loop as much as it needs a good prompt — without one there is no way to know what it gets wrong.',
    'Accessibility choices like voice input are not extras; on mobile they decide whether someone asks at all.'
  ],

  is_confidential = true
where slug = 'sisuka-ai';


-- -------------------------------------------------------------------
-- 2. AI MANAGEMENT
-- -------------------------------------------------------------------
update projects set
  summary = 'An internal control panel where Otsuka''s team manages the AI applications it runs — their engines, their knowledge bases, and who is allowed to use them — without going through a developer.',

  situation = 'Otsuka ran several AI applications, each with its own knowledge base maintained by hand through Dify. There was no single place to see what existed, no record of who could use what, and non-technical staff had to ask a developer whenever a document needed updating.',

  task = 'Build one internal panel to manage those applications end to end: their engine configuration, the documents behind their answers, and user access granted per application.',

  contributions = array[
    'Designed the Prisma schema modelling applications, engines, knowledge documents, and user assignments.',
    'Built the Applications module in Angular, where each app exposes its engine configuration and links through to its own analytics dashboard.',
    'Built the Knowledge module listing the indexed chunks of every uploaded document with search, so staff can see exactly what the AI is answering from.',
    'Implemented per-application user assignment, so access is granted app by app rather than all-or-nothing.',
    'Integrated the Dify API so changes made in the panel take effect in the AI applications themselves.'
  ],

  results = array[
    'Four AI applications that were previously managed separately are now administered from one panel.',
    'Updating a knowledge base no longer requires a developer — the staff who own the content do it directly.',
    'Because indexed chunks are visible and searchable, a wrong AI answer can be traced back to the document that caused it.'
  ],

  -- "4" dihitung dari daftar aplikasi di screenshot 4.png
  -- (SISUKA, Digimond, Otsuka AI, Engineering Virtual Assistance). Sesuaikan
  -- bila jumlahnya sudah berubah.
  metrics = '[{"label":"AI apps managed","value":"4"}]'::jsonb,

  challenges = '[
    {
      "title": "A wrong answer with no way to trace it",
      "problem": "When an AI application answered incorrectly, nothing showed which document or passage produced it, so fixing it meant guessing.",
      "approach": "Surfaced the indexed knowledge chunks per document, each with its own ID and full content, behind a search box.",
      "outcome": "Tracing a bad answer back to its source passage became a lookup instead of an investigation."
    },
    {
      "title": "Access that had to be per application, not per system",
      "problem": "Different teams own different AI applications, so one system-wide permission would have given everyone access to everything.",
      "approach": "Modelled access as an explicit user-to-application assignment, enforced in Express middleware rather than hidden in the UI.",
      "outcome": "Access can be granted for one application without exposing the rest, and the rules live in a single place."
    }
  ]'::jsonb,

  lessons = array[
    'Making an AI system''s knowledge inspectable matters as much as making it accurate — you cannot fix what you cannot see.',
    'Authorisation belongs on the server; whatever the UI does with roles is presentation, not protection.'
  ],

  is_confidential = true
where slug = 'ai-management';


-- -------------------------------------------------------------------
-- 3. CANTEEN APP
-- -------------------------------------------------------------------
update projects set
  summary = 'An internal system for planning employee meals across three shifts and validating what was actually collected, using RFID taps at the canteen.',

  situation = 'Meal planning and the record of what employees actually ate were tracked separately and by hand, so the number of meals ordered rarely matched the number taken. The gap showed up as both waste and shortages, with no reliable data to correct it.',

  task = 'Build one system that records meal plans in advance, captures actual collection at the canteen, and shows the difference between the two so provisioning can be based on real numbers.',

  contributions = array[
    'Built the meal planning modules in Angular, covering both per-team plans and the site-wide summary by date and shift.',
    'Integrated RFID card validation so each meal is recorded at the moment it is collected, including a fallback path for employees who arrive without their card.',
    'Built the dashboard comparing planned against actual meals per shift across a selectable date range and site.',
    'Added cost centre reporting so meal costs can be attributed to the right department.',
    'Implemented Excel export for the plan and actual-tap lists, so the data fits the reporting the team already does.',
    'Modelled shifts, cost centres, employees, and taps in Prisma so plan-versus-actual can be compared per day and per shift.'
  ],

  results = array[
    'Provisioning is now based on recorded collection data rather than estimates.',
    'The plan-versus-actual gap is visible per day and per shift, giving the canteen a concrete basis to reduce over-ordering.',
    'Verification happens during service through card taps instead of after-the-fact paperwork.',
    'Meal costs can be attributed per cost centre without manual reconciliation.'
  ],

  -- "3" terbaca dari dashboard (Shift 1/2/3). Dari grafik 14 Juli 2025 total
  -- rencana ≈ 914 porsi/hari — kalau Anda yakin angka itu representatif,
  -- tambahkan: {"label":"Meals tracked daily","value":"~900"}
  metrics = '[{"label":"Shifts covered","value":"3"}]'::jsonb,

  challenges = '[
    {
      "title": "Employees who arrive without their card",
      "problem": "RFID validation only works if everyone carries their card. In practice people forget them, and a system that simply refused those employees would have pushed the canteen back to a paper list kept beside it.",
      "approach": "Added a manual entry path that still issues a ticket and records the reason in a note field, so the meal is captured inside the same data set rather than outside it.",
      "outcome": "Exceptions stay inside the system, so the actual-meal figures stay complete instead of quietly under-counting."
    },
    {
      "title": "Plan and actual were only useful side by side",
      "problem": "How many meals were planned, or how many were taken, answered nothing alone. The decision the canteen had to make depended on the gap between the two.",
      "approach": "Modelled both against the same date and shift keys and put them on one dashboard as paired charts over a selectable range and site.",
      "outcome": "Over- and under-provisioning for any day and shift is readable at a glance instead of reconstructed from two separate reports."
    }
  ]'::jsonb,

  lessons = array[
    'A validation system needs an answer for the people who fall outside it, or the exceptions end up outside the data too.',
    'Exporting to Excel is not a step backwards — meeting a team where their reporting already lives is often what gets a system adopted.'
  ],

  is_confidential = true
where slug = 'canteen-app';


-- -------------------------------------------------------------------
-- 4. DPIA APP
-- -------------------------------------------------------------------
update projects set
  summary = 'A system for running Data Protection Impact Assessments under Indonesia''s Personal Data Protection Law (UU 27/2022) — from a configurable questionnaire through risk scoring to approval and reporting.',

  situation = 'UU 27/2022 requires organisations to assess and document the personal-data risk of their processing activities. At Otsuka this ran on manual documents, which made assessments slow to complete, inconsistent between teams, and hard to produce on request. The regulation also changes what it asks for, so any fixed form would go stale.',

  task = 'Build a single system covering the whole assessment lifecycle — filling in the assessment, identifying risks, scoring them, routing for approval, and generating the report — without hard-coding the questions.',

  contributions = array[
    'Built a drag-and-drop form builder supporting 13 question types, grouped sections, and per-question risk identification, so the compliance team can change the assessment without a developer.',
    'Implemented the staged assessment flow — three linked forms with saved drafts, per-form progress, and a guided tour — so a long compliance questionnaire can be completed across sessions.',
    'Made questionnaire branches conditional on legal basis, so a consent-based activity and a contract-based one are asked different questions.',
    'Built a configurable risk assessment module: impact levels, likelihood levels, and a likelihood-by-impact matrix the compliance team defines themselves.',
    'Implemented the approval workflow — draft, awaiting assessment, assessed, awaiting approval, approved or rejected — with assignment to a reviewer at each stage.',
    'Built automatic report generation from the recorded assessment data, so the regulatory document is a by-product rather than a separate task.'
  ],

  results = array[
    'Assessments follow one consistent structure instead of varying with whoever wrote the document.',
    'The compliance team changes the questionnaire and the risk matrix themselves; a regulatory change no longer needs a release.',
    'Every assessment carries its status, its assignee, and its identified risks, so its position in the process is always visible.',
    'The regulatory report is generated from stored data, removing the manual formatting step the system was meant to replace.'
  ],

  -- Keduanya bisa dihitung dari screenshot: 13 tipe pertanyaan di form builder
  -- (4.png), 6 status workflow di DPIA List (2.png).
  metrics = '[{"label":"Question types","value":"13"},
              {"label":"Workflow stages","value":"6"}]'::jsonb,

  challenges = '[
    {
      "title": "A questionnaire that could not be hard-coded",
      "problem": "The assessment content is set by regulation and internal policy, both of which change. Hard-coding the questions would have meant a developer and a release for every wording change.",
      "approach": "Built a form builder instead of a form: drag-and-drop sections, 13 question types, and risks attachable to individual questions, all stored as data.",
      "outcome": "The compliance team owns the questionnaire, and my involvement ends where their process begins."
    },
    {
      "title": "A compliance form long enough that people gave up",
      "problem": "The full assessment spans three forms and dozens of questions. Presented as one sitting, it invited abandonment halfway through.",
      "approach": "Split it into a staged flow with saved drafts, per-form progress and answered counts, and a guided tour for first-time users.",
      "outcome": "Assessments can be completed across several sessions, which is what a form this length actually requires."
    },
    {
      "title": "Risk scoring had to match the organisation''s own policy",
      "problem": "How likelihood and impact combine into a risk level is a policy decision. It differs between organisations and changes over time.",
      "approach": "Made impact, likelihood, and the resulting matrix configurable, with the matrix editable cell by cell and its completeness tracked.",
      "outcome": "Risk levels reflect Otsuka''s own policy rather than an assumption baked into the code."
    }
  ]'::jsonb,

  lessons = array[
    'When the rules belong to another team, build the tool that lets them express the rules — not the rules themselves.',
    'Length is a design problem: the same questionnaire gets finished or abandoned depending on whether progress is saved and visible.'
  ],

  is_confidential = true
where slug = 'dpia-app';


-- =============================================================================
--  CAPTION GALERI
--  Caption menjelaskan APA yang ditunjukkan gambar — bukan mengulang judul.
--  Tanpa ini, galeri hanya kumpulan screenshot mentah.
-- =============================================================================

update project_images set caption =
  'The public chat entry point: Sisuka opens the conversation, with voice input beside the send button and a visible generative-AI disclaimer.'
where storage_path = 'sisuka-ai/2.png';

update project_images set caption =
  'Application detail: each AI app exposes its engine configuration — here, Dify — and links through to its own analytics dashboard.'
where storage_path = 'ai-management/2.png';

update project_images set caption =
  'Knowledge view: the indexed chunks behind one uploaded FAQ document, searchable, so staff can see exactly what the AI answers from.'
where storage_path = 'ai-management/3.png';

update project_images set caption =
  'User management: access is assigned per application rather than system-wide.'
where storage_path = 'ai-management/4.png';

update project_images set caption =
  'Dashboard comparing planned against actual meals per shift over a selectable date range and site.'
where storage_path = 'canteen-app/2.png';

update project_images set caption =
  'Meal plan summary by date and shift, with the weekly schedule setting and Excel export.'
where storage_path = 'canteen-app/3.png';

update project_images set caption =
  'Actual collection log: every RFID tap recorded per employee and shift, including the fallback for employees who arrive without their card.'
where storage_path = 'canteen-app/4.png';

update project_images set caption =
  'Assessment list with its workflow status — draft through assessed, awaiting approval, approved or rejected — and the reviewer each one is assigned to.'
where storage_path = 'dpia-app/2.png';

update project_images set caption =
  'Configurable assessment forms: data mapping, screening, and the questionnaire, whose sections branch on the legal basis of the activity.'
where storage_path = 'dpia-app/3.png';

update project_images set caption =
  'The drag-and-drop form builder: 13 question types, grouped sections, and risks attached directly to individual questions.'
where storage_path = 'dpia-app/4.png';

update project_images set caption =
  'Risk matrix: the compliance team defines how likelihood and impact combine into a risk level, rather than the mapping being fixed in code.'
where storage_path = 'dpia-app/5.png';

update project_images set caption =
  'The assessment as a respondent sees it — three linked forms with saved drafts, per-form progress, and a guided tour.'
where storage_path = 'dpia-app/6.png';


-- =============================================================================
--  Verifikasi cepat:
--    select slug, situation is not null as has_situation,
--           array_length(contributions, 1) as contribs,
--           jsonb_array_length(challenges)  as challenges
--    from projects order by sort_order;
--
--    select p.slug, pi.storage_path, pi.caption is not null as has_caption
--    from project_images pi join projects p on p.id = pi.project_id
--    order by p.sort_order, pi.sort_order;
-- =============================================================================
