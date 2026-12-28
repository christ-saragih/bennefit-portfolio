-- =============================================================================
--  MIGRASI — kategori teknologi baru: 'data'
--  Dipakai untuk grup "Data" di section Technical Skills.
--
--  Jalankan SENDIRI (terpisah), SEBELUM `seed_akd_projects.sql` dan
--  `update_portfolio_2026_12.sql`. Postgres tidak mengizinkan nilai enum baru
--  dipakai di transaksi yang sama dengan saat ia dibuat, jadi jangan digabung
--  dengan file lain dalam satu kali Run. Aman dijalankan ulang.
-- =============================================================================
alter type tech_category add value if not exists 'data' after 'backend';
