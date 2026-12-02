-- p10_join_kopma_25430041.sql
-- Modul 10: JOIN, kasus Kopma. Data: kopma_data_lanjutan.sql dari dosen, ONLY_FULL_GROUP_BY aktif.
-- "Harapan" hanya yang disebut buku; selebihnya isi dari hasil nyata Anda.
USE kopma_41;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ===== D.1 KI-02: barang terlaris Oktober. Jalur ERD: barang -> detail_penjualan -> penjualan =====
-- Harapan (buku): Roti Cokelat (18) teratas, disusul Penghapus (15)
SELECT b.kode_barang, b.nama_barang, SUM(d.qty_detail_penjualan) AS terjual
FROM detail_penjualan d
JOIN barang b ON b.id_barang = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY terjual DESC
LIMIT 5;

-- Titik Analisis 1 (usulan): barang laku di Oktober yang stoknya di bawah minimum, untuk petugas gudang
-- Harapan: Roti Cokelat muncul dengan stok, stok minimum, dan jumlah terjual Oktober
SELECT b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang,
       SUM(d.qty_detail_penjualan) AS terjual_okt
FROM barang b
JOIN detail_penjualan d ON d.id_barang = b.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE b.stok_barang < b.stok_min_barang
  AND p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
GROUP BY b.id_barang, b.kode_barang, b.nama_barang, b.stok_barang, b.stok_min_barang
ORDER BY terjual_okt DESC;

-- ===== D.2 KI-04: lima anggota belanja terbesar. Jalur ERD: anggota -> penjualan -> detail_penjualan =====
-- Harapan: cocokkan dengan Gambar 10.2 buku
SELECT a.no_anggota, a.nama_anggota,
       COUNT(DISTINCT p.id_penjualan) AS nota,
       SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS belanja
FROM anggota a
JOIN penjualan p ON p.id_anggota = a.id_anggota
JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.nama_anggota
ORDER BY belanja DESC
LIMIT 5;

-- ===== D.3 LEFT JOIN: barang yang belum pernah terjual =====
-- Harapan (buku): MKN-004 Wafer Cokelat, baris_terjual = 0
SELECT b.kode_barang, b.nama_barang, COUNT(d.id_barang) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(d.id_barang) = 0;

-- Titik Analisis 2: ganti COUNT(d.id_barang) menjadi COUNT(*). Harapan: Wafer Cokelat bernilai 1 dan HILANG dari hasil
SELECT b.kode_barang, b.nama_barang, COUNT(*) AS baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
HAVING COUNT(*) = 0;
-- Untuk melihat nilainya: tanpa HAVING
SELECT b.kode_barang, b.nama_barang, COUNT(*) AS baris_terjual
FROM barang b LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.kode_barang, b.nama_barang
ORDER BY baris_terjual;

-- ===== D.4 Perkalian Kartesius =====
-- Harapan (buku): 75 x 146 = 10950 baris
SELECT COUNT(*) AS baris_kartesius FROM penjualan, detail_penjualan;
-- Setelah syarat penggabungan. Harapan (buku): 146 baris (sama dengan jumlah baris detail_penjualan)
SELECT COUNT(*) AS baris_benar
FROM penjualan p JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;
-- Pembanding jumlah baris masing-masing tabel
SELECT (SELECT COUNT(*) FROM penjualan) AS baris_penjualan,
       (SELECT COUNT(*) FROM detail_penjualan) AS baris_detail;

-- Titik Analisis 3 (cara cepat mendeteksi): jalankan COUNT(*) pada JOIN-nya lebih dulu lalu bandingkan.
-- Hasil JOIN 1-ke-banyak yang benar tidak melebihi jumlah baris tabel anak; kalau hasilnya mendekati
-- baris_kiri x baris_kanan, ada syarat ON yang hilang.

-- ===== Latihan E =====
-- E1: nota Oktober beserta kasir dan anggota; pembeli umum tampil "Umum". Harapan (buku): 36 nota
SELECT p.no_nota_penjualan, p.tgl_penjualan, pt.nama_petugas AS kasir,
       IFNULL(a.nama_anggota, 'Umum') AS anggota
FROM penjualan p
JOIN petugas pt ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
WHERE p.tgl_penjualan >= '2026-10-01' AND p.tgl_penjualan < '2026-11-01'
ORDER BY p.tgl_penjualan;

-- E2: AB-04: harga pulpen di nota sebelum dan sesudah 15 Oktober vs harga sekarang
-- Harapan: nota sebelum 15 Okt harga_saat_nota 4000, sesudah 4500; harga_sekarang 4500 untuk semua baris
SELECT p.no_nota_penjualan, p.tgl_penjualan,
       d.harga_satuan_detail_penjualan AS harga_saat_nota,
       b.harga_jual_barang AS harga_sekarang
FROM detail_penjualan d
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
JOIN barang b ON b.id_barang = d.id_barang
WHERE b.nama_barang = 'Pulpen Gel 0.5'
ORDER BY p.tgl_penjualan;