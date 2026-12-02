# Jawaban Modul 7 (Kasus Kopma): Pertemuan 07

NIM 25430041 | Skrip: `p07_kueri_kopma_25430041.sql`

> Kolom "Hasil nyata" dan "Status" wajib diisi dari layar Anda setelah menjalankan setiap kueri. Kolom "Harapan" adalah hitungan saya dari isi skrip data, bukan hasil dari komputer Anda. Jalankan pada basis data yang dibangun ulang dari `p05_ddl` + `p06_data` (tanpa `p06_langkah`); jika `p06_langkah` sudah dijalankan, lihat catatan di kepala skrip.

## 1. Pemetaan Kueri ke Kebutuhan

| No | Kueri | Menjawab | Fungsi/operator | Harapan | Hasil nyata | Status |
|---|---|---|---|---|---|---|
| 1 | Barang di bawah stok minimum | KI-03 | `<`, alias, ORDER BY | MKN-001, kurang 6 | [salin] | [ ] |
| 2 | Barang ATK atau minuman | pertanyaan penyaringan | IN | 3 baris | [salin] | [ ] |
| 3 | Nota 24-25 Sep 2026 | penyaringan tanggal | BETWEEN | 3 baris (0142, 0143, 0144) | [salin] | [ ] |
| 4 | Anggota tanpa HP | pertanyaan Ketua | IS NULL | A-0121 | [salin] | [ ] |
| 5 | Label anggota | penyajian | CONCAT, DATE_FORMAT, IFNULL, CASE, LIKE, LIMIT | 4 baris, urut Bagas, Anindya, Dwi, Citra | [salin] | [ ] |
| 6 | Lama keanggotaan | pertanyaan Ketua | DATEDIFF, CURDATE, IF | semua "lama" | [salin] | [ ] |
| 7 | Subtotal baris nota 0142 | rincian nota | perkalian per baris | 12000, 13000, 4000 | [salin] | [ ] |
| 8 | Latihan E1 | penyajian | UPPER, FORMAT, CONCAT | 4 baris huruf kapital dan Rp | [salin] | [ ] |

Pertanyaan Ketua "nota mana yang dibayar dengan uang pas" belum bisa dijawab di modul ini karena membutuhkan total nota (agregat, Pertemuan 9).

## 2. Alasan Pemilihan Fungsi Skalar
- `CONCAT` menggabung nama dan nomor agar satu kolom mudah dibaca Ketua; `DATE_FORMAT` mengubah tanggal ISO menjadi format Indonesia; `IFNULL` menampilkan "-" untuk HP kosong; `CASE` mengubah status menjadi keterangan diskon (AB-02).
- `DATEDIFF` dan `CURDATE` menghitung lama keanggotaan dalam hari, `IF` memberi kategori baru/lama.
- `UPPER` dan `FORMAT(..., 'id_ID')` menyajikan nama dan harga sesuai tampilan.

## 3. Titik Analisis

**Titik Analisis 1.** `WHERE kurang > 0` menimbulkan **ERROR 1054 Unknown column 'kurang' in 'where clause'**. Urutan evaluasi logis: FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY, LIMIT. Alias `kurang` baru dibuat pada tahap SELECT, sedangkan WHERE dievaluasi lebih dulu sehingga alias belum ada. ORDER BY berjalan setelah SELECT, itu sebabnya alias dikenal di sana. Syarat setara tanpa alias: `WHERE stok_min_barang - stok_barang > 0` (atau `WHERE stok_barang < stok_min_barang`).

**Titik Analisis 2.** NULL berarti nilai tidak diketahui atau tidak ada. Perbandingan apa pun dengan NULL (`= NULL`, `<> NULL`) menghasilkan UNKNOWN, bukan TRUE, dan WHERE hanya meloloskan baris yang bernilai TRUE, jadi hasilnya kosong. Kueri yang benar: `WHERE no_hp_anggota IS NULL`. String kosong `''` adalah nilai yang diketahui, yaitu teks dengan panjang nol, sehingga `'' = ''` bernilai TRUE dan tidak sama dengan NULL. `IFNULL` hanya mengganti NULL, bukan `''`; untuk menangkap keduanya tulis `IS NULL OR = ''`.

**Titik Analisis 3.** Subtotal dihitung per baris dari kolom baris itu sendiri sehingga cukup ekspresi skalar. Total nota mengharuskan menggabungkan banyak baris detail menjadi satu nilai, dan fungsi skalar tidak bisa melakukannya. Dibutuhkan fungsi agregat `SUM` bersama `GROUP BY` (Pertemuan 9).

## 4. Latihan E
**E1.** `UPPER(nama_barang)` dan `CONCAT('Rp', FORMAT(harga_jual_barang, 0, 'id_ID'))`. Jika versi MariaDB Anda menampilkan `4,000`, ganti dengan `CONCAT('Rp', REPLACE(FORMAT(harga_jual_barang, 0), ',', '.'))`.

**E2.** Kesalahan semantik: `WHERE kategori_barang='ATK' OR kategori_barang='minuman' AND stok_barang < stok_min_barang`. AND diproses sebelum OR, jadi kondisi stok hanya menempel pada "minuman", dan semua ATK tetap muncul meski stoknya aman (2 baris). Tidak ada galat, tetapi hasilnya tidak menjawab pertanyaan. Perbaikan dengan kurung: `WHERE (kategori_barang='ATK' OR kategori_barang='minuman') AND stok_barang < stok_min_barang` menghasilkan Empty set.

## 5. Tangkapan Layar yang Diperlukan
1. Hasil setiap kueri (delapan kelompok di tabel pemetaan), dengan akun `mhs_41`/`mhs_041` dan jam sistem terlihat.
2. Galat 1054 pada Titik Analisis 1 dan versi perbaikannya.
3. Hasil `= NULL` (kosong) dan `IS NULL` (A-0121).
4. Hasil kesalahan semantik E2 beserta perbaikannya.
5. Bukti Git: commit `p07: kueri kopma`.

## 6. Kesimpulan (draf, sesuaikan)
Kueri SELECT dapat menyaring dan menyajikan data Kopma dengan operator dan fungsi skalar, tetapi hasil harus selalu dicek terhadap yang diharapkan karena kesalahan semantik, seperti OR tanpa kurung atau perbandingan dengan NULL, tidak memunculkan galat. Pertanyaan yang butuh total atau pengelompokan, seperti total nota dan nota uang pas, belum terjawab dan dilanjutkan di Pertemuan 9.

## 7. Pernyataan Penggunaan AI
Isi dengan jujur. Draf kueri dan jawaban ini disusun dengan bantuan Claude; Anda yang menjalankan, memverifikasi hasil di layar, dan bertanggung jawab atas isi laporan.