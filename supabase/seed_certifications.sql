-- =============================================================================
--  SEED — BUKTI SERTIFIKAT (verification URL + file di Storage)
--  Jalankan SETELAH `seed.sql`. Aman dijalankan ulang.
--
--  Tidak ada migrasi yang dibutuhkan: kolom credential_id, credential_url,
--  file_path, dan image_path sudah ada di `schema.sql` sejak awal — hanya belum
--  pernah diisi maupun dibaca.
--
--  DUA JALUR BUKTI, sesuai kekuatannya:
--
--   1. credential_url — halaman verifikasi milik PENERBIT. Paling kuat, karena
--      yang menjamin pihak ketiga, bukan Anda. Dipakai untuk 3 sertifikat Dicoding.
--      → Tombol "Verify" di kartu sertifikat.
--
--   2. image_path — gambar sertifikat di Storage bucket `documents`, prefix
--      `certificates/`. Dipakai untuk BNSP dan Digital Talent Scholarship yang
--      tidak punya URL verifikasi publik.
--      → Tombol "View", membuka lightbox tanpa keluar dari halaman.
--
--  file_path (PDF) tetap didukung kode sebagai cadangan, tetapi image_path lebih
--  disukai: PDF selalu memaksa tab baru. Bila keduanya diisi, image_path menang.
-- =============================================================================


-- -------------------------------------------------------------------
--  LANGKAH 1 — Siapkan file gambar (hanya untuk jalur 2)
-- -------------------------------------------------------------------
--  Simpan scan/screenshot sertifikat sebagai PNG atau JPG di:
--
--      public/assets/images/certificates/
--        ├── bnsp-junior-web-developer.png
--        └── dts-vsga.png
--
--  Lalu unggah ke Storage:
--
--      npm run upload-assets
--
--  Script sudah diarahkan: `images/certificates/*` → bucket `documents`
--  dengan prefix `certificates/`. Jadi `image_path` di bawah cukup ditulis
--  'certificates/<nama-file>'.
--
--  ⚠️  Periksa dulu isi sertifikatnya. Nama lengkap tidak masalah — memang itu
--      yang membuktikan sertifikat itu milik Anda. Tapi kalau tercetak NIK,
--      nomor KTP, atau tanggal lahir, tutup bagian itu sebelum diunggah.


-- -------------------------------------------------------------------
--  LANGKAH 2 — Isi URL verifikasi Dicoding
-- -------------------------------------------------------------------
--  Ambil dari dashboard Dicoding Anda: buka sertifikatnya, salin tautan
--  publiknya (formatnya biasanya https://www.dicoding.com/certificates/XXXXXXXX).
--  `credential_id` = kode di akhir URL — sebagian recruiter mengeceknya manual.

update certifications set
  credential_url = 'https://www.dicoding.com/certificates/1RXYL7531PVM',
  credential_id  = '1RXYL7531PVM'
where name = 'Learn to Build Web Apps with React';

update certifications set
  credential_url = 'https://www.dicoding.com/certificates/KEXL8R1Q4ZG2',
  credential_id  = 'KEXL8R1Q4ZG2'
where name = 'Learn to Build Front-End Web for Beginners';

update certifications set
  credential_url = 'https://www.dicoding.com/certificates/1RXY6L51KZVM',
  credential_id  = '1RXY6L51KZVM'
where name = 'Learn to Back-End Beginner with JavaScript';


-- -------------------------------------------------------------------
--  LANGKAH 3 — Tautkan gambar sertifikat yang sudah diunggah
-- -------------------------------------------------------------------
update certifications set
  image_path = 'certificates/bnsp-junior-web-developer.png'
where name = 'Junior Web Developer';

update certifications set
  image_path = 'certificates/dts-vsga.png'
where name = 'Vocational School Graduate Academy';

--  Catatan: BNSP punya portal verifikasi resmi. Kalau Anda punya tautan atau
--  nomor registrasinya, isi juga `credential_url` / `credential_id` di atas —
--  kedua tombol ("Verify" dan "View") bisa muncul berdampingan, dan tautan
--  penerbit selalu lebih meyakinkan daripada gambar yang Anda host sendiri.


-- =============================================================================
--  Verifikasi:
--    select name,
--           credential_url is not null as has_verify_link,
--           image_path     is not null as has_image,
--           file_path      is not null as has_pdf
--    from certifications
--    order by sort_order;
--
--  Sertifikat tanpa satu pun bukti tetap tampil normal — tombolnya saja yang
--  tidak muncul. Jadi aman dijalankan sebagian dulu.
-- =============================================================================
