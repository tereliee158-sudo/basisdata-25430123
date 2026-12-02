-- p06_uji_kopma_25430123.sql
-- Skenario uji Kopma (D.3, D.4) dan Latihan E.
-- Jalankan SATU PERINTAH PER KALI di phpMyAdmin setelah p05_ddl_kopma dan p06_data_kopma.
-- Perintah bertanda [DITOLAK] harus menghasilkan galat; salin hasil nyatanya ke p06_uji_kopma_25430123.md.
USE kopma_123;

-- UJ-01 (positif): nota baru dengan anggota aktif
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2610-0005', '2026-10-08 10:00:00', p.id_petugas, a.id_anggota, 10000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0102' WHERE p.kode_petugas = 'K03';

-- UJ-02 (positif): nota tanpa anggota (pembeli umum), id_anggota harus NULL
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2610-0006', '2026-10-08 11:15:00', p.id_petugas, NULL, 5000
FROM petugas p WHERE p.kode_petugas = 'K02';
SELECT no_nota_penjualan, id_anggota FROM penjualan WHERE no_nota_penjualan = 'PJ-2610-0006';

-- UJ-03 [DITOLAK, 4025]: stok diubah menjadi -5
UPDATE barang SET stok_barang = -5 WHERE kode_barang = 'ATK-001';

-- UJ-04 [DITOLAK, 1062]: nota dengan nomor yang sudah ada
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2610-0001', '2026-10-08 12:00:00', 1, 1, 1000);

-- UJ-05 [DITOLAK, 4025]: detail dengan qty 0 (id 1 = nota PJ-2610-0001, id 4 = Roti Cokelat)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
VALUES (1, 4, 0, 5000);

-- UJ-06 [DITOLAK, 1062]: anggota dengan NIM kembar
INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, status_anggota, tgl_daftar_anggota)
VALUES ('A-0199', '2543010101', 'Uji Kembar', 'Ilmu Komputer', 'aktif', '2026-10-08');

-- UJ-07 [DITOLAK, 1452]: penjualan oleh petugas tidak dikenal
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
VALUES ('PJ-2610-0099', '2026-10-08 12:30:00', 99, NULL, 1000);

-- UJ-08 [DITOLAK, 1175]: UPDATE tanpa WHERE pada mode aman
SET SESSION sql_safe_updates = 1;
UPDATE barang SET harga_jual_barang = harga_jual_barang * 1.1;

-- UJ-09 (positif): UPDATE dengan syarat kolom kunci pada mode aman
UPDATE barang SET harga_jual_barang = harga_jual_barang * 1.1
WHERE kategori_barang = 'ATK' AND id_barang > 0;
-- Pembuktian Titik Analisis 1: harga di nota lama tidak berubah
SELECT b.kode_barang, b.harga_jual_barang AS harga_sekarang, d.harga_satuan_detail_penjualan AS harga_di_nota
FROM detail_penjualan d JOIN barang b ON b.id_barang = d.id_barang
JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.no_nota_penjualan = 'PJ-2610-0001';

-- UJ-10 (positif): hapus nota uji kedua, detailnya ikut terhapus (ON DELETE CASCADE)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 1, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'MKN-002' WHERE pj.no_nota_penjualan = 'PJ-2610-0006';
SELECT COUNT(*) AS detail_sebelum FROM detail_penjualan WHERE id_penjualan = (SELECT id_penjualan FROM penjualan WHERE no_nota_penjualan = 'PJ-2610-0006');
DELETE FROM penjualan WHERE no_nota_penjualan = 'PJ-2610-0006';
SELECT COUNT(*) AS detail_sesudah FROM detail_penjualan d WHERE NOT EXISTS (SELECT 1 FROM penjualan p WHERE p.id_penjualan = d.id_penjualan);

-- UJ-11 [DITOLAK, 1451]: hapus petugas yang pernah melayani penjualan
DELETE FROM petugas WHERE kode_petugas = 'K01';

-- UJ-12 (diperkirakan GAGAL): penjualan qty 500 padahal stok Roti Cokelat hanya 4 (aturan stok belum dijaga server)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 500, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'MKN-001' WHERE pj.no_nota_penjualan = 'PJ-2610-0005';
-- Bersihkan hasil uji gagal agar data kembali konsisten
DELETE FROM detail_penjualan
WHERE qty_detail_penjualan = 500 AND id_penjualan = (SELECT id_penjualan FROM penjualan WHERE no_nota_penjualan = 'PJ-2610-0005');

-- ===== Latihan E.1: arsipkan anggota nonaktif yang mendaftar sebelum 2025 (kecuali yang masih punya penjualan) =====
DROP TABLE IF EXISTS anggota_arsip;
CREATE TABLE anggota_arsip LIKE anggota;
INSERT INTO anggota_arsip
SELECT * FROM anggota
WHERE status_anggota = 'nonaktif' AND tgl_daftar_anggota < '2025-01-01'
  AND id_anggota NOT IN (SELECT id_anggota FROM penjualan WHERE id_anggota IS NOT NULL);
DELETE FROM anggota
WHERE status_anggota = 'nonaktif' AND tgl_daftar_anggota < '2025-01-01' AND id_anggota > 0
  AND id_anggota NOT IN (SELECT id_anggota FROM penjualan WHERE id_anggota IS NOT NULL);
SELECT no_anggota, status_anggota FROM anggota_arsip;
SELECT no_anggota, status_anggota FROM anggota WHERE status_anggota = 'nonaktif';

-- ===== Latihan E.2: naikkan harga makanan 5%, dibulatkan ke ratusan terdekat =====
UPDATE barang SET harga_jual_barang = ROUND(harga_jual_barang * 1.05, -2)
WHERE kategori_barang = 'makanan' AND id_barang > 0;
SELECT kode_barang, harga_jual_barang FROM barang WHERE kategori_barang = 'makanan';
