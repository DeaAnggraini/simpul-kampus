<?php
require __DIR__ . '/kelas_util.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'dosen') kirim(403, ['pesan' => 'Khusus dosen.']);

$tid = (int) ($_GET['tugas_id'] ?? 0);
$q = db()->prepare('SELECT id, kelas_id, judul FROM tugas WHERE id = ?');
$q->execute([$tid]);
$t = $q->fetch();
if (!$t || !aksesKelas($saya, (int) $t['kelas_id'])) kirim(404, ['pesan' => 'Tugas tidak ditemukan.']);

// Pengumpul = yang menjawab teks ATAU melampirkan berkas
$q = db()->prepare(
    'SELECT p.id AS mahasiswa_id, p.nama, p.nomor_induk AS nim,
            s.jawaban, b.nama_asli AS berkas_nama
     FROM (SELECT mahasiswa_id FROM pengumpulan WHERE tugas_id = ?
           UNION SELECT mahasiswa_id FROM pengumpulan_berkas WHERE tugas_id = ?) u
     JOIN pengguna p ON p.id = u.mahasiswa_id
     LEFT JOIN pengumpulan s ON s.tugas_id = ? AND s.mahasiswa_id = u.mahasiswa_id
     LEFT JOIN pengumpulan_berkas b ON b.tugas_id = ? AND b.mahasiswa_id = u.mahasiswa_id
     ORDER BY p.nama'
);
$q->execute([$tid, $tid, $tid, $tid]);
kirim(200, ['tugas' => $t['judul'], 'data' => $q->fetchAll()]);