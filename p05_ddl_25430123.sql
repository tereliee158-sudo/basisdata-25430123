-- p05_ddl_25430123.sql
-- Pertemuan 5, Milestone Proyek 5: DDL proyek Perpustakaan
-- Nama: Rizqi | NIM: 25430123 | Basis data: perpus_123
-- Rujukan AB-xx : p02_kebutuhan_data_25430123.md
-- Nilai turunan : p04_normalisasi_25430123.md (stok tersedia, status peminjaman, lama keterlambatan
--                 dihitung, tidak disimpan)
-- Parameter personal: P = (23 mod 9) + 1 = 6 -> batas item per peminjaman = P + 2 = 8;
--                     denda harian = Rp6.000
-- Kolom bertanda [PRIBADI] adalah data pribadi (p02 bagian 8.1 dan 9.3).
USE perpus_123;

-- Hapus tabel dari anak ke induk agar skrip dapat dijalankan ulang
DROP TABLE IF EXISTS denda;
DROP TABLE IF EXISTS pengembalian;
DROP TABLE IF EXISTS detail_peminjaman;
DROP TABLE IF EXISTS peminjaman;
DROP TABLE IF EXISTS buku;
DROP TABLE IF EXISTS petugas;
DROP TABLE IF EXISTS anggota;
DROP TABLE IF EXISTS kategori;

-- ===== Tabel master =====

CREATE TABLE kategori (
  id_kategori         SMALLINT     NOT NULL AUTO_INCREMENT,
  nama_kategori       VARCHAR(50)  NOT NULL,
  deskripsi_kategori  VARCHAR(255) NULL,
  CONSTRAINT pk_kategori PRIMARY KEY (id_kategori),
  CONSTRAINT uq_kategori_nama UNIQUE (nama_kategori)   -- kategori terstandar (p02 bagian 10, isu 7)
) ENGINE=InnoDB;

CREATE TABLE anggota (
  id_anggota          INT          NOT NULL AUTO_INCREMENT,
  no_anggota          VARCHAR(15)  NOT NULL,                      -- contoh AG-001
  nim_anggota         VARCHAR(20)  NULL,                          -- [PRIBADI] hanya bila anggota mahasiswa
  nama_anggota        VARCHAR(100) NOT NULL,                      -- [PRIBADI]
  alamat_anggota      VARCHAR(255) NULL,                          -- [PRIBADI]
  no_hp_anggota       VARCHAR(20)  NULL,                          -- [PRIBADI]
  email_anggota       VARCHAR(100) NULL,                          -- [PRIBADI]
  tgl_daftar_anggota  DATE         NOT NULL,
  status_anggota      ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',   -- AB-03 (diterapkan lewat trigger, Modul 14)
  CONSTRAINT pk_anggota PRIMARY KEY (id_anggota),
  CONSTRAINT uq_anggota_no  UNIQUE (no_anggota),              -- AB-01: ID anggota unik
  CONSTRAINT uq_anggota_nim UNIQUE (nim_anggota)
) ENGINE=InnoDB;

CREATE TABLE petugas (
  id_petugas             SMALLINT     NOT NULL AUTO_INCREMENT,
  kode_petugas           VARCHAR(10)  NOT NULL,                   -- contoh PT-001
  nama_petugas           VARCHAR(100) NOT NULL,                   -- [PRIBADI]
  username_petugas       VARCHAR(50)  NOT NULL,
  password_hash_petugas  VARCHAR(255) NOT NULL,                   -- hash, bukan teks biasa (p02 bagian 9.3)
  peran_petugas          ENUM('petugas','kepala','administrator') NOT NULL DEFAULT 'petugas',
  status_petugas         ENUM('aktif','nonaktif') NOT NULL DEFAULT 'aktif',   -- PB-07
  CONSTRAINT pk_petugas PRIMARY KEY (id_petugas),
  CONSTRAINT uq_petugas_kode     UNIQUE (kode_petugas),
  CONSTRAINT uq_petugas_username UNIQUE (username_petugas)
) ENGINE=InnoDB;

CREATE TABLE buku (
  id_buku           INT          NOT NULL AUTO_INCREMENT,
  kode_buku         VARCHAR(15)  NOT NULL,                        -- contoh BK-001
  id_kategori       SMALLINT     NOT NULL,
  isbn_buku         VARCHAR(20)  NULL,                            -- bila tersedia, sesuai edisi
  judul_buku        VARCHAR(200) NOT NULL,
  penulis_buku      VARCHAR(100) NOT NULL,                        -- satu nilai (penulis utama)
  penerbit_buku     VARCHAR(100) NULL,
  tahun_terbit_buku SMALLINT     NULL,
  stok_total_buku   INT          NOT NULL DEFAULT 0,              -- stok tersedia dihitung, tidak disimpan
  CONSTRAINT pk_buku PRIMARY KEY (id_buku),
  CONSTRAINT uq_buku_kode UNIQUE (kode_buku),                     -- AB-02: ID buku unik
  CONSTRAINT uq_buku_isbn UNIQUE (isbn_buku),                     -- AB-02: ISBN per edisi
  CONSTRAINT fk_buku_kategori FOREIGN KEY (id_kategori) REFERENCES kategori (id_kategori),
  CONSTRAINT ck_buku_stok CHECK (stok_total_buku >= 0)            -- p02 bagian 9.4: stok tidak negatif
) ENGINE=InnoDB;

-- ===== Peminjaman =====

CREATE TABLE peminjaman (
  id_peminjaman              INT         NOT NULL AUTO_INCREMENT,
  no_peminjaman              VARCHAR(20) NOT NULL,                -- contoh PJ-2026-0001
  id_anggota                 INT         NOT NULL,
  id_petugas                 SMALLINT    NOT NULL,
  tgl_pinjam_peminjaman      DATE        NOT NULL,
  tgl_jatuh_tempo_peminjaman DATE        NOT NULL,                -- AB-06: ditentukan saat pinjam dan disimpan
  CONSTRAINT pk_peminjaman PRIMARY KEY (id_peminjaman),
  CONSTRAINT uq_peminjaman_no UNIQUE (no_peminjaman),             -- AB-04: nomor transaksi unik
  CONSTRAINT fk_peminjaman_anggota FOREIGN KEY (id_anggota) REFERENCES anggota (id_anggota),
  CONSTRAINT fk_peminjaman_petugas FOREIGN KEY (id_petugas) REFERENCES petugas (id_petugas),
  CONSTRAINT ck_peminjaman_tempo CHECK (tgl_jatuh_tempo_peminjaman >= tgl_pinjam_peminjaman)   -- AB-06
) ENGINE=InnoDB;

CREATE TABLE detail_peminjaman (
  id_detail_peminjaman      INT      NOT NULL AUTO_INCREMENT,
  id_peminjaman             INT      NOT NULL,
  id_buku                   INT      NOT NULL,
  jumlah_detail_peminjaman  SMALLINT NOT NULL,
  kondisi_pinjam_detail_peminjaman ENUM('baik','rusak_ringan','rusak_berat') NOT NULL DEFAULT 'baik',
  CONSTRAINT pk_detail_peminjaman PRIMARY KEY (id_detail_peminjaman),
  CONSTRAINT uq_detail_peminjaman_buku UNIQUE (id_peminjaman, id_buku),   -- FD6 (Modul 4): satu baris per buku per transaksi
  CONSTRAINT fk_detail_peminjaman FOREIGN KEY (id_peminjaman) REFERENCES peminjaman (id_peminjaman) ON DELETE CASCADE,
  CONSTRAINT fk_detail_peminjaman_buku FOREIGN KEY (id_buku) REFERENCES buku (id_buku),
  CONSTRAINT ck_detail_peminjaman_jumlah CHECK (jumlah_detail_peminjaman > 0)   -- AB-05: jumlah lebih dari nol
) ENGINE=InnoDB;

-- ===== Pengembalian dan denda =====

CREATE TABLE pengembalian (
  id_pengembalian          INT  NOT NULL AUTO_INCREMENT,
  id_peminjaman            INT  NOT NULL,                          -- AB-07: merujuk transaksi peminjaman
  tgl_kembali_pengembalian DATE NOT NULL,                          -- p02 bagian 10, isu 5: tanggal wajib
  kondisi_pengembalian     ENUM('baik','rusak_ringan','rusak_berat') NOT NULL,   -- AB-08: kondisi diperiksa
  CONSTRAINT pk_pengembalian PRIMARY KEY (id_pengembalian),
  CONSTRAINT uq_pengembalian_peminjaman UNIQUE (id_peminjaman),    -- ERD: satu pengembalian per peminjaman (0..1)
  CONSTRAINT fk_pengembalian_peminjaman FOREIGN KEY (id_peminjaman) REFERENCES peminjaman (id_peminjaman)
) ENGINE=InnoDB;

CREATE TABLE denda (
  id_denda                  INT           NOT NULL AUTO_INCREMENT,
  id_pengembalian           INT           NOT NULL,
  jumlah_denda              DECIMAL(12,2) NOT NULL,                -- AB-09: disimpan sebagai potret historis
  status_pembayaran_denda   ENUM('belum_dibayar','lunas') NOT NULL DEFAULT 'belum_dibayar',
  tgl_pembayaran_denda      DATE          NULL,
  CONSTRAINT pk_denda PRIMARY KEY (id_denda),
  CONSTRAINT uq_denda_pengembalian UNIQUE (id_pengembalian),       -- ERD: satu denda per pengembalian (0..1)
  CONSTRAINT fk_denda_pengembalian FOREIGN KEY (id_pengembalian) REFERENCES pengembalian (id_pengembalian),
  CONSTRAINT ck_denda_jumlah CHECK (jumlah_denda >= 0),
  CONSTRAINT ck_denda_lunas CHECK (status_pembayaran_denda <> 'lunas' OR tgl_pembayaran_denda IS NOT NULL)
) ENGINE=InnoDB;

-- ===== Aturan yang TIDAK dapat dijaga constraint (ditandai untuk Modul 14) =====
-- AB-03  hanya anggota berstatus aktif yang boleh meminjam (lintas tabel peminjaman-anggota)
-- AB-04  setiap peminjaman minimal satu detail buku (menyangkut jumlah baris)
-- AB-05  jumlah dipinjam tidak boleh melebihi stok tersedia (stok tersedia dihitung dari banyak baris)
-- P + 2  maksimal 8 buku per peminjaman (menyangkut jumlah baris detail per transaksi)
-- AB-09  denda dihitung dari tarif (Rp6.000 per hari) dan durasi keterlambatan (lintas tabel)
-- AB-10  hanya petugas berwenang yang boleh mengubah data: dijaga lewat hak akses akun, bukan constraint

SHOW TABLES;
