CREATE TABLE kalender_akademik (
  id      INT AUTO_INCREMENT PRIMARY KEY,
  judul   VARCHAR(120) NOT NULL,
  mulai   DATE NOT NULL,
  selesai DATE NULL,
  jenis   ENUM('kuliah','ujian','krs','libur','lainnya') NOT NULL DEFAULT 'lainnya',
  KEY idx_mulai (mulai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO kalender_akademik (judul, mulai, selesai, jenis) VALUES
 ('Perkuliahan semester ganjil dimulai', '2026-08-24', NULL,         'kuliah'),
 ('Ujian Tengah Semester Ganjil',        '2026-10-12', '2026-10-23', 'ujian'),
 ('Ujian Akhir Semester Ganjil',         '2026-12-14', '2026-12-30', 'ujian'),
 ('Libur Natal',                         '2026-12-25', NULL,         'libur'),
 ('Libur Tahun Baru',                    '2027-01-01', NULL,         'libur'),
 ('Pengisian KRS Semester Genap',        '2027-01-18', '2027-01-29', 'krs'),
 ('Perkuliahan semester genap dimulai',  '2027-02-08', NULL,         'kuliah'),
 ('Ujian Tengah Semester Genap',         '2027-04-05', '2027-04-16', 'ujian'),
 ('Ujian Akhir Semester Genap',          '2027-06-07', '2027-06-18', 'ujian'),
 ('Pengumuman nilai akhir semester',     '2027-06-28', NULL,         'lainnya');