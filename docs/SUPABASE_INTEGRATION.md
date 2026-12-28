# 🔌 Roadmap Integrasi Supabase (Portofolio Dinamis)

Rencana mengubah portofolio statis (data dari `constants.ts`) menjadi **dinamis**
dengan **Supabase** sebagai Database (Postgres) + **Storage** (file) + **Auth**
(untuk Admin Panel nanti).

**Fokus saat ini:** data dinamis **dibaca** dari Supabase + contact form **disimpan**
ke Supabase. Admin Panel adalah tahap lanjutan (Fase 4).

**Legend:** `[ ]` belum · `[x]` selesai · 🎯 fokus sekarang

> Skema SQL lengkap: [`supabase/schema.sql`](../supabase/schema.sql) — jalankan di
> Supabase SQL Editor.

---

## 1. Arsitektur

```
Browser (React + Vite, neo-brutalism UI)
      │
      ├─ @supabase/supabase-js (anon key, RLS-protected)
      │     ├─ SELECT konten  → render dinamis (profil, projects, dst.)
      │     ├─ INSERT contact_messages (anon boleh insert)
      │     └─ Storage.getPublicUrl() → gambar, CV, sertifikat
      │
      └─ /admin (Fase 4) → Supabase Auth (login) → CRUD konten + upload file

Supabase
      ├─ Postgres (12 tabel, RLS aktif)
      ├─ Storage buckets: avatars, projects, logos, documents
      └─ Auth (admin tunggal)
```

**Keputusan teknis:**

- **Data fetching:** pakai **TanStack Query (React Query)** untuk caching, retry,
  loading/error state yang rapi (lebih baik daripada `useEffect` mentah).
- **Tipe data:** generate otomatis dari DB → `supabase gen types typescript`.
- **File:** DB hanya menyimpan **path**, URL dibentuk runtime via `getPublicUrl()`.
- **Keamanan:** **RLS aktif di semua tabel**; anon hanya bisa baca konten
  published + insert pesan; tulis hanya untuk admin (authenticated).

---

## 2. Roadmap bertahap

### 🎯 Fase 0 — Setup & Fondasi

- [x] Buat project di [supabase.com](https://supabase.com) (region terdekat: Singapore).
- [x] Salin **Project URL** & **anon public key** (Settings → API).
- [x] `npm i @supabase/supabase-js @tanstack/react-query`
- [x] Buat `.env.local` + `.env.example`:
      `VITE_SUPABASE_URL=...` dan `VITE_SUPABASE_ANON_KEY=...`
- [x] Tambahkan `.env.local` ke `.gitignore` (jangan commit secret).
- [x] Buat `lib/supabase.ts` (inisialisasi client + validasi env + helper `storageUrl`).
- [x] Bungkus `App` dengan `QueryClientProvider`.

### 🎯 Fase 1 — Database & Storage

- [x] Jalankan [`supabase/schema.sql`](../supabase/schema.sql) di SQL Editor.
- [x] Cek 4 bucket Storage terbuat: `avatars`, `projects`, `logos`, `documents`.
- [x] Upload file existing dari `public/assets/` → Storage:
      foto profil → `avatars`, CV → `documents`, screenshot → `projects`,
      logo perusahaan → `logos`, sertifikat → `documents`.
- [x] Seed/isi data konten (lihat **Migrasi data** di bawah).
- [x] Tipe DB di `types/database.ts` (ditulis sesuai skema; bisa regen dgn `supabase gen types`).

### 🎯 Fase 2 — Read layer (data dinamis)

- [x] Buat fungsi/`hooks` data per domain: `useProfile`, `useSocialLinks`,
      `useExperiences`, `useEducation`, `useProjects`, `useProject(slug)`,
      `useSkills` (technologies grouped), `useCertifications`. → `hooks/usePortfolio.ts`
- [x] Helper `storageUrl(bucket, path)` (bungkus `getPublicUrl`) → `lib/supabase.ts`.
- [x] Ganti pembacaan `constants.ts` di komponen → data dari hooks.
- [x] Loading state: spinner/`SmartImage` skeleton (`components/States.tsx`).
- [x] Error & empty state (mis. project kosong, gambar gagal).
- [x] `constants.ts` kini **tidak dipakai** (diparkir) — boleh dihapus kapan saja.

### 🎯 Fase 3 — Contact form → Supabase

- [x] Ganti `localStorage` di `components/Contact.tsx` → `insert` ke
      `contact_messages` (anon via RLS) lewat `submitContactMessage` + `useMutation`.
- [x] Anti-spam: honeypot field + validasi (Cloudflare Turnstile = opsional, nanti).
- [x] Notifikasi email via **Edge Function + Resend** — kode siap
      (`supabase/functions/notify-contact`); perlu deploy + setup (lihat **§9**).
- [x] State sukses / gagal / sending yang jelas.

### Fase 4 — Auth & Admin Panel (lanjutan)

- [ ] Supabase Auth (email+password / magic link) untuk admin tunggal.
- [ ] Route `/admin` terproteksi (redirect bila belum login).
- [ ] Dashboard: daftar `contact_messages` (status new/read/replied/archived).
- [ ] CRUD: profile, projects (+ images, +tech), experiences, education,
      certifications, technologies, social links.
- [ ] Upload file ke Storage dari form admin (drag & drop).
- [ ] **Perketat RLS** dari `authenticated` → UID admin spesifik.

### Fase 5 — Polish & deploy

- [ ] Caching/revalidate (React Query `staleTime`), optimistic update di admin.
- [ ] Deploy (Vercel/Netlify) + set env vars di host.
- [ ] (Opsional) ISR/prefetch, sitemap dinamis dari `projects`.

---

## 3. Rancangan skema database (rationale)

Skema **tidak** meniru mentah-mentah dummy data. Perbaikan kunci:

| Dummy sekarang                                           | Skema baru                                                                               | Alasan (best practice)                                                           |
| -------------------------------------------------------- | ---------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| `period: "Jan 2025 – Jan 2026"` (string)                 | `start_date` `date`, `end_date` `date`, `is_current` `bool`                              | Bisa diurut, difilter, diformat dinamis & dihitung durasinya.                    |
| `techStack: string[]` per item + `SKILLS_DATA` terpisah  | **1 tabel `technologies`** + junction `project_technologies` / `experience_technologies` | Satu sumber kebenaran; Skills & tech stack konsisten; bisa kelola ikon/kategori. |
| `images: string[]`                                       | tabel anak **`project_images`** (path, alt, caption, urutan, dimensi)                    | Tiap gambar punya metadata & urutan; mudah dikelola di admin + Storage.          |
| `category: "Internship"` (string)                        | enum `project_category`                                                                  | Tervalidasi, konsisten.                                                          |
| `logo`, `thumbnail`, `photo`, `cvPath` (URL/path campur) | kolom `*_path` → **Storage path**                                                        | URL dibentuk runtime; file aman dikelola admin.                                  |
| (tidak ada)                                              | `slug`, `sort_order`, `is_published`, `is_featured`, `created_at/updated_at`             | URL bersih, pengurutan, draft/publish, audit waktu.                              |
| company hanya teks di tiap item                          | tabel **`organizations`** (dipakai experiences & projects)                               | Hindari duplikasi nama/logo; relasi rapi.                                        |
| `certifications.period`                                  | `issue_date`, `expiry_date`, `credential_id/url`, `file_path`                            | Data sertifikat utuh + bisa lampirkan PDF.                                       |
| Contact → `localStorage`                                 | tabel `contact_messages` (+ `status`, `read_at`)                                         | Tersimpan, bisa dikelola admin, ada alur status.                                 |

### Relasi (ERD ringkas)

```
profile (1 baris)
social_links
technologies ──┐                        ┌── project_images   (N per project)
               ├─< experience_technologies >─┐
organizations ─┼─< experiences            │  │
               └─< projects ──────────────┴──┴─< project_technologies >── technologies
education
certifications
contact_messages
```

### 12 tabel

`profile`, `social_links`, `organizations`, `technologies`, `experiences`,
`experience_technologies`, `education`, `certifications`, `projects`,
`project_images`, `project_technologies`, `contact_messages`.

---

## 4. Storage (buckets & konvensi path)

| Bucket      | Isi                         | Public | Contoh path                                  |
| ----------- | --------------------------- | ------ | -------------------------------------------- |
| `avatars`   | Foto profil                 | ✅     | `profile.jpeg`                               |
| `projects`  | Thumbnail + galeri          | ✅     | `sisuka-ai/1.png`, `sisuka-ai/2.png`         |
| `logos`     | Logo perusahaan + ikon tech | ✅     | `companies/otsuka.svg`                       |
| `documents` | CV + file sertifikat (PDF)  | ✅     | `CV_BennefitChristySaragih.pdf`              |

> Semua public-read (portofolio memang publik). Upload/hapus hanya admin
> (authenticated). Di DB simpan path-nya saja, contoh:
> `supabase.storage.from('projects').getPublicUrl('sisuka-ai/1.png')`.

---

## 5. Keamanan (RLS) — ringkas

- **Semua tabel:** RLS **ON**.
- **Publik (anon):** hanya **SELECT** konten `is_published = true`; **INSERT** ke
  `contact_messages`. Tidak bisa membaca pesan, tidak bisa menulis konten.
- **Admin (authenticated):** akses penuh (CRUD) + kelola Storage.
- **Single-admin:** awalnya cukup `to authenticated` (hanya Anda yang punya akun).
  Setelah Admin Panel jadi, perketat ke UID admin (lihat catatan di `schema.sql`).

---

## 6. Migrasi data (`constants.ts` → Supabase)

1. **Profil & socials:** sudah ada di seed `schema.sql` (edit bila perlu).
2. **Technologies:** sebagian di seed; lengkapi sisanya.
3. **Organizations:** insert Otsuka, SukaQuail, BSN (+ logo path setelah upload).
4. **Experiences/Education:** parse `period` → `start_date`/`end_date`
   (mis. "Jan 2025" → `2025-01-01`; "Jan 2026" → `2026-01-31`).
5. **Projects:** insert + `project_images` (per file) + `project_technologies`.
6. **Certifications:** "Oct 2024 – Oct 2027" → `issue_date`/`expiry_date`.

> Bisa lewat SQL `insert` manual, atau nanti lebih nyaman lewat Admin Panel (Fase 4).

---

## 7. Catatan / keputusan terbuka

- **TanStack Query** disarankan; bila ingin paling ringan, boleh `useEffect` dulu.
- **`BrowserRouter`**: untuk deep-link `/projects/:slug` yang SEO-friendly,
  pertimbangkan pindah dari `HashRouter` (butuh SPA fallback di host) — lihat
  ROADMAP utama poin 7.
- **Edge Function** untuk notifikasi email contact form bersifat opsional.

---

## 8. Status implementasi (Fase 0–1) — 2026-06-20

**Fase 0 (kode) — ✅ SELESAI.** Build & `tsc --noEmit` hijau.

- `vite-env.d.ts` — typed env vars.
- `types/database.ts` — typed schema penuh + helper (`Tables<'projects'>`, `Enums<…>`).
- `lib/supabase.ts` — client (anon key) + validasi env + helper `storageUrl(bucket, path)`.
- `lib/queryClient.ts` + `App` dibungkus `QueryClientProvider`.

**Fase 1 — artefak siap, 2 langkah perlu Anda jalankan** (butuh kredensial Anda):

1. **Upload file → Storage** (idempotent):
   - Tambahkan `SUPABASE_SERVICE_ROLE_KEY=...` ke `.env.local` (Settings → API).
     ⚠️ Tanpa prefix `VITE_`, jangan di-commit.
   - Jalankan: `npm run upload-assets` (butuh Node ≥ 20.6 untuk `--env-file`).
   - Alternatif tanpa script: drag-drop manual via Dashboard sesuai konvensi path di §4.
2. **Seed data**: jalankan [`supabase/seed.sql`](../supabase/seed.sql) di SQL Editor
   (setelah `schema.sql`). Idempotent — aman diulang.
3. **Verifikasi**: `select count(*) from projects;` → harus **7**.

➡️ Lanjutan: **Fase 2** (hooks `useProfile`/`useProjects`/… + ganti pembacaan `constants.ts`).

---

## 9. Notifikasi email saat ada pesan baru (Edge Function + Resend)

**Bukan fitur bawaan Supabase.** Email bawaan Supabase hanya untuk **Auth**
(rate-limited, bukan untuk notifikasi). Pola standar: **Edge Function** memanggil
provider email. Gratis: **Resend** (3.000 email/bln, 100/hari); alternatif
**Brevo** (300/hari) atau **SendGrid** (100/hari).

**Alur:** form → `insert contact_messages` → **Database Webhook (INSERT)** →
Edge Function [`notify-contact`](../supabase/functions/notify-contact/index.ts) →
Resend → email ke Anda. Sepenuhnya server-side; dilindungi secret header.

### Setup (sekali)

**1. Resend** — daftar di [resend.com](https://resend.com), buat **API Key** (`re_...`).
- Tes cepat: pengirim `onboarding@resend.dev`, tujuan = email akun Resend Anda (tanpa verifikasi domain).
- Produksi: verifikasi domain, lalu kirim dari mis. `noreply@domainanda.com`.

**2. Supabase CLI**

```bash
npm i -g supabase
supabase login
supabase link --project-ref <project-ref>
```

**3. Secrets** (server-side, BUKAN `VITE_`)

```bash
supabase secrets set RESEND_API_KEY=re_xxx NOTIFY_EMAIL_TO=email-anda@gmail.com NOTIFY_EMAIL_FROM="Portfolio <onboarding@resend.dev>" WEBHOOK_SECRET=string-acak-panjang
```

**4. Deploy**

```bash
supabase functions deploy notify-contact --no-verify-jwt
```

URL function: `https://<project-ref>.functions.supabase.co/notify-contact`

**5. Database Webhook** (Dashboard → Database → Webhooks → Create)
- Table `contact_messages` · Events: **Insert**
- Type **HTTP Request** · `POST` · URL = URL function di atas
- Tambah HTTP Header: `x-webhook-secret` = nilai `WEBHOOK_SECRET` yang sama

**6. Tes** — kirim pesan dari form, lalu cek: inbox · **Resend → Logs** ·
`supabase functions logs notify-contact`.

> 🔒 Function menolak request tanpa header `x-webhook-secret` yang benar — jadi
> hanya webhook Supabase yang bisa memicu email. Tanpa setup ini, form tetap
> berfungsi (pesan masuk DB), hanya notifikasi email yang belum aktif.
