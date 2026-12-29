# 🗺️ Roadmap Pengembangan Portofolio

Dokumentasi rekomendasi pengerjaan agar portofolio ini siap **go public** dan
*production-ready*. Disusun berdasarkan audit codebase (React 19 + Vite +
TailwindCSS, desain **neo-brutalism**).

**Legend:** `🔴` kritikal · `🟠` disarankan · `🟢` polish/refactor
&nbsp;·&nbsp; `[x]` selesai · `[ ]` belum

> Terakhir diperbarui: 2026-06-20

> 🔌 **Fitur besar (dokumen terpisah):** menjadikan situs **dinamis** dengan
> **Supabase** (Database + Storage + Admin Panel). Roadmap & rancangan skema:
> [`docs/SUPABASE_INTEGRATION.md`](docs/SUPABASE_INTEGRATION.md) · SQL lengkap:
> [`supabase/schema.sql`](supabase/schema.sql). Ini mencakup **poin 1 (contact form)**.

---

## 🔴 Tier 1 — Wajib sebelum go public

- [ ] **1. Contact form benar-benar mengirim pesan**
  `components/Contact.tsx` saat ini hanya menyimpan ke `localStorage` browser
  pengunjung — pesan **tidak pernah sampai** ke pemilik. Sambungkan ke layanan
  nyata: **Web3Forms** / **Formspree** / **EmailJS** (tanpa backend) atau API sendiri.
- [x] **2. SEO & social preview** ✅ — *meta tags `index.html`*
  Belum ada `meta description`, **Open Graph**, dan **Twitter Card** → saat link
  dibagikan (WhatsApp/LinkedIn/X) tidak muncul preview, dan sulit terindeks Google.
- [ ] **3. Ganti gambar project placeholder**
  Streamy, TalasGo, Kosanku di `constants.ts` masih memakai `placehold.co`.
  Ganti dengan screenshot asli atau sembunyikan project tersebut.

## 🟠 Tier 2 — Sangat disarankan

- [x] **4. Optimasi gambar + lazy loading** ✅
  Belum ada `loading="lazy"`; gambar besar tidak dikompres → skor Lighthouse &
  loading mobile menurun. Tambah lazy-load + `decoding="async"` (+ idealnya WebP).
- [x] **5. Halaman 404 / catch-all route** ✅
  `App.tsx` belum punya route `*` → URL asing menampilkan halaman kosong.
- [ ] **6. `prefers-reduced-motion`**
  Marquee & scroll-reveal tidak menghormati preferensi ini (bisa memicu mual).
- [ ] **7. Analytics + deploy yang benar**
  Pasang Vercel Analytics / Plausible / GA4; deploy ke Vercel/Netlify.
  `HashRouter` → `BrowserRouter` + prerender untuk SEO sudah selesai ✅ (lihat
  `scripts/prerender.mjs`). Setelah menambah project di Supabase, redeploy supaya
  HTML dan `sitemap.xml` ikut diperbarui.
- [x] **8. Audit kontras warna (WCAG)** ✅
  Teks `coral` di atas cream/pink kemungkinan gagal kontras AA.

## 🟢 Tier 3 — Refactor & polish

- [ ] **9. DRY: ekstrak komponen `ProjectCard`**
  Markup kartu di `components/Projects.tsx` & `pages/AllProjects.tsx` hampir
  identik. `categoryColor` juga diduplikasi di 3 file → pusatkan.
- [ ] **10. Rename `GlassCard` → `NeoCard`**
  Isinya sudah kartu brutalist, namanya masih menyesatkan.
- [ ] **11. Aksesibilitas modal & navigasi**
  Tambah *focus trap* + kembalikan fokus di `Lightbox.tsx`, serta *skip-to-content* link.
- [ ] **12. Favicon set + `manifest.json` (PWA)**
  `apple-touch-icon`, ikon berbagai ukuran, installable.
- [x] **13. Loading state / skeleton untuk gambar** ✅
  Tampilkan placeholder saat gambar dimuat (hindari "loncatan" layout).
- [ ] **14. Opsional**
  JSON-LD `Person` schema, `robots.txt`, `sitemap.xml`, tombol *back-to-top*,
  dukungan dwi-bahasa (ID/EN).

---

## 📌 Catatan implementasi

### ✅ Tambah PT ABC Kogen Dairy + 2 project (2026-09-05)

Organisasi, entri experience (IT Data Engineer, `sort_order 0` → paling atas), 10
technology baru, dan 2 project ber-narasi STAR penuh:

| Project | Slug | Kategori | sort_order |
|---|---|---|---|
| AutomaKIN | `automakin` | Professional | -2 |
| KINsight | `kinsight` | Professional | -1 |

`sort_order` negatif dipakai supaya keduanya tampil sebelum project lama (1–7)
tanpa perlu menomori ulang baris yang sudah ada — penomoran ulang akan merusak
sifat idempotent `seed.sql`.

Konten: `supabase/seed_akd_projects.sql` ⚠️ **draft, koreksi dulu**.
Blok galeri di file itu sengaja dikomentari — lihat catatan keamanan di dalamnya.

Kategori `Professional` diberi warna `bg-azure` (satu-satunya warna palet yang
belum terpakai) di `Projects.tsx`, `AllProjects.tsx`, dan `ProjectDetail.tsx`,
supaya tidak tertukar dengan `Personal` yang memakai `bg-grass`. Duplikasi
`categoryColor` di tiga file masih berlaku — lihat Tier 3 poin 9.


### ✅ Narasi STAR pada halaman detail project (2026-09-05)

Halaman detail sebelumnya hanya merender `overview text[]` sebagai satu daftar
checkmark seragam — tidak ada konteks masalah, kontribusi spesifik, maupun hasil.
Sekarang dipecah mengikuti **STAR** (Situation · Task · Action · Result), dengan
label di UI dinaturalkan supaya tidak terbaca seperti template CV:

| STAR | Kolom DB | Label di halaman |
|---|---|---|
| Situation | `situation` | The Problem |
| Task | `task` | The Goal |
| Action | `contributions` | What I Built |
| Result | `results` + `metrics` | Impact |

Halaman dibagi **dua lapis**: lapis 1 (STAR, untuk HR/recruiter) dan lapis 2
(`challenges` — Problem→Approach→Outcome per tantangan teknis, plus `lessons`)
untuk technical reviewer yang membuka portofolio sebelum interview.

**Urutan menjalankan SQL:**

1. DB baru → `supabase/schema.sql` (sudah memuat kolom STAR)
   DB lama → `supabase/migration_star_fields.sql`
2. `supabase/seed.sql` — data dasar
3. `supabase/seed_star.sql` — narasi STAR + caption galeri ⚠️ **draft, koreksi dulu**

Perbaikan lain yang ikut dikerjakan:

- `projects.summary` dan `project_images.caption` sudah ada di skema sejak awal
  tetapi tidak pernah di-`select` maupun dirender — sekarang dipakai.
- Header image project: `object-cover h-64/96` → `aspect-video object-contain`,
  karena screenshot UI terpotong sampai antarmukanya tidak terbaca.
- Sidebar diisi kartu **At a Glance**; project internal tanpa repo/demo kini
  menampilkan kartu penjelas, bukan ruang kosong.
- Caption galeri dirender di kartu gambar (dipotong 2 baris via `line-clamp-2`)
  **dan** utuh di dalam lightbox. Seluruh kartu jadi satu area klik.

### ✅ Bukti sertifikat (2026-09-05)

Sertifikat sebelumnya hanya berupa klaim teks. Sekarang tiap kartu bisa
menampilkan bukti, dengan dua jalur menurut kekuatannya:

1. **`credential_url`** — halaman verifikasi milik penerbit → tombol **Verify**.
   Paling kuat: dijamin pihak ketiga. Dipakai untuk 3 sertifikat Dicoding.
2. **`image_path`** — gambar sertifikat di bucket `documents` prefix
   `certificates/` → tombol **View**, membuka lightbox yang sama dengan galeri
   project. Dipakai untuk BNSP & Digital Talent Scholarship.

`file_path` (PDF) tetap didukung sebagai cadangan, tetapi gambar lebih disukai
karena PDF memaksa tab baru. Google Drive sengaja tidak dipakai: kalau izin
berbagi salah, pengunjung menabrak layar *"Request access"* dan Anda tidak akan
pernah tahu.

Tidak ada migrasi — keempat kolom sudah ada di skema sejak awal, hanya tidak
pernah di-`select`. Konten: `supabase/seed_certifications.sql` (perlu diisi URL
& nama file). `scripts/upload-assets.mjs` kini mengarahkan
`public/assets/images/certificates/*` ke bucket `documents`.


> Diperbarui 2026-06-20 — selesai: **poin 2, 4, 5, 13**. Build & `tsc --noEmit` hijau.

### ✅ 2 — SEO & social preview (`index.html`)
- `meta description`, `keywords`, `author`, `robots`.
- **Open Graph** (`og:title/description/image/url/type/site_name` + dimensi image).
- **Twitter Card** (`summary_large_image`).
- `theme-color` (light & dark) + `canonical`.
- Template **OG image** brutalist 1200×630: `public/assets/og-image.svg`.

### ✅ 4 & 13 — Lazy loading + skeleton (`components/SmartImage.tsx`)
- `SmartImage`: `loading="lazy"` + `decoding="async"`, skeleton `animate-pulse`
  saat loading, fade-in saat selesai, fallback ikon bila gambar gagal dimuat.
- Gambar above-the-fold (foto Hero, header Project Detail) pakai `eager` +
  `fetchPriority="high"` agar tidak ikut di-lazy (baik untuk LCP).
- Dipakai di: `Hero`, `Projects`, `AllProjects`, `ProjectDetail` (header + gallery).
  Logo perusahaan di `Experience` diberi `loading="lazy"`.

### ✅ 5 — Halaman 404 (`pages/NotFound.tsx`)
- Halaman 404 bergaya brutalist + tombol kembali ke Home.
- Route catch-all `path="*"` ditambahkan di `App.tsx`.

### ✅ 8 — Audit kontras warna (dark mode badge + coral)
- **Bug spesifisitas diperbaiki**: `.neo-tag` kini memakai
  `background-color: var(--surface)` (bukan `dark:bg-night`) sehingga override
  warna (`bg-accent`/`bg-coral`/`bg-grass`) menang di dark mode. Badge **durasi
  kerja, GPA, dan kategori project** kini tampil benar (teks gelap di atas warna terang).
- `coral` diperdalam `#FF5E3A` → `#EA4513` agar `text-coral` lebih kontras
  (light mode ~2.77:1 → ~3.6:1, lolos AA untuk teks besar/bold).
- Residual minor: `text-coral` ukuran kecil ~3.6:1 (lolos AA *large*, belum AA
  *normal* 4.5) — cukup untuk label aksen pendek; bisa diperdalam lagi bila perlu AA penuh.

## ⚠️ Langkah manual yang masih perlu dilakukan

- [x] **Ganti domain placeholder** — di `index.html`, ganti semua
  `https://your-domain.com` dengan domain final (canonical, og:url, og/twitter image). ✅
- [x] **Buat `og-image.png` (1200×630)** — export `public/assets/og-image.svg` ke
  PNG, simpan sebagai `public/assets/og-image.png`. Facebook/LinkedIn/X **tidak**
  merender OG image berformat SVG. (Buka SVG di browser lalu screenshot, atau
  pakai Figma/Inkscape.) ✅
- [x] **Validasi preview** via opengraph.xyz / cards-dev.twitter.com setelah deploy. ✅
- [ ] **(Opsional) Kompres & konversi WebP** untuk screenshot project agar lebih ringan.
