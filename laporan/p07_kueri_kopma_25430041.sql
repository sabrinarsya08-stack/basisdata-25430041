-- p07_kueri_kopma_25430041.sql
-- Modul 7: SELECT dan fungsi skalar, kasus Kopma.
-- Asumsi data: basis data dibangun ulang dari p05_ddl + p06_data (TANPA p06_langkah).
-- Jika p06_langkah sudah dijalankan: stok MKN-001 = 6, harga roti = 5300, A-0121 sudah pindah ke anggota_arsip.
-- Sesuaikan nama basis data dengan milik Anda (kopma_41 atau kopma_041).
USE kopma_41;

-- ===== D.1 Proyeksi dan penyaringan =====

-- KI-03: barang yang perlu dipesan ulang
-- Harapan: 1 baris, MKN-001 | Roti Cokelat | 4 | 10 | 6
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang,
       stok_min_barang - stok_barang AS kurang
FROM barang
WHERE stok_barang < stok_min_barang
ORDER BY kurang DESC;

-- Barang kategori ATK atau minuman (IN)
-- Harapan: 3 baris: ATK-001, ATK-002, MNM-001
SELECT kode_barang, nama_barang, kategori_barang
FROM barang
WHERE kategori_barang IN ('ATK', 'minuman')
ORDER BY kode_barang;

-- Nota pada rentang 24-25 September 2026 (BETWEEN)
-- Harapan: 3 baris: PJ-2609-0142, PJ-2609-0143, PJ-2609-0144
SELECT no_nota_penjualan, tgl_penjualan
FROM penjualan
WHERE tgl_penjualan BETWEEN '2026-09-24 00:00:00' AND '2026-09-25 23:59:59'
ORDER BY tgl_penjualan;

-- Anggota tanpa nomor HP (IS NULL)
-- Harapan: 1 baris: A-0121 | Dwi Santoso
SELECT no_anggota, nama_anggota
FROM anggota
WHERE no_hp_anggota IS NULL;

-- Titik Analisis 1: kueri INI harus galat. Jalankan sebagai uji, lalu perbaiki di bawahnya.
-- Harapan: ERROR 1054 Unknown column 'kurang' in 'where clause'
SELECT kode_barang, stok_min_barang - stok_barang AS kurang
FROM barang
WHERE kurang > 0;
-- Perbaikan tanpa alias. Harapan: 1 baris, MKN-001 | 6
SELECT kode_barang, stok_min_barang - stok_barang AS kurang
FROM barang
WHERE stok_min_barang - stok_barang > 0;

-- ===== D.2 Pola teks dan nilai kosong =====

-- Anggota bernama mengandung huruf "a", label mudah dibaca
-- (alias tanggal saya beri nama tgl_daftar agar ORDER BY memakai kolom asli bertipe DATE, bukan teks hasil format)
-- Harapan: 4 baris berurutan Bagas Pratama (A-0458) 20-08-2025 | 081234560002 | Diskon 5%
--                           Anindya Putri (A-0457) 18-08-2025 | 081234560001 | Diskon 5%
--                           Dwi Santoso (A-0121) 12-02-2024 | - | Tanpa diskon
--                           Citra Maharani (A-0120) 10-02-2024 | 081234560003 | Tanpa diskon
SELECT CONCAT(nama_anggota, ' (', no_anggota, ')') AS anggota,
       DATE_FORMAT(tgl_daftar_anggota, '%d-%m-%Y') AS tgl_daftar,
       IFNULL(no_hp_anggota, '-') AS hp,
       CASE status_anggota WHEN 'aktif' THEN 'Diskon 5%'
            ELSE 'Tanpa diskon' END AS keterangan
FROM anggota
WHERE nama_anggota LIKE '%a%'
ORDER BY tgl_daftar_anggota DESC
LIMIT 5;

-- Titik Analisis 2: perbandingan dengan NULL
-- Harapan: Empty set (0 baris), walau ada anggota tanpa HP
SELECT no_anggota, nama_anggota FROM anggota WHERE no_hp_anggota = NULL;
-- Yang benar. Harapan: 1 baris A-0121
SELECT no_anggota, nama_anggota FROM anggota WHERE no_hp_anggota IS NULL;
-- Menangkap NULL sekaligus string kosong. Harapan: 1 baris A-0121
SELECT no_anggota, nama_anggota FROM anggota
WHERE no_hp_anggota IS NULL OR no_hp_anggota = '';

-- ===== D.3 Tanggal dan perhitungan per baris =====

-- Lama keanggotaan dalam hari dan kategori baru/lama (batas 180 hari)
-- Harapan: semua 'lama' (semua daftar > 180 hari lalu). Per 2 Des 2026 kira-kira:
--   A-0457 = 471 hari, A-0458 = 469, A-0120 = 1026, A-0121 = 1024. Angka berubah mengikuti tanggal Anda menjalankan.
SELECT no_anggota, nama_anggota, tgl_daftar_anggota,
       DATEDIFF(CURDATE(), tgl_daftar_anggota) AS hari_anggota,
       IF(DATEDIFF(CURDATE(), tgl_daftar_anggota) < 180, 'baru', 'lama') AS kategori
FROM anggota
ORDER BY tgl_daftar_anggota DESC;

-- Subtotal tiap baris detail nota PJ-2609-0142 (pada data segar id_penjualan = 1)
-- Harapan: 3 baris: (id_barang 1, qty 3, 4000, subtotal 12000), (2, 2, 6500, 13000), (3, 1, 4000, 4000)
-- Jumlah manual 12000 + 13000 + 4000 = 29000; bandingkan dengan nota Modul 2.
SELECT id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan,
       qty_detail_penjualan * harga_satuan_detail_penjualan AS subtotal
FROM detail_penjualan
WHERE id_penjualan = 1
ORDER BY id_barang;

-- ===== Latihan E =====

-- E1: nama kapital dan harga format Rupiah
-- Harapan (urut kode): PULPEN GEL 0.5 Rp4.000 | BUKU TULIS 58 Rp6.500 | ROTI COKELAT Rp5.000 | AIR MINERAL 600 Rp4.000
SELECT UPPER(nama_barang) AS nama,
       CONCAT('Rp', FORMAT(harga_jual_barang, 0, 'id_ID')) AS harga
FROM barang
ORDER BY kode_barang;

-- E2: salah semantik tetapi berjalan. Maksud: ATK atau minuman YANG stoknya di bawah minimum.
-- Karena AND diproses lebih dulu daripada OR, hasilnya: semua ATK + minuman yang kurang stok.
-- Harapan hasil salah: 2 baris (ATK-001, ATK-002) padahal stok keduanya di atas minimum.
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang
FROM barang
WHERE kategori_barang = 'ATK' OR kategori_barang = 'minuman' AND stok_barang < stok_min_barang;
-- Perbaikan dengan tanda kurung. Harapan: Empty set (belum ada ATK atau minuman di bawah minimum)
SELECT kode_barang, nama_barang, stok_barang, stok_min_barang
FROM barang
WHERE (kategori_barang = 'ATK' OR kategori_barang = 'minuman') AND stok_barang < stok_min_barang;