-- p07_kueri_25430041.sql
-- Milestone Proyek 7: 11 kueri SATU tabel untuk KI proyek (skema Kopma pada p05_ddl_kopma_25430041.sql).
-- DRAF dari asisten. Sesuai aturan buku, tinjau tiap komentar "Harapan", tulis ulang dengan kata-kata Anda,
-- dan jangan jalankan sebelum Anda yakin dengan perkiraannya.
-- Data: p06_data_kopma_25430041.sql (tanpa p06_langkah). Nama basis data mengikuti DDL yang Anda jalankan.
USE kopma_041;

-- Q01 | KI-03 | Barang apa yang harus dipesan ulang karena stoknya di bawah batas minimum?
-- Harapan: 1 baris: MKN-001 | Roti Cokelat | 4 | 10 | kurang 6
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
       stok_min_barang - stok_barang AS kurang
FROM barang
WHERE stok_barang < stok_min_barang
ORDER BY kurang DESC;

-- Q02 | KI-03 | Bagaimana status stok tiap barang (aman, hampir habis, perlu dipesan)?
-- Harapan: 4 baris urut kode: ATK-001 aman, ATK-002 aman, MKN-001 perlu dipesan, MNM-001 hampir habis
SELECT kode_barang, nama_barang, stok_barang,
       CASE WHEN stok_barang < stok_min_barang THEN 'perlu dipesan'
            WHEN stok_barang < stok_min_barang * 2 THEN 'hampir habis'
            ELSE 'aman' END AS status_stok
FROM barang
ORDER BY kode_barang;

-- Q03 | KI-03 (pendukung) | Barang apa saja yang termasuk kategori ATK atau minuman?
-- Harapan: 3 baris: ATK-001, ATK-002, MNM-001
SELECT kode_barang, nama_barang, kategori_barang
FROM barang
WHERE kategori_barang IN ('ATK', 'minuman')
ORDER BY kode_barang;

-- Q04 | KI-03 (pendukung) | Barang mana yang namanya mengandung kata "Cokelat"?
-- Harapan: 1 baris: MKN-001 | Roti Cokelat
SELECT kode_barang, nama_barang
FROM barang
WHERE nama_barang LIKE '%Cokelat%';

-- Q05 | KI-02 (pendukung) | Barang mana yang harganya antara Rp4.000 dan Rp5.000?
-- Harapan: 3 baris urut kode: ATK-001 (4000), MKN-001 (5000), MNM-001 (4000)
SELECT kode_barang, nama_barang, harga_jual_barang
FROM barang
WHERE harga_jual_barang BETWEEN 4000 AND 5000
ORDER BY kode_barang;

-- Q06 | KI-01 (pendukung, hanya jumlah nota) | Nota apa saja pada 24-25 September 2026, dan jam berapa?
-- Harapan: 3 baris urut waktu: PJ-2609-0142 (24-09-2026 10:15), PJ-2609-0143 (24-09-2026 11:30), PJ-2609-0144 (25-09-2026 09:05)
SELECT no_nota_penjualan,
       DATE_FORMAT(tgl_penjualan, '%d-%m-%Y %H:%i') AS waktu
FROM penjualan
WHERE tgl_penjualan >= '2026-09-24' AND tgl_penjualan < '2026-09-26'
ORDER BY tgl_penjualan;

-- Q07 | KI-01 (pendukung), AB-02 | Nota mana yang dibeli pembeli umum (bukan anggota)?
-- Harapan: 1 baris: PJ-2609-0144
SELECT no_nota_penjualan, tgl_penjualan
FROM penjualan
WHERE id_anggota IS NULL;

-- Q08 | KI-04 / KI-05 (pendukung) | Anggota mana yang belum mengisi nomor HP?
-- Harapan: 1 baris: A-0121 | Dwi Santoso
SELECT no_anggota, nama_anggota
FROM anggota
WHERE no_hp_anggota IS NULL;

-- Q09 | KI-04 / KI-05 (pendukung), AB-02 | Siapa anggota Kopma beserta keterangan diskonnya?
-- Harapan: 4 baris urut nama: Anindya Putri (A-0457) Diskon 5%; Bagas Pratama (A-0458) Diskon 5%;
--          Citra Maharani (A-0120) Tanpa diskon; Dwi Santoso (A-0121) Tanpa diskon
SELECT CONCAT(nama_anggota, ' (', no_anggota, ')') AS anggota,
       CASE status_anggota WHEN 'aktif' THEN 'Diskon 5%' ELSE 'Tanpa diskon' END AS keterangan
FROM anggota
ORDER BY nama_anggota;

-- Q10 | KI-05 (pendukung) | Anggota mana yang mendaftar pada tahun 2025?
-- Harapan: 2 baris: A-0457 Anindya Putri (18-08-2025), A-0458 Bagas Pratama (20-08-2025)
SELECT no_anggota, nama_anggota, DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y') AS tgl_daftar
FROM anggota
WHERE YEAR(tgl_daftar_anggota) = 2025
ORDER BY tgl_daftar_anggota;

-- Q11 | pendukung semua KI | Siapa saja petugas berperan kasir (nama huruf kapital)?
-- Harapan: 3 baris urut kode: K01 DIMAS, K02 SARI, K03 RINA
SELECT kode_petugas, UPPER(nama_petugas) AS kasir
FROM petugas
WHERE peran_petugas = 'kasir'
ORDER BY kode_petugas;

-- ===== KI yang BELUM dapat dijawab dengan satu tabel =====
-- KI-01 omzet per hari/bulan : butuh penjualan + detail_penjualan dan SUM/GROUP BY (Pertemuan 9)
-- KI-02 lima barang terlaris  : butuh detail_penjualan + barang, SUM, GROUP BY (Pertemuan 9-10)
-- KI-04 sepuluh anggota belanja terbesar : tiga tabel (Pertemuan 10)
-- KI-05 perolehan dan penukaran poin loyalitas : skema belum punya kolom/tabel poin.
--       Perlu perubahan skema (TAMBAHAN E.1) lalu agregasi dan JOIN (Pertemuan 9-10).