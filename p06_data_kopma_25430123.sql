-- p06_data_kopma_25430123.sql
-- Pertemuan 6: data sampel Kopma (jalankan SETELAH p05_ddl_kopma_25430123.sql)
-- Nama: Rizqi | NIM: 25430123 | Basis data: kopma_123
-- Seluruh nama dan nomor adalah data fiktif untuk praktikum.
USE kopma_123;

-- ===== D.1 Data induk (induk dahulu, anak kemudian) =====

INSERT INTO petugas (kode_petugas, nama_petugas, peran_petugas) VALUES
  ('K01','Bagas Saputra','kasir'),
  ('K02','Nadia Fitriani','kasir'),
  ('K03','Agus Setiawan','kasir'),
  ('G01','Wahyu Hidayat','gudang'),
  ('P01','Lutfi Ramadhan','ketua');

INSERT INTO barang (kode_barang, nama_barang, kategori_barang, harga_jual_barang, stok_barang, stok_min_barang) VALUES
  ('ATK-001','Pulpen Gel 0.5','ATK',4000,120,20),
  ('ATK-002','Buku Tulis 58','ATK',6500,80,20),
  ('MNM-001','Air Mineral 600','minuman',4000,48,24),
  ('MKN-001','Roti Cokelat','makanan',5000,6,10),
  ('ATK-003','Penghapus Putih','ATK',2500,60,15),
  ('MKN-002','Keripik Singkong','makanan',7000,30,10);

INSERT INTO anggota (no_anggota, nim_anggota, nama_anggota, prodi_anggota, no_hp_anggota, status_anggota, tgl_daftar_anggota) VALUES
  ('A-0101','2543010101','Nabila Safitri','Ilmu Komputer','081200000101','aktif','2025-08-18'),
  ('A-0102','2543010102','Fikri Ramadhan','Ilmu Komputer','081200000102','aktif','2025-09-02'),
  ('A-0103','2443010103','Citra Maharani','Sistem Informasi',NULL,'aktif','2025-09-10'),
  ('A-0104','2343010104','Dedi Kurniawan','Teknik Informatika','081200000104','nonaktif','2024-02-12'),
  ('A-0105','2443010105','Putri Anggraini','Sistem Informasi','081200000105','nonaktif','2024-08-05');

INSERT INTO pemasok (nama_pemasok, telepon_pemasok, alamat_pemasok) VALUES
  ('CV Mitra Kampus','0725-700111','Jl. Ki Hajar Dewantara 8, Metro'),
  ('UD Segar Jaya','0725-700222','Jl. Sudirman 21, Metro');

-- ===== D.2 Nota penjualan (kunci tamu diambil dari kode alami, bukan ditebak) =====

-- Nota 1: anggota aktif A-0101, petugas K01
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2610-0001', '2026-10-05 09:30:00', p.id_petugas, a.id_anggota, 30000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0101' WHERE p.kode_petugas = 'K01';

-- Nota 2: pembeli umum (tanpa anggota), petugas K02
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2610-0002', '2026-10-05 13:05:00', p.id_petugas, NULL, 20000
FROM petugas p WHERE p.kode_petugas = 'K02';

-- Nota 3: anggota nonaktif A-0105 (masih punya penjualan), petugas K03
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2610-0003', '2026-10-06 10:40:00', p.id_petugas, a.id_anggota, 15000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0105' WHERE p.kode_petugas = 'K03';

-- Nota 4: anggota aktif A-0102, petugas K01
INSERT INTO penjualan (no_nota_penjualan, tgl_penjualan, id_petugas, id_anggota, bayar_penjualan)
SELECT 'PJ-2610-0004', '2026-10-07 15:20:00', p.id_petugas, a.id_anggota, 40000
FROM petugas p JOIN anggota a ON a.no_anggota = 'A-0102' WHERE p.kode_petugas = 'K01';

-- Detail: harga satuan DISALIN dari harga jual saat itu (INSERT ... SELECT)
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 3, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'ATK-001' WHERE pj.no_nota_penjualan = 'PJ-2610-0001';
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 2, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'ATK-002' WHERE pj.no_nota_penjualan = 'PJ-2610-0001';
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 1, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'MNM-001' WHERE pj.no_nota_penjualan = 'PJ-2610-0001';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 2, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'MKN-001' WHERE pj.no_nota_penjualan = 'PJ-2610-0002';
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 2, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'MNM-001' WHERE pj.no_nota_penjualan = 'PJ-2610-0002';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 4, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'ATK-003' WHERE pj.no_nota_penjualan = 'PJ-2610-0003';
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 1, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'ATK-001' WHERE pj.no_nota_penjualan = 'PJ-2610-0003';

INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 5, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'ATK-002' WHERE pj.no_nota_penjualan = 'PJ-2610-0004';
INSERT INTO detail_penjualan (id_penjualan, id_barang, qty_detail_penjualan, harga_satuan_detail_penjualan)
SELECT pj.id_penjualan, b.id_barang, 1, b.harga_jual_barang FROM penjualan pj JOIN barang b ON b.kode_barang = 'MKN-002' WHERE pj.no_nota_penjualan = 'PJ-2610-0004';

-- Kurangi stok sesuai qty yang terjual (WHERE memakai kolom kunci unik kode_barang)
UPDATE barang SET stok_barang = stok_barang - 4 WHERE kode_barang = 'ATK-001';
UPDATE barang SET stok_barang = stok_barang - 7 WHERE kode_barang = 'ATK-002';
UPDATE barang SET stok_barang = stok_barang - 4 WHERE kode_barang = 'ATK-003';
UPDATE barang SET stok_barang = stok_barang - 3 WHERE kode_barang = 'MNM-001';
UPDATE barang SET stok_barang = stok_barang - 2 WHERE kode_barang = 'MKN-001';
UPDATE barang SET stok_barang = stok_barang - 1 WHERE kode_barang = 'MKN-002';

-- Pesanan pembelian: Roti Cokelat stoknya di bawah batas minimum (status dipesan, stok belum bertambah)
INSERT INTO pembelian (no_faktur_pembelian, tgl_pembelian, status_pembelian, id_pemasok)
SELECT 'FK-2610-001', '2026-10-07', 'dipesan', id_pemasok FROM pemasok WHERE nama_pemasok = 'UD Segar Jaya';
INSERT INTO detail_pembelian (id_pembelian, id_barang, qty_detail_pembelian, harga_beli_detail_pembelian)
SELECT pb.id_pembelian, b.id_barang, 40, 3500 FROM pembelian pb JOIN barang b ON b.kode_barang = 'MKN-001' WHERE pb.no_faktur_pembelian = 'FK-2610-001';

-- ===== Bukti: jumlah baris per tabel =====
SELECT 'petugas' AS tabel, COUNT(*) AS jumlah_baris FROM petugas
UNION ALL SELECT 'anggota', COUNT(*) FROM anggota
UNION ALL SELECT 'barang', COUNT(*) FROM barang
UNION ALL SELECT 'pemasok', COUNT(*) FROM pemasok
UNION ALL SELECT 'penjualan', COUNT(*) FROM penjualan
UNION ALL SELECT 'detail_penjualan', COUNT(*) FROM detail_penjualan
UNION ALL SELECT 'pembelian', COUNT(*) FROM pembelian
UNION ALL SELECT 'detail_pembelian', COUNT(*) FROM detail_pembelian;
