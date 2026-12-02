CREATE TABLE dosen_profil (
  pengguna_id INT UNSIGNED NOT NULL PRIMARY KEY,
  nip VARCHAR(30) NULL,
  jabatan VARCHAR(60) NULL,
  bidang VARCHAR(100) NULL,
  no_hp VARCHAR(20) NULL,
  alamat VARCHAR(200) NULL,
  foto VARCHAR(80) NULL,
  FOREIGN KEY (pengguna_id) REFERENCES pengguna(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Data contoh fiktif untuk akun D001
INSERT INTO dosen_profil (pengguna_id, nip, jabatan, bidang)
SELECT id, '198005122008011002', 'Lektor', 'Jaringan Komputer'
FROM pengguna WHERE nomor_induk = 'D001';