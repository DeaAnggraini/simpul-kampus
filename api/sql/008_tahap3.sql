CREATE TABLE skripsi (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  mahasiswa_id INT UNSIGNED NOT NULL,
  dosen_id INT UNSIGNED NOT NULL,
  judul VARCHAR(200) NOT NULL,
  status ENUM('diajukan','disetujui','ditolak') NOT NULL DEFAULT 'diajukan',
  alasan VARCHAR(255) NULL,
  dibuat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_skripsi_mhs (mahasiswa_id, id),
  INDEX idx_skripsi_dosen (dosen_id, status),
  FOREIGN KEY (mahasiswa_id) REFERENCES mahasiswa(pengguna_id) ON DELETE CASCADE,
  FOREIGN KEY (dosen_id) REFERENCES pengguna(id)
) ENGINE=InnoDB;

CREATE TABLE bimbingan (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  skripsi_id INT UNSIGNED NOT NULL,
  catatan TEXT NOT NULL,
  tanggapan TEXT NULL,
  dibuat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ditanggapi DATETIME NULL,
  FOREIGN KEY (skripsi_id) REFERENCES skripsi(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE surat (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  mahasiswa_id INT UNSIGNED NOT NULL,
  tahun_akademik_id INT UNSIGNED NOT NULL,
  keperluan VARCHAR(150) NOT NULL,
  nomor VARCHAR(40) NULL,
  dibuat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_surat_mhs (mahasiswa_id, id),
  FOREIGN KEY (mahasiswa_id) REFERENCES mahasiswa(pengguna_id) ON DELETE CASCADE,
  FOREIGN KEY (tahun_akademik_id) REFERENCES tahun_akademik(id)
) ENGINE=InnoDB;

CREATE TABLE wisuda (
  mahasiswa_id INT UNSIGNED PRIMARY KEY,
  status ENUM('diajukan','valid','ditolak') NOT NULL DEFAULT 'diajukan',
  catatan VARCHAR(255) NULL,
  dibuat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  divalidasi DATETIME NULL,
  FOREIGN KEY (mahasiswa_id) REFERENCES mahasiswa(pengguna_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE materi (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  kelas_id INT UNSIGNED NOT NULL,
  judul VARCHAR(150) NOT NULL,
  nama_asli VARCHAR(150) NOT NULL,
  berkas VARCHAR(80) NOT NULL,
  ukuran INT UNSIGNED NOT NULL,
  dibuat DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_materi_kelas (kelas_id, id),
  FOREIGN KEY (kelas_id) REFERENCES kelas(id) ON DELETE CASCADE
) ENGINE=InnoDB;