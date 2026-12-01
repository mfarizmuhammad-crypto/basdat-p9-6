CREATE TABLE Mahasiswa (
    NIM VARCHAR(15) PRIMARY KEY,
    Nama_Mahasiswa VARCHAR(100) NOT NULL,
    Email VARCHAR(254) NOT NULL UNIQUE
        CHECK (Email LIKE '%@%.%'),
    Program_Studi VARCHAR(100) NOT NULL,
    Angkatan SMALLINT NOT NULL
        CHECK (Angkatan >= 2000)
);

CREATE TABLE Organisasi (
    ID_Org BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Nama_Organisasi VARCHAR(100) NOT NULL UNIQUE,
    Jenis_Organisasi VARCHAR(50) NOT NULL,
    Deskripsi TEXT
);


CREATE TABLE Kegiatan (
    ID_Kegiatan BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Nama_Kegiatan VARCHAR(150) NOT NULL,
    Kategori VARCHAR(50) NOT NULL,
    Tanggal_Mulai DATE NOT NULL,
    Tanggal_Selesai DATE NOT NULL,
    Lokasi VARCHAR(150) NOT NULL,
    Status_Kegiatan VARCHAR(30) NOT NULL,
    ID_Org BIGINT NOT NULL,
    CONSTRAINT fk_kegiatan_organisasi
        FOREIGN KEY (ID_Org)
        REFERENCES Organisasi(ID_Org),
    CONSTRAINT chk_tanggal_kegiatan
        CHECK (Tanggal_Selesai >= Tanggal_Mulai)
);

CREATE TABLE Fasilitas (
    ID_Fasilitas BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    Nama_Fasilitas VARCHAR(100) NOT NULL,
    Jenis_Fasilitas VARCHAR(50) NOT NULL,
    Lokasi VARCHAR(150) NOT NULL,
    Status_Ketersediaan VARCHAR(30) NOT NULL
);


CREATE TABLE Seminar (
    ID_Kegiatan BIGINT PRIMARY KEY,
    Nama_Pembicara VARCHAR(100) NOT NULL,
    Topik_Materi VARCHAR(200) NOT NULL,
    FOREIGN KEY (ID_Kegiatan)
        REFERENCES Kegiatan(ID_Kegiatan)
);

CREATE TABLE Workshop (
    ID_Kegiatan BIGINT PRIMARY KEY,
    Nama_Instruktur VARCHAR(100) NOT NULL,
    Peralatan_Wajib TEXT NOT NULL,
    FOREIGN KEY (ID_Kegiatan)
        REFERENCES Kegiatan(ID_Kegiatan)
);

CREATE TABLE Lomba (
    ID_Kegiatan BIGINT PRIMARY KEY,
    Total_Hadiah NUMERIC(14,2) NOT NULL
        CHECK (Total_Hadiah >= 0),
    Tingkat_Kejuaraan VARCHAR(50) NOT NULL,
    FOREIGN KEY (ID_Kegiatan)
        REFERENCES Kegiatan(ID_Kegiatan)
);


CREATE TABLE Panitia (
    ID_Panitia BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ID_Kegiatan BIGINT NOT NULL UNIQUE,
    Nama_Panitia VARCHAR(100) NOT NULL,
    FOREIGN KEY (ID_Kegiatan)
        REFERENCES Kegiatan(ID_Kegiatan)
);

CREATE TABLE Anggota_Panitia (
    ID_Panitia BIGINT NOT NULL,
    NIM VARCHAR(15) NOT NULL,
    Posisi VARCHAR(50) NOT NULL,
    Divisi VARCHAR(50) NOT NULL,
    PRIMARY KEY (ID_Panitia, NIM),
    FOREIGN KEY (ID_Panitia)
        REFERENCES Panitia(ID_Panitia),
    FOREIGN KEY (NIM)
        REFERENCES Mahasiswa(NIM)
);


CREATE TABLE Pendaftaran (
    ID_Pendaftaran BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    NIM VARCHAR(15) NOT NULL,
    ID_Kegiatan BIGINT NOT NULL,
    Tanggal_Daftar DATE NOT NULL DEFAULT CURRENT_DATE,
    Status_Pendaftaran VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (Status_Pendaftaran IN (
            'Pending',
            'Diterima',
            'Ditolak',
            'Dibatalkan'
        )),
    FOREIGN KEY (NIM)
        REFERENCES Mahasiswa(NIM),
    FOREIGN KEY (ID_Kegiatan)
        REFERENCES Kegiatan(ID_Kegiatan)
);

INSERT INTO Pendaftaran
    (NIM, ID_Kegiatan, Tanggal_Daftar, Status_Pendaftaran)
VALUES
    ('M0405251001', (SELECT ID_Kegiatan FROM Kegiatan WHERE Nama_Kegiatan = 'Seminar Teknologi AI'), '2026-11-17', 'Diterima'),
    ('M0405251002', (SELECT ID_Kegiatan FROM Kegiatan WHERE Nama_Kegiatan = 'Workshop Python'), '2026-11-17', 'Diterima'),
    ('M0405251003', (SELECT ID_Kegiatan FROM Kegiatan WHERE Nama_Kegiatan = 'Lomba Pemrograman'), '2026-11-17', 'Diterima'),
    ('M0405251004', (SELECT ID_Kegiatan FROM Kegiatan WHERE Nama_Kegiatan = 'Seminar Data Science'), '2026-11-17', 'Diterima'),
    ('M0405251005', (SELECT ID_Kegiatan FROM Kegiatan WHERE Nama_Kegiatan = 'Workshop Robotika'), '2026-11-17', 'Diterima');

INSERT INTO Kehadiran
    (ID_Pendaftaran, Pertemuan_Ke, Waktu_Hadir, Status_Kehadiran)
VALUES
    ((SELECT ID_Pendaftaran FROM Pendaftaran WHERE NIM = 'M0405251001'), 1, '2026-12-01 08:00:00', 'Hadir'),
    ((SELECT ID_Pendaftaran FROM Pendaftaran WHERE NIM = 'M0405251002'), 1, '2026-12-02 09:00:00', 'Hadir'),
    ((SELECT ID_Pendaftaran FROM Pendaftaran WHERE NIM = 'M0405251003'), 1, '2026-12-11 08:30:00', 'Hadir'),
    ((SELECT ID_Pendaftaran FROM Pendaftaran WHERE NIM = 'M0405251004'), 1, '2026-12-03 10:00:00', 'Izin'),
    ((SELECT ID_Pendaftaran FROM Pendaftaran WHERE NIM = 'M0405251005'), 1, '2026-12-04 09:30:00', 'Hadir');

CREATE TABLE Kehadiran (
    ID_Pendaftaran BIGINT NOT NULL,
    Pertemuan_Ke SMALLINT NOT NULL
        CHECK (Pertemuan_Ke > 0),
    Waktu_Hadir TIMESTAMP NOT NULL,
    Status_Kehadiran VARCHAR(15) NOT NULL
        CHECK (Status_Kehadiran IN (
            'Hadir',
            'Izin',
            'Sakit',
            'Alpa'
        )),
    PRIMARY KEY (ID_Pendaftaran, Pertemuan_Ke),
    FOREIGN KEY (ID_Pendaftaran)
        REFERENCES Pendaftaran(ID_Pendaftaran)
);


CREATE TABLE Peminjaman_Fasilitas (
    ID_Peminjaman BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ID_Kegiatan BIGINT NOT NULL,
    ID_Fasilitas BIGINT NOT NULL,
    Tanggal_Peminjaman DATE NOT NULL DEFAULT CURRENT_DATE,
    Waktu_Mulai TIME NOT NULL,
    Waktu_Selesai TIME NOT NULL,
    Status_Peminjaman VARCHAR(20) NOT NULL DEFAULT 'Diajukan'
        CHECK (Status_Peminjaman IN (
            'Diajukan',
            'Disetujui',
            'Ditolak',
            'Selesai'
        )),
    FOREIGN KEY (ID_Kegiatan)
        REFERENCES Kegiatan(ID_Kegiatan),
    FOREIGN KEY (ID_Fasilitas)
        REFERENCES Fasilitas(ID_Fasilitas),
    CHECK (Waktu_Selesai > Waktu_Mulai)
);

CREATE TABLE Sertifikat (
    ID_Sertifikat BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ID_Pendaftaran BIGINT NOT NULL UNIQUE,
    Nomor_Sertifikat VARCHAR(100) NOT NULL UNIQUE,
    Tanggal_Terbit DATE NOT NULL,
    Jenis_Sertifikat VARCHAR(50) NOT NULL,
    FOREIGN KEY (ID_Pendaftaran)
        REFERENCES Pendaftaran(ID_Pendaftaran)
);


SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_type = 'BASE TABLE'
ORDER BY table_name;


INSERT INTO Mahasiswa
    (NIM, Nama_Mahasiswa, Email, Program_Studi, Angkatan)
VALUES
    ('M0405251001', 'Andi Pratama', 'andi.pratama@example.com', 'Kecerdasan Buatan', 2025),
    ('M0405251002', 'Budi Santoso', 'budi.santoso@example.com', 'Kecerdasan Buatan', 2025),
    ('M0405251003', 'Citra Amelia', 'citra.amelia@example.com', 'Ilmu Komputer', 2025),
    ('M0405251004', 'Dina Maharani', 'dina.maharani@example.com', 'Sistem Informasi', 2024),
    ('M0405251005', 'Eko Saputra', 'eko.saputra@example.com', 'Kecerdasan Buatan', 2024);


INSERT INTO Organisasi
    (Nama_Organisasi, Jenis_Organisasi, Deskripsi)
VALUES
    ('BEM Fakultas', 'Eksekutif', 'Badan eksekutif mahasiswa tingkat fakultas'),
    ('Himpunan AI', 'Himpunan', 'Himpunan mahasiswa kecerdasan buatan'),
    ('UKM Robotika', 'UKM', 'Unit kegiatan mahasiswa bidang robotika'),
    ('Komunitas Data Science', 'Komunitas', 'Komunitas mahasiswa bidang data science'),
    ('UKM Seni', 'UKM', 'Unit kegiatan mahasiswa bidang seni dan budaya');



SELECT * FROM Mahasiswa;


SELECT * FROM Organisasi;


INSERT INTO Kegiatan
    (Nama_Kegiatan, Kategori, Tanggal_Mulai,
     Tanggal_Selesai, Lokasi, Status_Kegiatan, ID_Org)
VALUES
    ('Seminar Teknologi AI', 'Seminar', '2026-12-01',
     '2026-12-01', 'Auditorium Kampus', 'Selesai',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'BEM Fakultas')),

    ('Seminar Data Science', 'Seminar', '2026-12-03',
     '2026-12-03', 'Ruang Seminar A', 'Selesai',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Himpunan AI')),

    ('Seminar Kewirausahaan', 'Seminar', '2026-12-05',
     '2026-12-05', 'Auditorium Kampus', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'BEM Fakultas')),

    ('Seminar Cyber Security', 'Seminar', '2026-12-07',
     '2026-12-07', 'Ruang Seminar B', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Himpunan AI')),

    ('Seminar Pengembangan Karier', 'Seminar', '2026-12-09',
     '2026-12-09', 'Aula Utama', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Komunitas Data Science')),

    ('Workshop Python', 'Workshop', '2026-12-02',
     '2026-12-02', 'Lab Komputer 1', 'Selesai',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Himpunan AI')),

    ('Workshop Robotika', 'Workshop', '2026-12-04',
     '2026-12-04', 'Lab Robotika', 'Selesai',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'UKM Robotika')),

    ('Workshop Machine Learning', 'Workshop', '2026-12-06',
     '2026-12-06', 'Lab Komputer 2', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Himpunan AI')),

    ('Workshop Desain Grafis', 'Workshop', '2026-12-08',
     '2026-12-08', 'Studio Seni', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'UKM Seni')),

    ('Workshop Analisis Data', 'Workshop', '2026-12-10',
     '2026-12-10', 'Lab Komputer 3', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Komunitas Data Science')),

    ('Lomba Pemrograman', 'Lomba', '2026-12-11',
     '2026-12-12', 'Lab Komputer 1', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Himpunan AI')),

    ('Lomba Robotika', 'Lomba', '2026-12-13',
     '2026-12-14', 'Gedung Robotika', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'UKM Robotika')),

    ('Lomba Data Science', 'Lomba', '2026-12-15',
     '2026-12-16', 'Lab Komputer 2', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'Komunitas Data Science')),

    ('Lomba Fotografi', 'Lomba', '2026-12-17',
     '2026-12-18', 'Galeri Kampus', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'UKM Seni')),

    ('Lomba Inovasi Mahasiswa', 'Lomba', '2026-12-19',
     '2026-12-20', 'Auditorium Kampus', 'Direncanakan',
     (SELECT ID_Org FROM Organisasi WHERE Nama_Organisasi = 'BEM Fakultas'));

    

SELECT * FROM Kegiatan
ORDER BY ID_Kegiatan;


INSERT INTO Seminar
    (ID_Kegiatan, Nama_Pembicara, Topik_Materi)
VALUES
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Teknologi AI'),
        'Dr. Ahmad Fauzi',
        'Penerapan Artificial Intelligence'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Data Science'),
        'Prof. Budi Santoso',
        'Pengolahan dan Analisis Data'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Kewirausahaan'),
        'Rina Amelia',
        'Digital Entrepreneurship'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Cyber Security'),
        'Dr. Andi Pratama',
        'Keamanan Sistem Informasi'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Pengembangan Karier'),
        'Dina Maharani',
        'Persiapan Karier Mahasiswa'
    );

SELECT * FROM Seminar;


INSERT INTO Workshop
    (ID_Kegiatan, Nama_Instruktur, Peralatan_Wajib)
VALUES
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Python'),
        'Andi Pratama',
        'Laptop dan Python'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Robotika'),
        'Budi Santoso',
        'Laptop dan Kit Robotika'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Machine Learning'),
        'Citra Amelia',
        'Laptop dan Dataset'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Desain Grafis'),
        'Dina Maharani',
        'Laptop dan Software Desain'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Analisis Data'),
        'Eko Saputra',
        'Laptop dan Spreadsheet'
    );

SELECT * FROM Workshop;


INSERT INTO Lomba
    (ID_Kegiatan, Total_Hadiah, Tingkat_Kejuaraan)
VALUES
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Pemrograman'),
        5000000,
        'Nasional'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Robotika'),
        7500000,
        'Nasional'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Data Science'),
        6000000,
        'Regional'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Fotografi'),
        3000000,
        'Universitas'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Inovasi Mahasiswa'),
        10000000,
        'Nasional'
    );

select * from Lomba;


SELECT 'Seminar' AS Nama_Tabel, COUNT(*) AS Jumlah_Data
FROM Seminar

UNION ALL

SELECT 'Workshop', COUNT(*)
FROM Workshop

UNION ALL

SELECT 'Lomba', COUNT(*)
FROM Lomba;


INSERT INTO Panitia
    (ID_Kegiatan, Nama_Panitia)
VALUES
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Teknologi AI'),
        'Panitia Seminar Teknologi AI'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Python'),
        'Panitia Workshop Python'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Pemrograman'),
        'Panitia Lomba Pemrograman'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Data Science'),
        'Panitia Seminar Data Science'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Robotika'),
        'Panitia Workshop Robotika'
    );


SELECT * FROM Panitia
ORDER BY ID_Panitia;


INSERT INTO Anggota_Panitia
    (ID_Panitia, NIM, Posisi, Divisi)
VALUES
    (
        (SELECT p.ID_Panitia
         FROM Panitia p
         JOIN Kegiatan k
         ON p.ID_Kegiatan = k.ID_Kegiatan
         WHERE k.Nama_Kegiatan = 'Seminar Teknologi AI'),
        'M0405251001',
        'Ketua',
        'Acara'
    ),
    (
        (SELECT p.ID_Panitia
         FROM Panitia p
         JOIN Kegiatan k
         ON p.ID_Kegiatan = k.ID_Kegiatan
         WHERE k.Nama_Kegiatan = 'Workshop Python'),
        'M0405251002',
        'Sekretaris',
        'Administrasi'
    ),
    (
        (SELECT p.ID_Panitia
         FROM Panitia p
         JOIN Kegiatan k
         ON p.ID_Kegiatan = k.ID_Kegiatan
         WHERE k.Nama_Kegiatan = 'Lomba Pemrograman'),
        'M0405251003',
        'Bendahara',
        'Keuangan'
    ),
    (
        (SELECT p.ID_Panitia
         FROM Panitia p
         JOIN Kegiatan k
         ON p.ID_Kegiatan = k.ID_Kegiatan
         WHERE k.Nama_Kegiatan = 'Seminar Data Science'),
        'M0405251004',
        'Anggota',
        'Publikasi'
    ),
    (
        (SELECT p.ID_Panitia
         FROM Panitia p
         JOIN Kegiatan k
         ON p.ID_Kegiatan = k.ID_Kegiatan
         WHERE k.Nama_Kegiatan = 'Workshop Robotika'),
        'M0405251005',
        'Anggota',
        'Perlengkapan'
    );



SELECT * FROM Anggota_Panitia
ORDER BY ID_Panitia, NIM;


SELECT
    p.ID_Panitia,
    p.Nama_Panitia,
    k.Nama_Kegiatan,
    m.Nama_Mahasiswa,
    ap.Posisi,
    ap.Divisi
FROM Anggota_Panitia ap
JOIN Panitia p
    ON ap.ID_Panitia = p.ID_Panitia
JOIN Kegiatan k
    ON p.ID_Kegiatan = k.ID_Kegiatan
JOIN Mahasiswa m
    ON ap.NIM = m.NIM
ORDER BY p.ID_Panitia;


INSERT INTO Pendaftaran
    (NIM, ID_Kegiatan, Tanggal_Daftar, Status_Pendaftaran)
VALUES
    (
        'M0405251001',
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Teknologi AI'),
        '2026-11-17',
        'Diterima'
    ),
    (
        'M0405251002',
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Python'),
        '2026-11-17',
        'Diterima'
    ),
    (
        'M0405251003',
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Pemrograman'),
        '2026-11-17',
        'Diterima'
    ),
    (
        'M0405251004',
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Data Science'),
        '2026-11-17',
        'Diterima'
    ),
    (
        'M0405251005',
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Robotika'),
        '2026-11-17',
        'Diterima'
    );


SELECT * FROM Pendaftaran
ORDER BY ID_Pendaftaran;


INSERT INTO Kehadiran
    (ID_Pendaftaran, Pertemuan_Ke, Waktu_Hadir, Status_Kehadiran)
VALUES
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251001'),
        1,
        '2026-12-01 08:00:00',
        'Hadir'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251002'),
        1,
        '2026-12-02 09:00:00',
        'Hadir'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251003'),
        1,
        '2026-12-11 08:30:00',
        'Hadir'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251004'),
        1,
        '2026-12-03 10:00:00',
        'Izin'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251005'),
        1,
        '2026-12-04 09:30:00',
        'Hadir'
    );


SELECT * FROM Kehadiran
ORDER BY ID_Pendaftaran;


SELECT
    p.ID_Pendaftaran,
    m.NIM,
    m.Nama_Mahasiswa,
    k.Nama_Kegiatan,
    p.Status_Pendaftaran,
    h.Pertemuan_Ke,
    h.Waktu_Hadir,
    h.Status_Kehadiran
FROM Pendaftaran p
JOIN Mahasiswa m
    ON p.NIM = m.NIM
JOIN Kegiatan k
    ON p.ID_Kegiatan = k.ID_Kegiatan
JOIN Kehadiran h
    ON p.ID_Pendaftaran = h.ID_Pendaftaran
ORDER BY p.ID_Pendaftaran;


SELECT 'Pendaftaran' AS Nama_Tabel, COUNT(*) AS Jumlah_Data
FROM Pendaftaran

UNION ALL

SELECT 'Kehadiran', COUNT(*)
FROM Kehadiran;


INSERT INTO Fasilitas
    (Nama_Fasilitas, Jenis_Fasilitas, Lokasi, Status_Ketersediaan)
VALUES
    ('Auditorium Kampus', 'Ruangan', 'Gedung Utama Lantai 3', 'Tersedia'),
    ('Lab Komputer 1', 'Laboratorium', 'Gedung Fakultas Lantai 2', 'Tersedia'),
    ('Lab Robotika', 'Laboratorium', 'Gedung Fakultas Lantai 1', 'Tersedia'),
    ('Ruang Seminar A', 'Ruangan', 'Gedung Fakultas Lantai 3', 'Tersedia'),
    ('Studio Seni', 'Studio', 'Gedung UKM Lantai 1', 'Tersedia');


SELECT * FROM Fasilitas
ORDER BY ID_Fasilitas;


INSERT INTO Peminjaman_Fasilitas
    (ID_Kegiatan, ID_Fasilitas, Tanggal_Peminjaman,
     Waktu_Mulai, Waktu_Selesai, Status_Peminjaman)
VALUES
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Teknologi AI'),
        (SELECT ID_Fasilitas FROM Fasilitas
         WHERE Nama_Fasilitas = 'Auditorium Kampus'),
        '2026-12-01', '08:00', '12:00', 'Disetujui'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Python'),
        (SELECT ID_Fasilitas FROM Fasilitas
         WHERE Nama_Fasilitas = 'Lab Komputer 1'),
        '2026-12-02', '09:00', '13:00', 'Disetujui'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Lomba Pemrograman'),
        (SELECT ID_Fasilitas FROM Fasilitas
         WHERE Nama_Fasilitas = 'Lab Komputer 1'),
        '2026-12-11', '08:30', '16:00', 'Disetujui'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Seminar Data Science'),
        (SELECT ID_Fasilitas FROM Fasilitas
         WHERE Nama_Fasilitas = 'Ruang Seminar A'),
        '2026-12-03', '10:00', '14:00', 'Disetujui'
    ),
    (
        (SELECT ID_Kegiatan FROM Kegiatan
         WHERE Nama_Kegiatan = 'Workshop Robotika'),
        (SELECT ID_Fasilitas FROM Fasilitas
         WHERE Nama_Fasilitas = 'Lab Robotika'),
        '2026-12-04', '09:00', '15:00', 'Disetujui'
    );


SELECT
    pf.ID_Peminjaman,
    k.Nama_Kegiatan,
    f.Nama_Fasilitas,
    pf.Tanggal_Peminjaman,
    pf.Waktu_Mulai,
    pf.Waktu_Selesai,
    pf.Status_Peminjaman
FROM Peminjaman_Fasilitas pf
JOIN Kegiatan k
    ON pf.ID_Kegiatan = k.ID_Kegiatan
JOIN Fasilitas f
    ON pf.ID_Fasilitas = f.ID_Fasilitas
ORDER BY pf.ID_Peminjaman;


INSERT INTO Sertifikat
    (ID_Pendaftaran, Nomor_Sertifikat, Tanggal_Terbit, Jenis_Sertifikat)
VALUES
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251001'),
        'SERT-2026-001',
        '2026-12-01',
        'Peserta'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251002'),
        'SERT-2026-002',
        '2026-12-02',
        'Peserta'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251003'),
        'SERT-2026-003',
        '2026-12-11',
        'Peserta'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251004'),
        'SERT-2026-004',
        '2026-12-03',
        'Peserta'
    ),
    (
        (SELECT ID_Pendaftaran FROM Pendaftaran
         WHERE NIM = 'M0405251005'),
        'SERT-2026-005',
        '2026-12-04',
        'Peserta'
    );


SELECT
    s.ID_Sertifikat,
    s.Nomor_Sertifikat,
    m.Nama_Mahasiswa,
    k.Nama_Kegiatan,
    s.Tanggal_Terbit,
    s.Jenis_Sertifikat
FROM Sertifikat s
JOIN Pendaftaran p
    ON s.ID_Pendaftaran = p.ID_Pendaftaran
JOIN Mahasiswa m
    ON p.NIM = m.NIM
JOIN Kegiatan k
    ON p.ID_Kegiatan = k.ID_Kegiatan
ORDER BY s.ID_Sertifikat;

SELECT 'Mahasiswa' AS nama_tabel, COUNT(*) AS jumlah_data FROM Mahasiswa
UNION ALL
SELECT 'Organisasi', COUNT(*) FROM Organisasi
UNION ALL
SELECT 'Kegiatan', COUNT(*) FROM Kegiatan
UNION ALL
SELECT 'Seminar', COUNT(*) FROM Seminar
UNION ALL
SELECT 'Workshop', COUNT(*) FROM Workshop
UNION ALL
SELECT 'Lomba', COUNT(*) FROM Lomba
UNION ALL
SELECT 'Panitia', COUNT(*) FROM Panitia
UNION ALL
SELECT 'Anggota_Panitia', COUNT(*) FROM Anggota_Panitia
UNION ALL
SELECT 'Pendaftaran', COUNT(*) FROM Pendaftaran
UNION ALL
SELECT 'Kehadiran', COUNT(*) FROM Kehadiran
UNION ALL
SELECT 'Fasilitas', COUNT(*) FROM Fasilitas
UNION ALL
SELECT 'Peminjaman_Fasilitas', COUNT(*) FROM Peminjaman_Fasilitas
UNION ALL
SELECT 'Sertifikat', COUNT(*) FROM Sertifikat;
