CREATE TABLE pengumpulan_berkas (
  tugas_id INT UNSIGNED NOT NULL,
  mahasiswa_id INT UNSIGNED NOT NULL,
  nama_asli VARCHAR(150) NOT NULL,
  berkas VARCHAR(80) NOT NULL,
  ukuran INT UNSIGNED NOT NULL,
  dikirim DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (tugas_id, mahasiswa_id),
  FOREIGN KEY (tugas_id) REFERENCES tugas(id) ON DELETE CASCADE,
  FOREIGN KEY (mahasiswa_id) REFERENCES mahasiswa(pengguna_id) ON DELETE CASCADE
) ENGINE=InnoDB;