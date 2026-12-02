<?php
require __DIR__ . '/kelas_util.php';
require __DIR__ . '/berkas_util.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'dosen') kirim(403, ['pesan' => 'Khusus dosen.']);

$q = db()->prepare(
    'SELECT t.kelas_id, b.nama_asli, b.berkas
     FROM pengumpulan_berkas b JOIN tugas t ON t.id = b.tugas_id
     WHERE b.tugas_id = ? AND b.mahasiswa_id = ?'
);
$q->execute([(int) ($_GET['tugas_id'] ?? 0), (int) ($_GET['mahasiswa_id'] ?? 0)]);
$b = $q->fetch();
if (!$b || !aksesKelas($saya, (int) $b['kelas_id'])) kirim(404, ['pesan' => 'Berkas tidak ditemukan.']);
kirimBerkas(__DIR__ . '/uploads/tugas/' . basename($b['berkas']), $b['nama_asli']);