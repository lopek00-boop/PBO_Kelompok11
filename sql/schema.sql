-- BengkelKu: skema database PostgreSQL
-- PERHATIAN: bagian DROP menghapus tabel lama beserta isinya.
-- Jalankan hanya di database khusus proyek (bengkelku).

DROP TABLE IF EXISTS detail_servis, servis, sparepart, motor, pelanggan;

CREATE TABLE pelanggan (
    id             SERIAL PRIMARY KEY,
    nama           VARCHAR(100) NOT NULL,
    no_hp          VARCHAR(20)  NOT NULL UNIQUE,
    alamat         VARCHAR(200) NOT NULL,
    tanggal_daftar DATE         NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE motor (
    id           SERIAL PRIMARY KEY,
    pelanggan_id INT         NOT NULL REFERENCES pelanggan (id),
    plat_nomor   VARCHAR(15) NOT NULL UNIQUE,
    merek        VARCHAR(50) NOT NULL,
    tipe         VARCHAR(50) NOT NULL,
    tahun        INT         NOT NULL CHECK (tahun >= 1950)
);

CREATE TABLE sparepart (
    id    SERIAL PRIMARY KEY,
    kode  VARCHAR(20)  NOT NULL UNIQUE,
    nama  VARCHAR(100) NOT NULL,
    harga BIGINT       NOT NULL CHECK (harga > 0),
    stok  INT          NOT NULL CHECK (stok >= 0)
);

CREATE TABLE servis (
    id            SERIAL PRIMARY KEY,
    motor_id      INT          NOT NULL REFERENCES motor (id),
    tanggal_masuk DATE         NOT NULL DEFAULT CURRENT_DATE,
    keluhan       VARCHAR(255) NOT NULL,
    nama_mekanik  VARCHAR(100) NOT NULL,
    biaya_jasa    BIGINT       NOT NULL DEFAULT 0 CHECK (biaya_jasa >= 0),
    status        VARCHAR(12)  NOT NULL DEFAULT 'ANTRE'
                  CHECK (status IN ('ANTRE', 'DIKERJAKAN', 'SELESAI', 'DIBATALKAN'))
);

-- Satu motor hanya boleh punya satu servis aktif (BR-04)
CREATE UNIQUE INDEX servis_aktif_per_motor ON servis (motor_id)
    WHERE status IN ('ANTRE', 'DIKERJAKAN');

CREATE TABLE detail_servis (
    id           SERIAL PRIMARY KEY,
    servis_id    INT    NOT NULL REFERENCES servis (id),
    sparepart_id INT    NOT NULL REFERENCES sparepart (id),
    jumlah       INT    NOT NULL CHECK (jumlah > 0),
    harga_satuan BIGINT NOT NULL CHECK (harga_satuan > 0),
    UNIQUE (servis_id, sparepart_id)
);

-- Data contoh
INSERT INTO pelanggan (nama, no_hp, alamat) VALUES
    ('Andi', '081200000001', 'Jl. Contoh 1'),
    ('Sari', '081200000002', 'Jl. Contoh 2');

INSERT INTO motor (pelanggan_id, plat_nomor, merek, tipe, tahun) VALUES
    (1, 'BK1234AA', 'Honda', 'Beat', 2022),
    (2, 'BK5678BB', 'Yamaha', 'NMAX', 2021);

INSERT INTO sparepart (kode, nama, harga, stok) VALUES
    ('SP01', 'Oli mesin', 55000, 20),
    ('SP02', 'Busi', 25000, 30),
    ('SP03', 'Kampas rem', 45000, 15);
